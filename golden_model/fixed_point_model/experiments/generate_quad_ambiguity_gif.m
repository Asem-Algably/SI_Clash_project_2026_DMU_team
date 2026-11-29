% GENERATE_QUAD_AMBIGUITY_GIF
% Generates an animated GIF illustrating Costas 90-degree quadrant ambiguity
% resolution using the codebase's exact Phase C asymmetric preamble:
%   pat_c = [Q1, Q2, Q1, Q4]  (missing Q3)
% as defined in generate_frame.m and accumulated by slicer.sv + quad_check.sv.
%
% Output:
%   docs/figures/presentation/quad_ambiguity_accumulator.gif

clear; clc; close all;

this_dir = fileparts(mfilename('fullpath'));
model_root = fileparts(this_dir);
repo_root  = fileparts(fileparts(model_root));
out_dir    = fullfile(repo_root, 'docs', 'figures', 'presentation');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end
gif_path = fullfile(out_dir, 'quad_ambiguity_accumulator.gif');

% Exact Phase C sequence from tx_channel/generate_frame.m (line 26)
pat_c = [1.0 + 1j; -1.0 + 1j; 1.0 + 1j; 1.0 - 1j]; % [Q1, Q2, Q1, Q4]
q_names = {'Q1 (+I, +Q)', 'Q2 (-I, +Q)', 'Q1 (+I, +Q)', 'Q4 (+I, -Q)'};

% Exact signed accumulator parameters from rtl/costas/quad_check.sv
CNT_MAX = 15;
CNT_MIN = -16;

% Precompute symbol sequence until quad_check saturates (symbol 30 hits +15, +15)
max_syms = 32;
cnt_i_hist = zeros(max_syms + 1, 1);
cnt_q_hist = zeros(max_syms + 1, 1);
sym_hist   = zeros(max_syms, 1);
q_hist     = cell(max_syms, 1);

ci = 0; cq = 0;
n_used = 0;
for k = 1:max_syms
    idx4 = mod(k - 1, 4) + 1;
    s = pat_c(idx4);
    si = 2 * (real(s) >= 0) - 1;
    sq = 2 * (imag(s) >= 0) - 1;
    ci = min(max(ci + si, CNT_MIN), CNT_MAX);
    cq = min(max(cq + sq, CNT_MIN), CNT_MAX);

    n_used = k;
    sym_hist(k)       = s;
    q_hist{k}         = q_names{idx4};
    cnt_i_hist(k + 1) = ci;
    cnt_q_hist(k + 1) = cq;

    if abs(ci) == CNT_MAX || abs(cq) == CNT_MAX
        break;
    end
end

sym_hist   = sym_hist(1:n_used);
q_hist     = q_hist(1:n_used);
cnt_i_hist = cnt_i_hist(1:n_used + 1);
cnt_q_hist = cnt_q_hist(1:n_used + 1);

fprintf('Phase C reached saturation (cnt_i=%+d, cnt_q=%+d) at symbol %d.\n', ...
    cnt_i_hist(end), cnt_q_hist(end), n_used);

% Color palette matching presentation theme
c_bg       = [1.00, 1.00, 1.00];
c_crimson  = [0.58, 0.11, 0.16];
c_crimson_l= [0.97, 0.90, 0.91];
c_slate    = [0.22, 0.28, 0.36];
c_blue     = [0.13, 0.42, 0.68];
c_emerald  = [0.09, 0.56, 0.34];
c_gray_l   = [0.85, 0.87, 0.90];
c_trail    = [0.65, 0.75, 0.86];

fig = figure('Visible', 'off', 'Color', c_bg, 'Position', [100, 100, 760, 740]);
ax = axes('Parent', fig, 'Position', [0.11, 0.11, 0.82, 0.77], 'Color', c_bg);

lim = 1.32;
sub_steps = 3;
first_frame = true;

