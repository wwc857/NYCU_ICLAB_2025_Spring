/*
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
NYCU Institute of Electronic
2025 Spring IC Design Laboratory 
Lab09: SystemVerilog Design and Verification 
File Name   : PATTERN.sv
Module Name : PATTERN
Release version : v1.0 (Release Date: April-2025)
//   (C) Copyright Laboratory System Integration and Silicon Implementation
//   All Right Reserved
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
*/
// `include "../00_TESTBED/pseudo_DRAM.sv"
`include "Usertype.sv"

program automatic PATTERN(input clk, INF.PATTERN inf);
import usertype::*;
//================================================================
// parameters & integer
//================================================================
parameter DRAM_p_r = "../00_TESTBED/DRAM/dram.dat";
parameter MAX_CYCLE=1000;
integer SEED = 5487;
integer PAT_NUM = 4202;
integer pat_cnt;
integer latency;
integer total_latency;

integer i, j;
//================================================================
// wire & registers 
//================================================================
logic [7:0] golden_DRAM [((65536+8*256)-1):(65536+0)];  // 32 box

//================================================================
// class random
//================================================================
Action golden_act;
Strategy_Type golden_strategy;
Mode golden_mode;
Date golden_date;
Data_No golden_data_no;
Stock golden_stock;
Stock restock_type[0:3];  //0 for rose, 1 for lily, 2 for carnation, 3 for babybreath
logic [63:0] dram_data, w_data_reg;
Stock dram_flower_stock[0:3];
Date dram_date;
Warn_Msg golden_message;
logic golden_complete;
Stock dram_rose, dram_lily, dram_carnation, dram_babybreath;

reg[9*8:1]  reset_color       = "\033[1;0m";
reg[10*8:1] txt_blue_prefix   = "\033[1;34m";
reg[10*8:1] txt_green_prefix  = "\033[1;32m";
/**
 * Class representing a random action.
 */
class random_act;
    randc Action act_id;
    constraint act_range{
        act_id inside{Purchase, Restock, Check_Valid_Date};
    }
    function new(int SEED);
        this.srandom(SEED);
    endfunction
endclass

class random_strategy;
    randc Strategy_Type strategy_id;
    constraint strategy_range{
        strategy_id inside{Strategy_A, Strategy_B, Strategy_C, Strategy_D, Strategy_E, Strategy_F, Strategy_G, Strategy_H};
    }
    function new(int SEED);
        this.srandom(SEED);
    endfunction
endclass

class random_mode;
    randc Mode mode_id;
    constraint mode_range{
        mode_id inside{Single, Group_Order, Event};
    }
    function new(int SEED);
        this.srandom(SEED);
    endfunction
endclass

class random_date;
    randc Date date_id;
    constraint Date_range{
        date_id.M inside{[1:12]};
        (date_id.M == 4'd1) -> date_id.D inside{[1:31]};
        (date_id.M == 4'd2) -> date_id.D inside{[1:28]};
        (date_id.M == 4'd3) -> date_id.D inside{[1:31]};
        (date_id.M == 4'd4) -> date_id.D inside{[1:30]};
        (date_id.M == 4'd5) -> date_id.D inside{[1:31]};
        (date_id.M == 4'd6) -> date_id.D inside{[1:30]};
        (date_id.M == 4'd7) -> date_id.D inside{[1:31]};
        (date_id.M == 4'd8) -> date_id.D inside{[1:31]};
        (date_id.M == 4'd9) -> date_id.D inside{[1:30]};
        (date_id.M == 4'd10) -> date_id.D inside{[1:31]};
        (date_id.M == 4'd11) -> date_id.D inside{[1:30]};
        (date_id.M == 4'd12) -> date_id.D inside{[1:31]};
    }
    function new(int SEED);
        this.srandom(SEED);
    endfunction
endclass

class random_data_no;
    randc Data_No data_no_id;
    constraint data_no_range{
        data_no_id inside{[0:255]};
    }
    function new(int SEED);
        this.srandom(SEED);
    endfunction
endclass

class random_stock;
    randc Stock stock_id;
    constraint stock_range{
        stock_id inside{[0:4095]};
    }
    function new(int SEED);
        this.srandom(SEED);
    endfunction
endclass

random_act rand_action = new(SEED);
random_strategy rand_strategy = new(SEED);
random_mode rand_mode = new(SEED);
random_date rand_date = new(SEED);
random_data_no rand_data_no = new(SEED);
random_stock rand_stock = new(SEED);

//================================================================
// initial
//================================================================

initial begin
    $readmemh(DRAM_p_r, golden_DRAM);
    reset_signal_task;
    #10;
    for(pat_cnt = 0; pat_cnt < PAT_NUM; pat_cnt = pat_cnt + 1)begin
        repeat($urandom_range(1,3)) @(negedge clk);
        input_task;
        cal_ans_task;
        wait_out_valid_task;
        check_ans_task;
    end
    pass_task;
    $finish;
end

task reset_signal_task; begin
    inf.rst_n = 1'b1;
    inf.sel_action_valid = 1'd0;
    inf.strategy_valid = 1'd0;
    inf.mode_valid = 1'd0;
    inf.date_valid = 1'd0;
    inf.data_no_valid = 1'd0;
    inf.restock_valid = 1'd0;
    inf.D = 72'dx;

    total_latency = 0;

    force clk = 0;
    #10;
    inf.rst_n = 0;
    #10;
    inf.rst_n = 1;
    release clk;
end 
endtask

task input_task; begin
/////////////////////////////////
//            Action           
/////////////////////////////////
    if (pat_cnt <= 1799) begin      //Purchase including Purchase -> Purchase transition | 1800
        golden_act = Purchase;    
    end
    else if (pat_cnt <= 2398) begin      //Purchase -> Restock transition | 600
        if(pat_cnt % 2 == 1) golden_act = Restock;
        else golden_act = Purchase;
    end
    else if (pat_cnt <= 2399) begin      
        golden_act = Purchase;
    end
    else if (pat_cnt <= 2999) begin      //Purchase -> Check Valid Date transition | 600
        if(pat_cnt % 2 == 0) golden_act = Check_Valid_Date;
        else golden_act = Purchase;
    end
    else if (pat_cnt <= 3299) begin      //Restock -> Restock transition | 300
        golden_act = Restock;
    end
    else if (pat_cnt <= 3899) begin      //Restock -> Check Valid Date transition | 600
        if(pat_cnt % 2 == 1) golden_act = Check_Valid_Date;
        else golden_act = Restock;
    end
    else if (pat_cnt <= 4199) begin      //Check Valid Date -> Check Valid Date transition | 300
        golden_act = Check_Valid_Date;
    end
    else if (pat_cnt <= 4202) begin     
        if(pat_cnt % 2 == 0) golden_act = Restock;
        else golden_act = Purchase;
    end
    else begin
        j = rand_action.randomize();
        golden_act = rand_action.act_id;
    end 
    inf.sel_action_valid = 1;
    inf.D.d_act[0] = golden_act;
    @(negedge clk)
    inf.sel_action_valid = 0;
    inf.D = 72'dx;
    
    if(golden_act == Purchase) begin
    /////////////////////////////////
    //            Strategy           
    /////////////////////////////////
        if (pat_cnt <= 300) golden_strategy = Strategy_A;
        else if (pat_cnt <= 600) golden_strategy = Strategy_B;
        else if (pat_cnt <= 900) golden_strategy = Strategy_C;
        else if (pat_cnt <= 1200) golden_strategy = Strategy_D;
        else if (pat_cnt <= 1500) golden_strategy = Strategy_E;
        else if (pat_cnt <= 1800) golden_strategy = Strategy_F;
        else if (pat_cnt <= 2400) golden_strategy = Strategy_G;
        else if (pat_cnt <= 2999) golden_strategy = Strategy_H;
        else begin
            j = rand_strategy.randomize();
            golden_strategy = rand_strategy.strategy_id;
        end
        inf.strategy_valid = 1;
        inf.D.d_strategy[0] = golden_strategy;
        @(negedge clk)
        inf.strategy_valid= 0;
        inf.D = 72'dx;
    /////////////////////////////////
    //            Mode           
    /////////////////////////////////
        if (pat_cnt <= 1799) begin
            if (pat_cnt % 3 == 0) golden_mode = Single;
            else if (pat_cnt % 3 == 1) golden_mode = Group_Order;
            else golden_mode = Event;
        end
        else if (pat_cnt <= 1999) begin
            golden_mode = Single;
        end
        else if (pat_cnt <= 2199) begin
            golden_mode = Group_Order;
        end
        else if (pat_cnt <= 2400) begin
            golden_mode = Event;
        end
        else if (pat_cnt <= 2599) begin
            golden_mode = Single;
        end
        else if (pat_cnt <= 2799) begin
            golden_mode = Group_Order;
        end
        else if (pat_cnt <= 2999) begin
            golden_mode = Event;
        end
        else begin
            j = rand_mode.randomize();
            golden_mode = rand_mode.mode_id;
        end
        inf.mode_valid = 1;
        inf.D.d_mode[0] = golden_mode;
        @(negedge clk)
        inf.mode_valid= 0;
        inf.D = 72'dx;
    /////////////////////////////////
    //            Date           
    /////////////////////////////////
        j = rand_date.randomize();
        golden_date = rand_date.date_id;
        inf.date_valid = 1;
        inf.D.d_date[0] = golden_date;
        @(negedge clk)
        inf.date_valid= 0;
        inf.D = 72'dx;
    /////////////////////////////////
    //            Data No.           
    /////////////////////////////////
        j = rand_data_no.randomize();
        golden_data_no = rand_data_no.data_no_id;
        inf.data_no_valid = 1;
        inf.D.d_data_no[0] = golden_data_no;
        @(negedge clk)
        inf.data_no_valid= 0;
        inf.D = 72'dx;
    end

    else if (golden_act == Restock) begin
    /////////////////////////////////
    //            Date           
    /////////////////////////////////
        j = rand_date.randomize();
        golden_date = rand_date.date_id;
        inf.date_valid = 1;
        inf.D.d_date[0] = golden_date;
        @(negedge clk)
        inf.date_valid= 0;
        inf.D = 72'dx;
    /////////////////////////////////
    //            Data No.           
    /////////////////////////////////
        j = rand_data_no.randomize();
        golden_data_no = rand_data_no.data_no_id;
        inf.data_no_valid = 1;
        inf.D.d_data_no[0] = golden_data_no;
        @(negedge clk)
        inf.data_no_valid= 0;
        inf.D = 72'dx;
    /////////////////////////////////
    //      Restock Amount           
    /////////////////////////////////
        for(i = 0; i < 4; i = i + 1)begin
            j = rand_stock.randomize();
            golden_stock = rand_stock.stock_id;
            inf.restock_valid = 1;
            restock_type[i] = golden_stock;
            inf.D.d_stock[0] = golden_stock;
            @(negedge clk)
            inf.restock_valid= 0;
            inf.D = 72'dx;
        end
    end

    else if (golden_act == Check_Valid_Date) begin
    /////////////////////////////////
    //            Date           
    /////////////////////////////////
        j = rand_date.randomize();
        golden_date = rand_date.date_id;
        inf.date_valid = 1;
        inf.D.d_date[0] = golden_date;
        @(negedge clk)
        inf.date_valid= 0;
        inf.D = 72'dx;
    /////////////////////////////////
    //            Data No.           
    /////////////////////////////////
        j = rand_data_no.randomize();
        golden_data_no = rand_data_no.data_no_id;
        inf.data_no_valid = 1;
        inf.D.d_data_no[0] = golden_data_no;
        @(negedge clk)
        inf.data_no_valid= 0;
        inf.D = 72'dx;
    end
end
endtask

task wait_out_valid_task;begin
    latency = 1;
    while (inf.out_valid !== 1'b1) begin
        latency = latency + 1;
        @(negedge clk);
    end
    total_latency = total_latency + latency;
end 
endtask

task cal_ans_task;begin
    golden_complete = 1;
    golden_message = No_Warn;

    //Dram
    dram_data[63:56] = golden_DRAM[65536 + golden_data_no * 8 + 7];
    dram_data[55:48] = golden_DRAM[65536 + golden_data_no * 8 + 6];
    dram_data[47:40] = golden_DRAM[65536 + golden_data_no * 8 + 5];
    dram_data[39:32] = golden_DRAM[65536 + golden_data_no * 8 + 4];
    dram_data[31:24] = golden_DRAM[65536 + golden_data_no * 8 + 3];
    dram_data[23:16] = golden_DRAM[65536 + golden_data_no * 8 + 2];
    dram_data[15:8] = golden_DRAM[65536 + golden_data_no * 8 + 1];
    dram_data[7:0] = golden_DRAM[65536 + golden_data_no * 8];
    dram_flower_stock[0] = dram_data[63:52];
    dram_flower_stock[1] = dram_data[51:40];
    dram_date.M = dram_data[35:32];
    dram_flower_stock[2] = dram_data[31:20];
    dram_flower_stock[3] = dram_data[19:8];
    dram_date.D = dram_data[4:0];

    w_data_reg = dram_data;
    //
    if(golden_act == Purchase)begin
        if ((golden_date.M > dram_date.M) || (golden_date.M == dram_date.M && golden_date.D >= dram_date.D)) begin
            case (golden_strategy)
                Strategy_A: begin
                    case (golden_mode)
                        Single: begin
                            if(dram_flower_stock[0] < 120) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 120;
                            end
                        end
                        Group_Order: begin
                            if(dram_flower_stock[0] < 480) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 480;
                            end
                        end
                        default: begin
                            if(dram_flower_stock[0] < 960) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 960;
                            end
                        end
                    endcase
                end 
                Strategy_B: begin
                    case (golden_mode)
                        Single: begin
                            if(dram_flower_stock[1] < 120) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[51:40] = dram_flower_stock[1] - 120;
                            end
                        end
                        Group_Order: begin
                            if(dram_flower_stock[1] < 480) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[51:40] = dram_flower_stock[1] - 480;
                            end
                        end
                        default: begin
                            if(dram_flower_stock[1] < 960) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[51:40] = dram_flower_stock[1] - 960;
                            end
                        end
                    endcase
                end 
                Strategy_C: begin
                    case (golden_mode)
                        Single: begin
                            if(dram_flower_stock[2] < 120) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[31:20] = dram_flower_stock[2] - 120;
                            end
                        end
                        Group_Order: begin
                            if(dram_flower_stock[2] < 480) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[31:20] = dram_flower_stock[2] - 480;
                            end
                        end
                        default: begin
                            if(dram_flower_stock[2] < 960) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[31:20] = dram_flower_stock[2] - 960;
                            end
                        end
                    endcase
                end 
                Strategy_D: begin
                    case (golden_mode)
                        Single: begin
                            if(dram_flower_stock[3] < 120) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[19:8] = dram_flower_stock[3] - 120;
                            end
                        end
                        Group_Order: begin
                            if(dram_flower_stock[3] < 480) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[19:8] = dram_flower_stock[3] - 480;
                            end
                        end
                        default: begin
                            if(dram_flower_stock[3] < 960) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[19:8] = dram_flower_stock[3] - 960;
                            end
                        end
                    endcase
                end 
                Strategy_E: begin
                    case (golden_mode)
                        Single: begin
                            if((dram_flower_stock[0] < 60) || (dram_flower_stock[1] < 60)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 60;
                                w_data_reg[51:40] = dram_flower_stock[1] - 60;
                            end
                        end
                        Group_Order: begin
                            if((dram_flower_stock[0] < 240) || (dram_flower_stock[1] < 240)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 240;
                                w_data_reg[51:40] = dram_flower_stock[1] - 240;
                            end
                        end
                        default: begin
                            if((dram_flower_stock[0] < 480) || (dram_flower_stock[1] < 480)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 480;
                                w_data_reg[51:40] = dram_flower_stock[1] - 480;
                            end
                        end
                    endcase
                end 
                Strategy_F: begin
                    case (golden_mode)
                        Single: begin
                            if((dram_flower_stock[2] < 60) || (dram_flower_stock[3] < 60)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[31:20] = dram_flower_stock[2] - 60;
                                w_data_reg[19:8] = dram_flower_stock[3] - 60;
                            end
                        end
                        Group_Order: begin
                            if((dram_flower_stock[2] < 240) || (dram_flower_stock[3] < 240)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[31:20] = dram_flower_stock[2] - 240;
                                w_data_reg[19:8] = dram_flower_stock[3] - 240;
                            end
                        end
                        default: begin
                            if((dram_flower_stock[2] < 480) || (dram_flower_stock[3] < 480)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[31:20] = dram_flower_stock[2] - 480;
                                w_data_reg[19:8] = dram_flower_stock[3] - 480;
                            end
                        end
                    endcase
                end
                Strategy_G: begin
                    case (golden_mode)
                        Single: begin
                            if((dram_flower_stock[0] < 60) || (dram_flower_stock[2] < 60)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 60;
                                w_data_reg[31:20] = dram_flower_stock[2] - 60;
                            end
                        end
                        Group_Order: begin
                            if((dram_flower_stock[0] < 240) || (dram_flower_stock[2] < 240)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 240;
                                w_data_reg[31:20] = dram_flower_stock[2] - 240;
                            end
                        end
                        default: begin
                            if((dram_flower_stock[0] < 480) || (dram_flower_stock[2] < 480)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 480;
                                w_data_reg[31:20] = dram_flower_stock[2] - 480;
                            end
                        end
                    endcase
                end 
                default: begin
                    case (golden_mode)
                        Single: begin
                            if((dram_flower_stock[0] < 30) || (dram_flower_stock[1] < 30) || (dram_flower_stock[2] < 30) || (dram_flower_stock[3] < 30)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 30;
                                w_data_reg[51:40] = dram_flower_stock[1] - 30;
                                w_data_reg[31:20] = dram_flower_stock[2] - 30;
                                w_data_reg[19:8] = dram_flower_stock[3] - 30;
                            end
                        end
                        Group_Order: begin
                            if((dram_flower_stock[0] < 120) || (dram_flower_stock[1] < 120) || (dram_flower_stock[2] < 120) || (dram_flower_stock[3] < 120)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 120;
                                w_data_reg[51:40] = dram_flower_stock[1] - 120;
                                w_data_reg[31:20] = dram_flower_stock[2] - 120;
                                w_data_reg[19:8] = dram_flower_stock[3] - 120;
                            end
                        end
                        default: begin
                            if((dram_flower_stock[0] < 240) || (dram_flower_stock[1] < 240) || (dram_flower_stock[2] < 240) || (dram_flower_stock[3] < 240)) begin
                                golden_complete = 0;
                                golden_message = Stock_Warn;
                            end
                            else begin
                                golden_complete = 1;
                                golden_message = No_Warn;
                                w_data_reg[63:52] = dram_flower_stock[0] - 240;
                                w_data_reg[51:40] = dram_flower_stock[1] - 240;
                                w_data_reg[31:20] = dram_flower_stock[2] - 240;
                                w_data_reg[19:8] = dram_flower_stock[3] - 240;
                            end
                        end
                    endcase
                end 
            endcase
        end
        else begin
            golden_complete = 0;
            golden_message = Date_Warn;
        end
        golden_DRAM[65536 + golden_data_no * 8 + 7] = w_data_reg[63:56];
        golden_DRAM[65536 + golden_data_no * 8 + 6] = w_data_reg[55:48];
        golden_DRAM[65536 + golden_data_no * 8 + 5] = w_data_reg[47:40];
        golden_DRAM[65536 + golden_data_no * 8 + 4] = w_data_reg[39:32];
        golden_DRAM[65536 + golden_data_no * 8 + 3] = w_data_reg[31:24];
        golden_DRAM[65536 + golden_data_no * 8 + 2] = w_data_reg[23:16];
        golden_DRAM[65536 + golden_data_no * 8 + 1] = w_data_reg[15:8];
        golden_DRAM[65536 + golden_data_no * 8] = w_data_reg[7:0];
    end
    else if(golden_act == Restock)begin
        w_data_reg[63:52] = (restock_type[0] + dram_flower_stock[0] > 4095) ? 4095 : restock_type[0] + dram_flower_stock[0];
        w_data_reg[51:40] = (restock_type[1] + dram_flower_stock[1] > 4095) ? 4095 : restock_type[1] + dram_flower_stock[1];
        w_data_reg[35:32] = golden_date.M;
        w_data_reg[31:20] = (restock_type[2] + dram_flower_stock[2] > 4095) ? 4095 : restock_type[2] + dram_flower_stock[2];
        w_data_reg[19:8] = (restock_type[3] + dram_flower_stock[3] > 4095) ? 4095 : restock_type[3] + dram_flower_stock[3];
        w_data_reg[4:0] = golden_date.D;
        if ((restock_type[0] + dram_flower_stock[0] > 4095) || (restock_type[1] + dram_flower_stock[1] > 4095) || (restock_type[2] + dram_flower_stock[2] > 4095) || (restock_type[3] + dram_flower_stock[3] > 4095))begin
            golden_complete = 0;
            golden_message = Restock_Warn;
        end
        else begin
            golden_complete = 1;
            golden_message = No_Warn;
        end
        golden_DRAM[65536 + golden_data_no * 8 + 7] = w_data_reg[63:56];
        golden_DRAM[65536 + golden_data_no * 8 + 6] = w_data_reg[55:48];
        golden_DRAM[65536 + golden_data_no * 8 + 5] = w_data_reg[47:40];
        golden_DRAM[65536 + golden_data_no * 8 + 4] = w_data_reg[39:32];
        golden_DRAM[65536 + golden_data_no * 8 + 3] = w_data_reg[31:24];
        golden_DRAM[65536 + golden_data_no * 8 + 2] = w_data_reg[23:16];
        golden_DRAM[65536 + golden_data_no * 8 + 1] = w_data_reg[15:8];
        golden_DRAM[65536 + golden_data_no * 8] = w_data_reg[7:0];
    end
    else begin
        if ((golden_date.M > dram_date.M) || (golden_date.M == dram_date.M && golden_date.D >= dram_date.D)) begin
            golden_complete = 1;
            golden_message = No_Warn;
        end
        else begin
            golden_complete = 0;
            golden_message = Date_Warn;
        end
    end
end
endtask

function string get_warn_str(Warn_Msg msg);
        case (msg)
            No_Warn:      return "No_Warn";
            Date_Warn:    return "Date_Warn";
            Stock_Warn:   return "Stock_Warn";
            Restock_Warn: return "Restock_Warn";
            default:      return "Unknown";
        endcase
endfunction

task check_ans_task;begin
    string warn_str, golden_str;
    if (inf.warn_msg !== golden_message)begin
        warn_str   = get_warn_str(inf.warn_msg);
        golden_str = get_warn_str(golden_message);
        $display("========================================================");     
        $display("                  Wrong Warning Message                 ");
        $display("       Your Warn_Msg is %s, golden Warn_Msg is %s      ", warn_str, golden_str);
        $display("========================================================"); 
        @(negedge clk);
        $finish;
    end
    if (inf.complete !== golden_complete)begin
        $display("========================================================");     
        $display("                      Wrong Complete                    ");
        $display("       Your Complete is %d, golden Complete is %d      ", inf.complete,golden_complete);
        $display("========================================================");  
        @(negedge clk);
        $finish;
    end
    $display("%0sPASS PATTERN NO.%4d %0sCycles: %3d%0s",txt_blue_prefix, pat_cnt, txt_green_prefix, latency, reset_color);
end
endtask


task pass_task; begin
    $display("\033[1;33m                `oo+oy+`                            \033[1;35m Congratulation!!! \033[1;0m                                   ");
    $display("\033[1;33m               /h/----+y        `+++++:             \033[1;35m PASS This Lab........Maybe \033[1;0m                          ");
    $display("\033[1;33m             .y------:m/+ydoo+:y:---:+o             \033[1;35m Total Latency : %-10d\033[1;0m                                ", total_latency);
    $display("\033[1;33m              o+------/y--::::::+oso+:/y                                                                                     ");
    $display("\033[1;33m              s/-----:/:----------:+ooy+-                                                                                    ");
    $display("\033[1;33m             /o----------------/yhyo/::/o+/:-.`                                                                              ");
    $display("\033[1;33m            `ys----------------:::--------:::+yyo+                                                                           ");
    $display("\033[1;33m            .d/:-------------------:--------/--/hos/                                                                         ");
    $display("\033[1;33m            y/-------------------::ds------:s:/-:sy-                                                                         ");
    $display("\033[1;33m           +y--------------------::os:-----:ssm/o+`                                                                          ");
    $display("\033[1;33m          `d:-----------------------:-----/+o++yNNmms                                                                        ");
    $display("\033[1;33m           /y-----------------------------------hMMMMN.                                                                      ");
    $display("\033[1;33m           o+---------------------://:----------:odmdy/+.                                                                    ");
    $display("\033[1;33m           o+---------------------::y:------------::+o-/h                                                                    ");
    $display("\033[1;33m           :y-----------------------+s:------------/h:-:d                                                                    ");
    $display("\033[1;33m           `m/-----------------------+y/---------:oy:--/y                                                                    ");
    $display("\033[1;33m            /h------------------------:os++/:::/+o/:--:h-                                                                    ");
    $display("\033[1;33m         `:+ym--------------------------://++++o/:---:h/                                                                     ");
    $display("\033[1;31m        `hhhhhoooo++oo+/:\033[1;33m--------------------:oo----\033[1;31m+dd+                                                 ");
    $display("\033[1;31m         shyyyhhhhhhhhhhhso/:\033[1;33m---------------:+/---\033[1;31m/ydyyhs:`                                              ");
    $display("\033[1;31m         .mhyyyyyyhhhdddhhhhhs+:\033[1;33m----------------\033[1;31m:sdmhyyyyyyo:                                            ");
    $display("\033[1;31m        `hhdhhyyyyhhhhhddddhyyyyyo++/:\033[1;33m--------\033[1;31m:odmyhmhhyyyyhy                                            ");
    $display("\033[1;31m        -dyyhhyyyyyyhdhyhhddhhyyyyyhhhs+/::\033[1;33m-\033[1;31m:ohdmhdhhhdmdhdmy:                                           ");
    $display("\033[1;31m         hhdhyyyyyyyyyddyyyyhdddhhyyyyyhhhyyhdhdyyhyys+ossyhssy:-`                                                           ");
    $display("\033[1;31m         `Ndyyyyyyyyyyymdyyyyyyyhddddhhhyhhhhhhhhy+/:\033[1;33m-------::/+o++++-`                                            ");
    $display("\033[1;31m          dyyyyyyyyyyyyhNyydyyyyyyyyyyhhhhyyhhy+/\033[1;33m------------------:/ooo:`                                         ");
    $display("\033[1;31m         :myyyyyyyyyyyyyNyhmhhhyyyyyhdhyyyhho/\033[1;33m-------------------------:+o/`                                       ");
    $display("\033[1;31m        /dyyyyyyyyyyyyyyddmmhyyyyyyhhyyyhh+:\033[1;33m-----------------------------:+s-                                      ");
    $display("\033[1;31m      +dyyyyyyyyyyyyyyydmyyyyyyyyyyyyyds:\033[1;33m---------------------------------:s+                                      ");
    $display("\033[1;31m      -ddhhyyyyyyyyyyyyyddyyyyyyyyyyyhd+\033[1;33m------------------------------------:oo              `-++o+:.`             ");
    $display("\033[1;31m       `/dhshdhyyyyyyyyyhdyyyyyyyyyydh:\033[1;33m---------------------------------------s/            -o/://:/+s             ");
    $display("\033[1;31m         os-:/oyhhhhyyyydhyyyyyyyyyds:\033[1;33m----------------------------------------:h:--.`      `y:------+os            ");
    $display("\033[1;33m         h+-----\033[1;31m:/+oosshdyyyyyyyyhds\033[1;33m-------------------------------------------+h//o+s+-.` :o-------s/y  ");
    $display("\033[1;33m         m:------------\033[1;31mdyyyyyyyyymo\033[1;33m--------------------------------------------oh----:://++oo------:s/d  ");
    $display("\033[1;33m        `N/-----------+\033[1;31mmyyyyyyyydo\033[1;33m---------------------------------------------sy---------:/s------+o/d  ");
    $display("\033[1;33m        .m-----------:d\033[1;31mhhyyyyyyd+\033[1;33m----------------------------------------------y+-----------+:-----oo/h  ");
    $display("\033[1;33m        +s-----------+N\033[1;31mhmyyyyhd/\033[1;33m----------------------------------------------:h:-----------::-----+o/m  ");
    $display("\033[1;33m        h/----------:d/\033[1;31mmmhyyhh:\033[1;33m-----------------------------------------------oo-------------------+o/h  ");
    $display("\033[1;33m       `y-----------so /\033[1;31mNhydh:\033[1;33m-----------------------------------------------/h:-------------------:soo  ");
    $display("\033[1;33m    `.:+o:---------+h   \033[1;31mmddhhh/:\033[1;33m---------------:/osssssoo+/::---------------+d+//++///::+++//::::::/y+`  ");
    $display("\033[1;33m   -s+/::/--------+d.   \033[1;31mohso+/+y/:\033[1;33m-----------:yo+/:-----:/oooo/:----------:+s//::-.....--:://////+/:`    ");
    $display("\033[1;33m   s/------------/y`           `/oo:--------:y/-------------:/oo+:------:/s:                                                 ");
    $display("\033[1;33m   o+:--------::++`              `:so/:-----s+-----------------:oy+:--:+s/``````                                             ");
    $display("\033[1;33m    :+o++///+oo/.                   .+o+::--os-------------------:oy+oo:`/o+++++o-                                           ");
    $display("\033[1;33m       .---.`                          -+oo/:yo:-------------------:oy-:h/:---:+oyo                                          ");
    $display("\033[1;33m                                          `:+omy/---------------------+h:----:y+//so                                         ");
    $display("\033[1;33m                                              `-ys:-------------------+s-----+s///om                                         ");
    $display("\033[1;33m                                                 -os+::---------------/y-----ho///om                                         ");
    $display("\033[1;33m                                                    -+oo//:-----------:h-----h+///+d                                         ");
    $display("\033[1;33m                                                       `-oyy+:---------s:----s/////y                                         ");
    $display("\033[1;33m                                                           `-/o+::-----:+----oo///+s                                         ");
    $display("\033[1;33m                                                               ./+o+::-------:y///s:                                         ");
    $display("\033[1;33m                                                                   ./+oo/-----oo/+h                                          ");
    $display("\033[1;33m                                                                       `://++++syo`                                          ");
    $display("\033[1;0m"); 
    $finish;
end 
endtask

endprogram
