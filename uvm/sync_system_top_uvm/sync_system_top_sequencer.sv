////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM and added basic TB, assertions, Systemverilog Golden Model, 
//                                  MUX DFT and coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization, force registers, assertions, 
//                                  coverage groups and Golden model MATLAB output Test cases to reach 100% coverage)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package sync_system_top_sequencer;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import sync_system_top_sequence_item::*;

    class sync_system_top_sqr_class extends uvm_sequencer #(sync_system_top_seq_item);
        `uvm_component_utils(sync_system_top_sqr_class)

        function new(string name = "sync_system_top_sqr_class", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
