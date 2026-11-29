% GENERATE_PRESENTATION_FIGURES
% Generates and exports the 6 MATLAB presentation figures into docs/figures/presentation/:
%   1. farrow_parabolic_vs_cubic.png
%   2. coarse_cfo_error_vs_snr.png
%   3. qpsk_constellation_before.png
%   4. qpsk_constellation_after.png
%   5. qam16_constellation_before.png
%   6. qam16_constellation_after.png

clear; clc; close all;
this_dir = fileparts(mfilename('fullpath'));
model_root = fileparts(this_dir);
repo_root  = fileparts(fileparts(model_root));

addpath(fullfile(model_root, 'config'));
addpath(fullfile(model_root, 'tx_channel'));
addpath(fullfile(model_root, 'rx_blocks'));
addpath(fullfile(model_root, 'utils_metrics'));

out_dir = fullfile(repo_root, 'docs', 'figures', 'presentation');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

fprintf('Output directory: %s\n\n', out_dir);

%% =========================================================================
% 1. PARABOLIC vs. CUBIC FARROW COMPARISON (4-SpS RRC, alpha = 0.35)
% =========================================================================
fprintf('[1/4] Generating Parabolic vs. Cubic Farrow comparison...\n');
rng(42);
sps = 4;
alpha_rrc = 0.35;
span = 10;
N_sym = 1200;
taus = 0.00 : 0.05 : 0.95;

% Generate QPSK + 16-QAM test symbols with RRC pulse shaping
tx_syms = (2*randi([0 1], N_sym, 1)-1) + 1j*(2*randi([0 1], N_sym, 1)-1);
h_rrc = rcosdesign(alpha_rrc, span, sps, 'sqrt');
tx_up = upsample(tx_syms, sps);
tx_sig = conv(tx_up, h_rrc, 'same');
% Apply RX matched filter (at exact ideal fractional grid)
rx_mf_ref = conv(tx_sig, h_rrc, 'same');

evm_para = zeros(size(taus));
evm_cub  = zeros(size(taus));

