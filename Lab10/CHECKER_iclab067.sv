/*
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
NYCU Institute of Electronic
2025 Spring IC Design Laboratory 
Lab10: SystemVerilog Coverage & Assertion
File Name   : CHECKER.sv
Module Name : CHECKER
Release version : v1.0 (Release Date: May-2025)
//   (C) Copyright Laboratory System Integration and Silicon Implementation
//   All Right Reserved
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
*/

`include "Usertype.sv"
module Checker(input clk, INF.CHECKER inf);
import usertype::*;

// integer fp_w;

// initial begin
// fp_w = $fopen("out_valid.txt", "w");
// end

/**
 * This section contains the definition of the class and the instantiation of the object.
 *  * 
 * The always_ff blocks update the object based on the values of valid signals.
 * When valid signal is true, the corresponding property is updated with the value of inf.D
 */

class Strategy_and_mode;
    Strategy_Type f_type;
    Mode f_mode;
endclass

Strategy_and_mode fm_info = new();
// information deposition
Action act_reg;
always_ff @(posedge clk) begin
    if(inf.sel_action_valid) act_reg <= inf.D.d_act[0];
    else act_reg <= act_reg;
end

always_ff @(posedge clk)begin
    if(inf.strategy_valid) fm_info.f_type = inf.D.d_strategy[0];
    else fm_info.f_type = fm_info.f_type;
end
always_ff @(posedge clk)begin
    if(inf.mode_valid) fm_info.f_mode = inf.D.d_mode[0];
    else fm_info.f_mode = fm_info.f_mode;
end
//======================================================
//                      Coverage                 
//======================================================
covergroup cov1_StraType @(posedge clk iff (inf.strategy_valid));
    option.at_least = 100;
    option.per_instance = 1;
    coverpoint inf.D.d_strategy[0] {
        bins strategy_bins[] = {[Strategy_A:Strategy_H]};
    }
endgroup

covergroup cov2_Mode @(posedge clk iff (inf.mode_valid));
    option.at_least = 100;
    option.per_instance = 1;
    coverpoint inf.D.d_mode[0] {
        bins mode_bins[] = {[Single:Event]};
    }
endgroup

covergroup cov3_Cross @(posedge clk iff (inf.mode_valid));
    option.at_least = 100;
    option.per_instance = 1;
    coverpoint fm_info.f_type;
    coverpoint fm_info.f_mode;
    cross fm_info.f_type, fm_info.f_mode;
endgroup

covergroup cov4_Warn @(negedge clk iff (inf.out_valid));
    option.at_least = 10;
    option.per_instance = 1;
    coverpoint inf.warn_msg {
        bins warn_bins[] = {[No_Warn:Restock_Warn]};
    }
endgroup

covergroup cov5_Transition @(posedge clk iff (inf.sel_action_valid));
    option.at_least = 300;
    option.per_instance = 1;
    coverpoint inf.D.d_act[0] {
        bins action_bins[] = ([Purchase:Check_Valid_Date] => [Purchase:Check_Valid_Date]);
    }
endgroup

covergroup cov6_AutoBinMax32 @(posedge clk iff (inf.restock_valid && (act_reg == Restock)));
    option.at_least = 1;
    option.per_instance = 1;
    coverpoint inf.D.d_stock[0] {
        option.auto_bin_max = 32;
    }
endgroup

cov1_StraType Spec_cov1 = new();
cov2_Mode Spec_cov2 = new();
cov3_Cross Spec_cov3 = new();
cov4_Warn Spec_cov4 = new();
cov5_Transition Spec_cov5 = new();
cov6_AutoBinMax32 Spec_cov6 = new();
//======================================================
//                      Assertion                 
//======================================================
/////////////////////////////////
//         Assertion 1           
/////////////////////////////////
property assertion1;
    @(posedge inf.rst_n) ##1   ((inf.out_valid === 0) && 
                                (inf.warn_msg === No_Warn) && 
                                (inf.complete === 0) && 
                                (inf.AR_VALID === 0) && 
                                (inf.AR_ADDR === 0) && 
                                (inf.R_READY === 0) && 
                                (inf.AW_VALID === 0) && 
                                (inf.AW_ADDR === 0) && 
                                (inf.W_VALID === 0) && 
                                (inf.W_DATA === 0) && 
                                (inf.B_READY === 0));
endproperty
assert property (assertion1) 
        else  $fatal (0, "Assertion 1 is violated");

/////////////////////////////////
//         Assertion 2           
/////////////////////////////////

property assertion2_purchase;
    @(posedge clk) ((act_reg === Purchase) && (inf.data_no_valid === 1)) |-> (##[1:1000] inf.out_valid);
endproperty
assert property (assertion2_purchase) 
    else  $fatal (0, "Assertion 2 is violated");

property assertion2_restock;
    @(posedge clk) ((act_reg === Restock) && (inf.data_no_valid === 1))
                    ##1(##[0:3] inf.restock_valid)[*4] |-> (##[1:1000] inf.out_valid);
endproperty
assert property (assertion2_restock) 
    else  $fatal (0, "Assertion 2 is violated");

property assertion2_CVD;
    @(posedge clk) ((act_reg === Check_Valid_Date) && (inf.data_no_valid === 1)) |-> (##[1:1000] inf.out_valid);
endproperty
assert property (assertion2_CVD) 
    else  $fatal (0, "Assertion 2 is violated");

/////////////////////////////////
//         Assertion 3           
/////////////////////////////////
property assertion3;
    @(negedge clk) inf.complete |-> (inf.warn_msg === No_Warn);
endproperty
assert property (assertion3) 
    else  $fatal (0, "Assertion 3 is violated");

/////////////////////////////////
//         Assertion 4           
/////////////////////////////////
property assertion4_Purchase;
    @(posedge clk) (inf.sel_action_valid && (inf.D.d_act[0] === Purchase)) |-> (##[1:4]inf.strategy_valid ##[1:4]inf.mode_valid ##[1:4]inf.date_valid ##[1:4]inf.data_no_valid);
endproperty
assert property (assertion4_Purchase) 
    else  $fatal (0, "Assertion 4 is violated");

property assertion4_Restock;
    @(posedge clk) (inf.sel_action_valid && (inf.D.d_act[0] === Restock)) |-> (##[1:4]inf.date_valid ##[1:4]inf.data_no_valid ##1(##[0:3]inf.restock_valid)[*4]);
endproperty
assert property (assertion4_Restock) 
    else  $fatal (0, "Assertion 4 is violated");

property assertion4_CVD;
    @(posedge clk) (inf.sel_action_valid && (inf.D.d_act[0] === Check_Valid_Date)) |-> (##[1:4]inf.date_valid ##[1:4]inf.data_no_valid);
endproperty
assert property (assertion4_CVD) 
    else  $fatal (0, "Assertion 4 is violated");

/////////////////////////////////
//         Assertion 5           
/////////////////////////////////
property assertion5_sel_action;
    @(posedge clk) (inf.sel_action_valid) |-> (!inf.strategy_valid && !inf.mode_valid && !inf.date_valid && !inf.data_no_valid && !inf.restock_valid);
endproperty
assert property (assertion5_sel_action) 
    else  $fatal (0, "Assertion 5 is violated");

property assertion5_strategy;
    @(posedge clk) (inf.strategy_valid) |-> (!inf.sel_action_valid && !inf.mode_valid && !inf.date_valid && !inf.data_no_valid && !inf.restock_valid);
endproperty
assert property (assertion5_strategy) 
    else  $fatal (0, "Assertion 5 is violated");

property assertion5_mode;
    @(posedge clk) (inf.mode_valid) |-> (!inf.sel_action_valid && !inf.strategy_valid && !inf.date_valid && !inf.data_no_valid && !inf.restock_valid);
endproperty
assert property (assertion5_mode) 
    else  $fatal (0, "Assertion 5 is violated");

property assertion5_date;
    @(posedge clk) (inf.date_valid) |-> (!inf.sel_action_valid && !inf.strategy_valid && !inf.mode_valid && !inf.data_no_valid && !inf.restock_valid);
endproperty
assert property (assertion5_date) 
    else  $fatal (0, "Assertion 5 is violated");

property assertion5_data_no;
    @(posedge clk) (inf.data_no_valid) |-> (!inf.sel_action_valid && !inf.strategy_valid && !inf.mode_valid && !inf.mode_valid && !inf.restock_valid);
endproperty
assert property (assertion5_data_no) 
    else  $fatal (0, "Assertion 5 is violated");

property assertion5_restock;
    @(posedge clk) (inf.restock_valid) |-> (!inf.sel_action_valid && !inf.strategy_valid && !inf.mode_valid && !inf.mode_valid && !inf.data_no_valid);
endproperty
assert property (assertion5_restock) 
    else  $fatal (0, "Assertion 5 is violated");

/////////////////////////////////
//         Assertion 6           
/////////////////////////////////
property assertion6;
    @(posedge clk) inf.out_valid |=> !inf.out_valid;
endproperty
assert property (assertion6) 
    else  $fatal (0, "Assertion 6 is violated");

/////////////////////////////////
//         Assertion 7           
/////////////////////////////////
property assertion7;
    @(negedge clk) inf.out_valid |=> ##[1:4] inf.sel_action_valid;
endproperty
assert property (assertion7) 
    else  $fatal (0, "Assertion 7 is violated");

/////////////////////////////////
//         Assertion 8           
/////////////////////////////////
property assertion8_Month;
    @(posedge clk) inf.date_valid |-> inf.D.d_date[0].M inside{[1:12]};
endproperty
assert property (assertion8_Month) 
    else  $fatal (0, "Assertion 8 is violated");

property assertion8_Day31;
    @(posedge clk) ((inf.date_valid) &&((inf.D.d_date[0].M === 4'd1) || 
                                        (inf.D.d_date[0].M === 4'd3) || 
                                        (inf.D.d_date[0].M === 4'd5) || 
                                        (inf.D.d_date[0].M === 4'd7) || 
                                        (inf.D.d_date[0].M === 4'd8) || 
                                        (inf.D.d_date[0].M === 4'd10) || 
                                        (inf.D.d_date[0].M === 4'd12))) |-> inf.D.d_date[0].D inside{[1:31]};
endproperty
assert property (assertion8_Day31) 
    else  $fatal (0, "Assertion 8 is violated");

property assertion8_Day30;
    @(posedge clk) ((inf.date_valid) &&((inf.D.d_date[0].M === 4'd4) || 
                                        (inf.D.d_date[0].M === 4'd6) || 
                                        (inf.D.d_date[0].M === 4'd9) || 
                                        (inf.D.d_date[0].M === 4'd11))) |-> inf.D.d_date[0].D inside{[1:30]};
endproperty
assert property (assertion8_Day30) 
    else  $fatal (0, "Assertion 8 is violated");

property assertion8_Day28;
    @(posedge clk) (inf.date_valid) && (inf.D.d_date[0].M === 4'd2) |-> inf.D.d_date[0].D inside{[1:28]};
endproperty
assert property (assertion8_Day28) 
    else  $fatal (0, "Assertion 8 is violated");

/////////////////////////////////
//         Assertion 9           
/////////////////////////////////
property assertion9;
    @(posedge clk) (inf.AR_VALID === 1) |-> (inf.AW_VALID === 0);
endproperty
assert property (assertion9) 
    else  $fatal (0, "Assertion 9 is violated");
endmodule