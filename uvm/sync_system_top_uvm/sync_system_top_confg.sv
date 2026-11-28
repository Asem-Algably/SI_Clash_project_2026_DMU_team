////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM env and added basic TB, assertions, GM, MUX DFT 
//                                  and coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization, force registers, assertions, 
//                                  coverage groups and Golden model MATLAB output Test to reach 100% coverage)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package sync_system_top_configuration;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class sync_system_top_confg extends uvm_object;
        `uvm_object_utils(sync_system_top_confg)

        virtual sync_system_top_inter sync_system_top_test_vif;
        uvm_active_passive_enum       is_active = UVM_ACTIVE;

        function new(string name = "sync_system_top_confg");
            super.new(name);
        endfunction
    endclass
endpackage