% Helper local-style inline rendering via loop (total frames: hold initial + 3*n_used + final hold)
frame_specs = struct('k', {}, 'frac', {}, 'delay', {}, 'done', {});
frame_specs(end + 1) = struct('k', 0, 'frac', 0.0, 'delay', 0.60, 'done', false);
for k = 1:n_used
    for s_idx = 1:sub_steps
        frac = s_idx / sub_steps;
        is_end = (k == n_used) && (s_idx == sub_steps);
        d = 0.055;
        if is_end
            d = 2.00;
        end
        frame_specs(end + 1) = struct('k', k, 'frac', frac, 'delay', d, 'done', is_end); %#ok<SAGROW>
    end
end

for fi = 1:numel(frame_specs)
    fs = frame_specs(fi);
    cla(ax); hold(ax, 'on');

    % Shade Missing Q3 region cleanly
    patch(ax, [-lim, 0, 0, -lim], [-lim, -lim, 0, 0], c_crimson_l, ...
        'EdgeColor', c_crimson, 'LineStyle', '--', 'LineWidth', 1.2, 'FaceAlpha', 0.55);

    % Subtle saturation threshold square (+-1.0 corresponds to +-CNT_MAX)
    rectangle(ax, 'Position', [-1.0, -1.0, 2.0, 2.0], ...
        'EdgeColor', c_gray_l, 'LineStyle', ':', 'LineWidth', 1.3);

    % Quadrant axes
    plot(ax, [-lim, lim], [0, 0], '-', 'Color', [0.70, 0.74, 0.79], 'LineWidth', 1.1);
    plot(ax, [0, 0], [-lim, lim], '-', 'Color', [0.70, 0.74, 0.79], 'LineWidth', 1.1);

    % Quadrant labels in outer corners
    text(ax,  1.23,  1.21, 'Q1 (Target)', 'Color', c_blue, 'FontSize', 11, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right');
    text(ax, -1.23,  1.21, 'Q2', 'Color', c_slate, 'FontSize', 11, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'left');
    text(ax,  1.23, -1.21, 'Q4', 'Color', c_slate, 'FontSize', 11, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right');
    text(ax, -0.66, -0.66, sprintf('MISSING Q3\n(0 Symbols)\nFacing Q1'), ...
        'Color', c_crimson, 'FontSize', 11.5, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');

    % Static occupied Phase C constellation points (Q1, Q2, Q4)
    occ_pts = [1+1j, -1+1j, 1-1j];
    plot(ax, real(occ_pts), imag(occ_pts), 'o', 'MarkerSize', 14, ...
        'MarkerEdgeColor', c_slate, 'MarkerFaceColor', [0.93, 0.95, 0.98], 'LineWidth', 1.8);

    % Current accumulator endpoint (smoothly interpolated from k-1 to k)
    k = fs.k;
    if k == 0
        vx = 0; vy = 0;
        ci_disp = 0; cq_disp = 0;
        cur_q_str = 'Idle / Init';
    else
        x0 = cnt_i_hist(k) / CNT_MAX;
        y0 = cnt_q_hist(k) / CNT_MAX;
        x1 = cnt_i_hist(k + 1) / CNT_MAX;
        y1 = cnt_q_hist(k + 1) / CNT_MAX;
        vx = x0 + fs.frac * (x1 - x0);
        vy = y0 + fs.frac * (y1 - y0);
        ci_disp = cnt_i_hist(k + 1);
        cq_disp = cnt_q_hist(k + 1);
        cur_q_str = q_hist{k};

        % Pulse active incoming constellation point
        csym = sym_hist(k);
        pulse_sz = 20 + 6 * sin(pi * fs.frac);
        plot(ax, real(csym), imag(csym), 'o', 'MarkerSize', pulse_sz, ...
            'MarkerEdgeColor', c_blue, 'MarkerFaceColor', [0.22, 0.58, 0.90], 'LineWidth', 2.2);

        % Cumulative zigzag trajectory trail
        tx = [cnt_i_hist(1:k) / CNT_MAX; vx];
        ty = [cnt_q_hist(1:k) / CNT_MAX; vy];
        plot(ax, tx, ty, '-', 'Color', c_trail, 'LineWidth', 2.0);
    end

    % Resultant accumulator vector arrow from origin
    if fs.done
        arr_col = c_emerald;
        arr_lw  = 3.8;
    else
        arr_col = c_crimson;
        arr_lw  = 3.2;
    end
    if hypot(vx, vy) > 1e-4
        quiver(ax, 0, 0, vx, vy, 0, 'Color', arr_col, 'LineWidth', arr_lw, 'MaxHeadSize', 0.22);
        plot(ax, vx, vy, 'o', 'MarkerSize', 8, 'MarkerEdgeColor', arr_col, ...
            'MarkerFaceColor', arr_col);
    else
        plot(ax, 0, 0, 'o', 'MarkerSize', 7, 'MarkerEdgeColor', arr_col, 'MarkerFaceColor', arr_col);
    end

    % Status / counter annotation pill in Q2 upper space or clean top-left box
    if fs.done
        status_str = sprintf('Symbol %d / %d  (%s)\ncnt_i = %+d,  cnt_q = %+d\nTHRESHOLD HIT -> Q1 RESOLVED (0 deg)', ...
            k, n_used, cur_q_str, ci_disp, cq_disp);
        box_edge = c_emerald;
        box_bg   = [0.91, 0.98, 0.94];
    else
        status_str = sprintf('Symbol %d / %d  (%s)\ncnt_i = %+d,  cnt_q = %+d\nNet Sum Grows -> Q1 (Facing Missing Q3)', ...
            k, n_used, cur_q_str, ci_disp, cq_disp);
        box_edge = c_slate;
        box_bg   = [0.97, 0.98, 0.99];
    end
    text(ax, -1.25, 0.42, status_str, ...
        'Interpreter', 'none', 'FontSize', 9.5, 'FontWeight', 'bold', 'Color', [0.12, 0.15, 0.20], ...
        'BackgroundColor', box_bg, 'EdgeColor', box_edge, 'LineWidth', 1.4, 'Margin', 6, ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');

    % Formatting
    axis(ax, [-lim, lim, -lim, lim]);
    axis(ax, 'square');
    grid(ax, 'on');
    set(ax, 'GridColor', [0.88, 0.90, 0.93], 'GridAlpha', 0.8, 'FontSize', 10.5, ...
        'XTick', [-1, -0.5, 0, 0.5, 1], 'YTick', [-1, -0.5, 0, 0.5, 1]);
    box(ax, 'on');
    xlabel(ax, 'Normalized I-Sign Accumulator (cnt_i / 15)', 'Interpreter', 'none', 'FontSize', 11.5, 'FontWeight', 'bold', 'Color', c_slate);
    ylabel(ax, 'Normalized Q-Sign Accumulator (cnt_q / 15)', 'Interpreter', 'none', 'FontSize', 11.5, 'FontWeight', 'bold', 'Color', c_slate);
    title(ax, {'Costas 90° Ambiguity Resolution: Asymmetric Sign Accumulator', ...
        'Phase C Pattern [Q1, Q2, Q1, Q4]  (slicer.sv + quad_check.sv, CntMax = 15)'}, ...
        'Interpreter', 'none', 'FontSize', 12.5, 'FontWeight', 'bold', 'Color', [0.10, 0.12, 0.16]);

    drawnow;
    frame = getframe(fig);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    if first_frame
        imwrite(imind, cm, gif_path, 'gif', 'LoopCount', Inf, 'DelayTime', fs.delay);
        first_frame = false;
    else
        imwrite(imind, cm, gif_path, 'gif', 'WriteMode', 'append', 'DelayTime', fs.delay);
    end
end

close(fig);
info = imfinfo(gif_path);
fprintf('Exported %s (%d frames, %.1f KB)\n', gif_path, numel(info), dir(gif_path).bytes / 1024);
