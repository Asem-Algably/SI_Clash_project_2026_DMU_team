////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM and added basic TB, assertions, Systemverilog Golden Model, 
//                                  MUX DFT and coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization, force registers, assertions, 
//                                  coverage groups and Golden model MATLAB output Test cases to reach 100% coverage)
// co-author:      Arwa Kantoush ( created coverage groups and test to them)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package costas_top_configuration;
import uvm_pkg::*;
`include "uvm_macros.svh"
class costas_top_confg extends uvm_object;
    `uvm_object_utils(costas_top_confg)
        virtual costas_top_inter costas_top_test_vif;
        uvm_active_passive_enum is_active;
        function new(string name = "costas_top_confg" );
        super.new(name);
        endfunction
endclass //className extends superClass
endpackage