for ti = 1:numel(taus)
    tau = taus(ti);
    % Shift signal by fractional delay tau * Ts (in samples: tau * sps? No, tau is in sample periods or symbol periods?
    % STR operates on 4-SpS samples with fractional sample delay mu in [0,1).
    % Simulate fractional sample offset mu = tau on the 4-SpS stream via Sinc/FFT delay, then interpolate back.
    N_len = numel(rx_mf_ref);
    f_ax = ifftshift((-N_len/2 : N_len/2 - 1).' / N_len);
    rx_del = real(ifft(fft(real(rx_mf_ref)) .* exp(-1j * 2 * pi * f_ax * tau))) + ...
             1j * real(ifft(fft(imag(rx_mf_ref)) .* exp(-1j * 2 * pi * f_ax * tau)));

    mu = tau;
    idx = (100 : sps : (N_len - 100)).';
    a = rx_del(idx - 1);
    b = rx_del(idx);
    c = rx_del(idx + 1);
    d = rx_del(idx + 2);

    % Parabolic Farrow (alpha = 0.5, exact RTL equation)
    v2_p = 0.5 * (d - c - b + a);
    v1_p = 0.5 * (3*c - d - b - a);
    y_p  = (v2_p * mu + v1_p) * mu + b;

    % Cubic Lagrange Farrow (4-tap)
    c3_c = (1/6)*d - 0.5*c + 0.5*b - (1/6)*a;
    c2_c = 0.5*c - b + 0.5*a;
    c1_c = (-1/6)*d + c - 0.5*b - (1/3)*a;
    y_c  = ((c3_c * mu + c2_c) * mu + c1_c) * mu + b;

    ref = rx_mf_ref(idx);
    evm_para(ti) = 100 * sqrt(mean(abs(y_p - ref).^2) / mean(abs(ref).^2));
    evm_cub(ti)  = 100 * sqrt(mean(abs(y_c - ref).^2) / mean(abs(ref).^2));
end

fig1 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 540]);
plot(taus, evm_para, '-o', 'LineWidth', 2.2, 'MarkerSize', 6, 'Color', [0.42 0.11 0.14], 'DisplayName', 'Parabolic Farrow (\alpha = 0.5, Selected)');
hold on;
plot(taus, evm_cub, '--s', 'LineWidth', 2.0, 'MarkerSize', 5, 'Color', [0.25 0.35 0.45], 'DisplayName', 'Cubic Lagrange Farrow (4-Tap)');
grid on; box on;
xlabel('Fractional Sample Delay \mu (samples)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Interpolation RMS Error (%)', 'FontSize', 12, 'FontWeight', 'bold');
title('Parabolic vs. Cubic Farrow Interpolator (4-SpS RRC, \alpha = 0.35)', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northwest', 'FontSize', 11);
set(gca, 'FontSize', 11);
exportgraphics(fig1, fullfile(out_dir, 'farrow_parabolic_vs_cubic.png'), 'Resolution', 300);
close(fig1);

%% =========================================================================
% 2. COARSE CFO ERROR vs. SNR (0-20 dB) USING FIXED-POINT STEP_COARSE_CFO
% =========================================================================
fprintf('[2/4] Generating Coarse CFO Error vs. SNR (0-20 dB)...\n');
snrs_cfo = 0 : 2 : 20;
n_trials = 25;
cfo_test = 0.065; % +6.5% Rsym (inside +-10% R.113)
max_err_pct = zeros(size(snrs_cfo));
rms_err_pct = zeros(size(snrs_cfo));

cfg_base = get_hw_config();
cfg_base.cfo_norm = cfo_test;

% Generate clean alternating Q4/Q2 preamble symbols (32 symbols for Coarse CFO + 4 lag)
N_cfo_syms = cfg_base.preamble.N_cfo; % 40
pre_alt = (1.0 - 1j) .* ((-1.0).^(0 : N_cfo_syms - 1)).';
pre_alt = pre_alt * cfg_base.in_scale; % /2 scale

for si = 1:numel(snrs_cfo)
    snr_db = snrs_cfo(si);
    errs = zeros(n_trials, 1);
    for tr = 1:n_trials
        rng(1000 + si*100 + tr);
        n_idx = (0 : N_cfo_syms - 1).';
        rx_sym = pre_alt .* exp(1j * 2 * pi * cfo_test * n_idx + 1j * (2*pi*rand()));
        sig_pow = mean(abs(rx_sym).^2);
        noise_var = sig_pow / (10^(snr_db/10));
        noise = sqrt(noise_var/2) * (randn(size(rx_sym)) + 1j*randn(size(rx_sym)));
        rx_noisy = rx_sym + noise;

        % Reset coarse CFO block
        r0.rst_ni = false;
        [~, st_c] = step_coarse_cfo(r0, [], cfg_base);

        cfo_est_val = 0;
        for k = 1:N_cfo_syms
            in_c.rst_ni        = true;
            in_c.start_i       = (k == 1);
            in_c.s_axis_valid_i = true;
            in_c.s_axis_i_sym_i = cfg_base.fi(real(rx_noisy(k)), 'str_sym');
            in_c.s_axis_q_sym_i = cfg_base.fi(imag(rx_noisy(k)), 'str_sym');
            in_c.force_cfo_en_i = false;
            in_c.force_cfo_i    = cfg_base.fi(0, 'cfo');
            [out_c, st_c] = step_coarse_cfo(in_c, st_c, cfg_base);
            if out_c.m_axis_valid_o
                cfo_est_val = double(out_c.m_axis_cfo_o);
            end
        end
        % Clock out remaining CORDIC pipeline cycles
        for k = 1:25
            in_c.start_i        = false;
            in_c.s_axis_valid_i = false;
            [out_c, st_c] = step_coarse_cfo(in_c, st_c, cfg_base);
            if out_c.m_axis_valid_o
                cfo_est_val = double(out_c.m_axis_cfo_o);
            end
        end
        errs(tr) = abs(cfo_est_val - cfo_test) * 100.0; % % of Rsym
    end
    max_err_pct(si) = max(errs);
    rms_err_pct(si) = sqrt(mean(errs.^2));
    fprintf('   SNR = %2d dB -> RMS Err = %.4f%% Rsym | Max Err = %.4f%% Rsym\n', snr_db, rms_err_pct(si), max_err_pct(si));
end

fig2 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 540]);
semilogy(snrs_cfo, max(rms_err_pct, 1e-4), '-o', 'LineWidth', 2.2, 'MarkerSize', 6, 'Color', [0.42 0.11 0.14], 'DisplayName', 'Measured RMS Error (% R_{sym})');
hold on;
semilogy(snrs_cfo, max(max_err_pct, 1e-4), '--^', 'LineWidth', 1.8, 'MarkerSize', 5, 'Color', [0.75 0.45 0.10], 'DisplayName', 'Measured Max Error (% R_{sym})');
yline(0.5, ':k', 'LineWidth', 2.0, 'DisplayName', 'Competition Spec Limit (\pm 0.5% R_{sym})');
grid on; box on;
xlim([0, 20]); ylim([1e-2, 30]);
xlabel('SNR (dB)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Normalized Frequency Error (% of R_{sym})', 'FontSize', 12, 'FontWeight', 'bold');
title('Fixed-Point Coarse CFO Estimation Error vs. SNR (0–20 dB)', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northeast', 'FontSize', 11);
set(gca, 'FontSize', 11);
exportgraphics(fig2, fullfile(out_dir, 'coarse_cfo_error_vs_snr.png'), 'Resolution', 300);
close(fig2);

%% =========================================================================
% 3 & 4. QPSK & 16-QAM CONSTELLATIONS (BEFORE vs. AFTER @ 15 dB SNR)
% =========================================================================
mod_list   = [0, 1];
mod_names  = {'QPSK', '16-QAM'};
file_tags  = {'qpsk', 'qam16'};

for mi = 1:numel(mod_list)
    m_val = mod_list(mi);
    m_name = mod_names{mi};
    f_tag  = file_tags{mi};
    fprintf('[%d/4] Running full fixed-point sync for %s @ 15 dB SNR...\n', mi+2, m_name);

    cfg = get_hw_config();
    cfg.mod_type     = m_val;
    cfg.snr_dB       = 15.0;
    cfg.snr_def      = 'sample';
    cfg.phase_offset = 25 * (pi / 180);

    [rx_samples, tx_payload, ~] = generate_frame(cfg);
    [rx_out, ~] = run_cycle_accurate_top(rx_samples, true(size(rx_samples)), cfg);
    met = compute_evm_and_metrics(rx_out, tx_payload, cfg);

    % Extract payload symbols before & after convergence
    raw_sym_rate = 2.0 * double(rx_samples(1 : cfg.sps : end));
    raw_payload  = raw_sym_rate(cfg.N_preamble + 1 : min(end, cfg.N_preamble + cfg.N_payload));

    y_all = 2.0 * double(rx_out.out_sym_cplx(:));
    pre_off = cfg.N_preamble + 1;
    idx_eval = pre_off + (1 : cfg.N_payload);
    idx_eval = idx_eval(idx_eval <= numel(y_all));
    y_k = y_all(idx_eval(end - met.n_eval + 1 : end));
    s_k = double(tx_payload(end - met.n_eval + 1 : end));
    ph_rms = rad2deg(sqrt(mean(angle(y_k .* conj(s_k)).^2)));

    fprintf('   %s @ 15 dB -> ExcessEVM=%.4f%% | Jitter=%.4f Ts | ResCFO=%.5f Rsym | PhaseRMS=%.4f deg | SER=%.4f\n', ...
        m_name, double(met.evm_excess_pct), met.timing_jitter_Ts, abs(met.fine_cfo_err), ph_rms, double(met.ser));

    % Before Convergence Constellation
    fig_b = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 600 580]);
    scatter(real(raw_payload), imag(raw_payload), 14, [0.35 0.42 0.50], 'filled', 'MarkerFaceAlpha', 0.65);
    grid on; box on; axis equal;
    xlim([-1.6 1.6]); ylim([-1.6 1.6]);
    xlabel('In-Phase (I)', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('Quadrature (Q)', 'FontSize', 12, 'FontWeight', 'bold');
    title(sprintf('%s Constellation — Before Convergence (15 dB SNR)', m_name), 'FontSize', 13, 'FontWeight', 'bold');
    set(gca, 'FontSize', 11);
    exportgraphics(fig_b, fullfile(out_dir, sprintf('%s_constellation_before.png', f_tag)), 'Resolution', 300);
    close(fig_b);

    % After Convergence Constellation
    fig_a = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 600 580]);
    scatter(real(y_k), imag(y_k), 14, [0.42 0.11 0.14], 'filled', 'MarkerFaceAlpha', 0.70);
    hold on;
    ideal_pts = unique(s_k);
    plot(real(ideal_pts), imag(ideal_pts), '+k', 'MarkerSize', 10, 'LineWidth', 1.8);
    grid on; box on; axis equal;
    xlim([-1.6 1.6]); ylim([-1.6 1.6]);
    xlabel('In-Phase (I)', 'FontSize', 12, 'FontWeight', 'bold');
    ylabel('Quadrature (Q)', 'FontSize', 12, 'FontWeight', 'bold');
    title(sprintf('%s Constellation — After Convergence (15 dB SNR)', m_name), 'FontSize', 13, 'FontWeight', 'bold');
    set(gca, 'FontSize', 11);
    exportgraphics(fig_a, fullfile(out_dir, sprintf('%s_constellation_after.png', f_tag)), 'Resolution', 300);
    close(fig_a);
end

fprintf('\nAll 6 presentation figures exported to: %s\n', out_dir);
