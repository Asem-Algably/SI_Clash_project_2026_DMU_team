////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM and added basic TB, assertions, Systemverilog Golden Model, 
//                                  MUX DFT and coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization, force registers, assertions, 
//                                  coverage groups and Golden model MATLAB output Test cases to reach 100% coverage)
// co-author:      Arwa Kantoush ( created coverage groups and test to them)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package derotator_sequencer;
import uvm_pkg::*;
`include "uvm_macros.svh"
import derotator_sequence_item::*;
class derotator_sqr_class extends uvm_sequencer #(derotator_seq_item);
    `uvm_component_utils(derotator_sqr_class)

    function new(string name = "derotator_sqr_class" , uvm_component parent = null);
        super.new(name,parent);
    endfunction

endclass

endpackage
