////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM and added basic TB, assertions, Systemverilog Golden Model, 
//                                  MUX DFT and coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization, force registers, assertions, 
//                                  coverage groups and Golden model MATLAB output Test cases to reach 100% coverage)
// co-author:      Arwa Kantoush ( created coverage groups and test to them)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package derotator_env_pac;
    import uvm_pkg::*;
    import derotator_agtt::*;
    import derotator_coverage_pkg::*;
    import derotator_scoreborad_pck::*; // لازم يكون متطابق مع اسم الباكدج في السكوربورد
    `include "uvm_macros.svh"

    class derotator_env extends uvm_env;
        `uvm_component_utils(derotator_env)
        derotator_agt agt;
        derotator_scoreborad sb;
        derotator_cover cov;
        
        function new(string name = "derotator_env" , uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase (uvm_phase phase);
            super.build_phase(phase);
            agt = derotator_agt::type_id::create("agt",this);
            sb  = derotator_scoreborad::type_id::create("sb",this);
            cov = derotator_cover::type_id::create("cov",this);
        endfunction
        
        function void connect_phase (uvm_phase phase);
            super.connect_phase(phase);
            agt.driver.drv_ap.connect(sb.drv_imp);
            agt.agt_ap.connect(sb.mon_imp);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
