////////////////////////////////////////////////////////////////////////////////
// Author:         Hadeer Ghoneim ( Created the UVM and added basic TB, assertions, Systemverilog Golden Model, 
//                                  MUX DFT and coverage groups for 60 to 80 % coverage)
// Author:         Asem Algabaly ( created and added constrained randomization, force registers, assertions, 
//                                  coverage groups and Golden model MATLAB output Test cases to reach 100% coverage)
// co-author:      Arwa Kantoush ( created coverage groups and test to them)
// Project Name:   Real-Time All-Digital Carrier & Timing Synchronization Unit
// Organization:   Electronics Research Institute (ERI) - SI_CLASH Challenge
////////////////////////////////////////////////////////////////////////////////

package derotator_configuration;
import uvm_pkg::*;
`include "uvm_macros.svh"
class derotator_confg extends uvm_object;
    `uvm_object_utils(derotator_confg)
        virtual derotator_inter derotator_test_vif;
        uvm_active_passive_enum is_active;
        function new(string name = "derotator_confg" );
        super.new(name);
        endfunction
endclass //className extends superClass
endpackage
