////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM env and added basic TB, assertions, GM, coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization and Golden model Test to reach 100% coverage)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package coarse_cfo_core_sequencer;
import uvm_pkg::*;
`include "uvm_macros.svh"
import coarse_cfo_core_sequence_item::*;
class coarse_cfo_core_sqr_class extends uvm_sequencer #(coarse_cfo_core_seq_item);
    `uvm_component_utils(coarse_cfo_core_sqr_class)

    function new(string name = "coarse_cfo_core_sqr_class" , uvm_component parent = null);
        super.new(name,parent);
    endfunction

endclass

endpackage
