//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//   (C) Copyright Laboratory System Integration and Silicon Implementation
//   All Right Reserved
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   ICLAB 2021 Final Project: Customized ISA Processor
//   Author              : Hsi-Hao Huang
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   File Name   : CPU.v
//   Module Name : CPU.v
//   Release version : V1.0 (Release Date: 2021-May)
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//############################################################################
//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

//
//                        oo0oo
//                       o8888888o           _   _         ____
//                       88" . "88          | \ | | ___   | __ ) _   _  __ _
//                       (| -_- |)          |  \| |/ _ \  |  _ \| | | |/ _` |
//                       0\  =  /0          | |\  | (_) | | |_) | |_| | (_| |
//                     ___/`---'\___        |_| \_|\___/  |____/ \__,_|\__, |
//                   .' \\|     |// '.                                 |___/
//                  / \\|||  :  |||// \
//                 / _||||| -:- |||||- \
//                |   | \\\  - /// |   |
//                | \_|  ''\---/''  |_/ |
//                \  .-\__  '-'  ___/-. /
//              ___'. .'  /--.--\  `. .'___
//           ."" '<  `.___\_<|>_/___.' >' "".
//          | | :  `- \`.;`\ _ /`;.`/ - ` : | |
//          \  \ `_.   \_ __\ /__ _/   .-` /  /
//      =====`-.____`.___ \_____/___.-`___.-'=====
//                        `=---='
//
//############################################################################
module CPU(

    clk,
    rst_n,

    IO_stall,

    awid_m_inf,
    awaddr_m_inf,
    awsize_m_inf,
    awburst_m_inf,
    awlen_m_inf,
    awvalid_m_inf,
    awready_m_inf,

    wdata_m_inf,
    wlast_m_inf,
    wvalid_m_inf,
    wready_m_inf,

    bid_m_inf,
    bresp_m_inf,
    bvalid_m_inf,
    bready_m_inf,

    arid_m_inf,
    araddr_m_inf,
    arlen_m_inf,
    arsize_m_inf,
    arburst_m_inf,
    arvalid_m_inf,

    arready_m_inf,
    rid_m_inf,
    rdata_m_inf,
    rresp_m_inf,
    rlast_m_inf,
    rvalid_m_inf,
    rready_m_inf

  );
  // Input port
  input  wire clk, rst_n;
  // Output port
  output reg  IO_stall;

  parameter ID_WIDTH = 4 , ADDR_WIDTH = 32, DATA_WIDTH = 16, DRAM_NUMBER=2, WRIT_NUMBER=1;

  // AXI Interface wire connecttion for pseudo DRAM read/write
  /* Hint:
    your AXI-4 interface could be designed as convertor in submodule(which used reg for output signal),
    therefore I declared output of AXI as wire in CPU
  */



  // axi write address channel
  output  wire [WRIT_NUMBER * ID_WIDTH-1:0]        awid_m_inf;
  output  wire [WRIT_NUMBER * ADDR_WIDTH-1:0]    awaddr_m_inf;
  output  wire [WRIT_NUMBER * 3 -1:0]            awsize_m_inf;
  output  wire [WRIT_NUMBER * 2 -1:0]           awburst_m_inf;
  output  wire [WRIT_NUMBER * 7 -1:0]             awlen_m_inf;
  output  wire [WRIT_NUMBER-1:0]                awvalid_m_inf;
  input   wire [WRIT_NUMBER-1:0]                awready_m_inf;
  // axi write data channel
  output  wire [WRIT_NUMBER * DATA_WIDTH-1:0]     wdata_m_inf;
  output  wire [WRIT_NUMBER-1:0]                  wlast_m_inf;
  output  wire [WRIT_NUMBER-1:0]                 wvalid_m_inf;
  input   wire [WRIT_NUMBER-1:0]                 wready_m_inf;
  // axi write response channel
  input   wire [WRIT_NUMBER * ID_WIDTH-1:0]         bid_m_inf;
  input   wire [WRIT_NUMBER * 2 -1:0]             bresp_m_inf;
  input   wire [WRIT_NUMBER-1:0]             	   bvalid_m_inf;
  output  wire [WRIT_NUMBER-1:0]                 bready_m_inf;
  // -----------------------------
  // axi read address channel
  output  wire [DRAM_NUMBER * ID_WIDTH-1:0]       arid_m_inf;
  output  wire [DRAM_NUMBER * ADDR_WIDTH-1:0]   araddr_m_inf;
  output  wire [DRAM_NUMBER * 7 -1:0]            arlen_m_inf;
  output  wire [DRAM_NUMBER * 3 -1:0]           arsize_m_inf;
  output  wire [DRAM_NUMBER * 2 -1:0]          arburst_m_inf;
  output  wire [DRAM_NUMBER-1:0]               arvalid_m_inf;
  input   wire [DRAM_NUMBER-1:0]               arready_m_inf;
  // -----------------------------
  // axi read data channel
  input   wire [DRAM_NUMBER * ID_WIDTH-1:0]         rid_m_inf;
  input   wire [DRAM_NUMBER * DATA_WIDTH-1:0]     rdata_m_inf;
  input   wire [DRAM_NUMBER * 2 -1:0]             rresp_m_inf;
  input   wire [DRAM_NUMBER-1:0]                  rlast_m_inf;
  input   wire [DRAM_NUMBER-1:0]                 rvalid_m_inf;
  output  wire [DRAM_NUMBER-1:0]                 rready_m_inf;
  // -----------------------------

  //
  //
  //
  /* Register in each core:
    There are sixteen registers in your CPU. You should not change the name of those registers.
    TA will check the value in each register when your core is not busy.
    If you change the name of registers below, you must get the fail in this lab.
  */

  reg signed [15:0] core_r0 , core_r1 , core_r2 , core_r3 ;
  reg signed [15:0] core_r4 , core_r5 , core_r6 , core_r7 ;
  reg signed [15:0] core_r8 , core_r9 , core_r10, core_r11;
  reg signed [15:0] core_r12, core_r13, core_r14, core_r15;


//###########################################
//
// Wrtie down your design below
//
//###########################################

//####################################################
//               reg & wire
//####################################################
reg awvalid_reg, wvalid_reg;
reg arvalid_data, arvalid_inst;
reg [15:0] instruction;
reg [2:0] opcode;
reg [3:0] rs, rt, rd;
reg func;
reg signed [4:0] immediate, immediate_br;
reg signed [10:0] jump_addr; 
reg [10:0] program_cnt; 
reg signed [10:0] program_cnt_add;
reg [1:0] current_state, next_state;
reg [2:0] CS, NS;
reg jump_flag;
reg sram_web, sram_web_delay;
reg [6:0] addr, sram_addr;
reg [15:0] sram_in_reg;
wire [15:0] sram_out_tmp;
reg [15:0] sram_out_reg;
reg [15:0] sram_bus;
reg out_valid_cache;
reg signed [15:0] rs_data, rt_data, rd_data, br_rs, br_rt;
reg signed [15:0] alu_in_1, alu_in_2, alu_add_sub;
wire signed [31:0] mult_out;
reg delay_STALL;  //delay due to write back
reg signed [15:0] store_data;
reg ready2new;
reg inst_valid, data_valid;
reg [3:0] inst_tag, data_tag;
//==========================================
//         FSM
//==========================================
parameter IF  = 2'd0;   //instruction fetch
parameter EXE = 2'd1;   //execute
parameter MEM = 2'd2;   //memory access (load/store)
localparam IDLE   = 3'd0;   //ready to access cache
localparam READ   = 3'd1;   //read sram after refetch
localparam DELAY  = 3'd2;   //sram loading delay
localparam OUTPUT = 3'd7;   //output inst or data to execute 
localparam FETCH  = 3'd4;   //if cache miss 
localparam DELAY2 = 3'd6;
localparam WRITE  = 3'd5;   //write both dram and sram
//**********************************
//**********  main  ****************
//**********************************
always @(posedge clk or negedge rst_n)begin 
  if(!rst_n) current_state <= IF;
  else current_state <= next_state;
end

always @(*)begin
  case (current_state)
    IF: begin
      if((&CS) && !jump_flag) next_state = EXE;
      else next_state = IF;
    end
    EXE: begin
      if(opcode[1]) next_state = MEM;
      else next_state = IF;
    end
    MEM: begin
      if(out_valid_cache) next_state = IF;
      else next_state = MEM;
    end
    default: next_state = IF;
  endcase
end
//**********************************
//**********  cache  ***************
//**********************************
always @(posedge clk or negedge rst_n)begin 
  if(!rst_n) CS <= IDLE;
  else CS <= NS;
end

always @(*)begin
  case (CS)
    IDLE: begin
      if(current_state == IF) begin
        if(inst_valid && (inst_tag == program_cnt[10:7])) NS = DELAY;   //hit
        else NS = FETCH;  //miss
      end 
      else if ((current_state == MEM) && !opcode[0]) begin
        if(data_valid && (data_tag == alu_add_sub[10:7])) NS = DELAY;   //hit
        else NS = FETCH;  //miss
      end
      else if ((current_state == MEM) && opcode[0]) NS = WRITE;
      else NS = IDLE;
    end
    READ: NS = DELAY;
    DELAY: NS = DELAY2;
    DELAY2: NS = OUTPUT;
    OUTPUT: NS = IDLE;
    FETCH: begin
      if(|rlast_m_inf) NS = READ;
      else NS = FETCH;
    end
    WRITE: begin
      if(bvalid_m_inf) NS = IDLE;
      else NS = WRITE;
    end
    default: NS = IDLE;
  endcase
end
//==========================================
//         Cahce hit or miss logic
//==========================================
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) inst_valid <= 0;
  else begin
    if(rlast_m_inf[1]) inst_valid <= 1;
    else inst_valid <= inst_valid;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) data_valid <= 0;
  else begin
    if(rlast_m_inf[0]) data_valid <= 1;
    else data_valid <= data_valid;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) inst_tag <= 0;
  else begin
    if(rlast_m_inf[1]) inst_tag <= program_cnt[10:7];
    else inst_tag <= inst_tag;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) data_tag <= 0;
  else begin
    if(rlast_m_inf[0]) data_tag <= alu_add_sub[10:7];
    else data_tag <= data_tag;
  end
end
//==========================================
//         memory ctrl
//==========================================
//**********************************
//********** AXI HOLD **************
//**********************************
//WRITE
assign awid_m_inf = 8'b00000000;	//MASTER
assign awburst_m_inf = 4'b0101;	//INCR
assign awsize_m_inf = 6'b001001;	//for 2 Bytes, 16-bits
assign awlen_m_inf = 7'd0;	//exact number of transfer
//READ
assign arid_m_inf = 8'b00000000; 	//MASTER
assign arburst_m_inf = 4'b0101;	//INCR
assign arsize_m_inf = 6'b001001;	//for 2 Bytes, 16-bits
assign arlen_m_inf = 14'd16383; 	//exact number of transfer
assign rready_m_inf = 2'b11; 	//master always ready to receive
//RESPONSE
assign bready_m_inf = 1'b1;
//**********************************
//********** AXI(DRAM) *************
//**********************************
//WRITE
assign awaddr_m_inf = {20'd1, alu_add_sub[10:0], 1'd0};
assign awvalid_m_inf = awvalid_reg;

assign wdata_m_inf = store_data;
assign wlast_m_inf = wvalid_reg;
assign wvalid_m_inf = wvalid_reg;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) awvalid_reg <= 0;
  else if ((NS == WRITE) && (CS != NS)) awvalid_reg <= 1;
  else if (awready_m_inf) awvalid_reg <= 0;
  else awvalid_reg <= awvalid_reg;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) wvalid_reg <= 0;
  else begin
    if(CS == WRITE) begin
      if(awready_m_inf) wvalid_reg <= 1'b1;
      else if(wready_m_inf) wvalid_reg <= 1'b0; 
    end
    else wvalid_reg <= 1'b0;
  end
end
//READ
assign araddr_m_inf = {20'd1, program_cnt[10:7], 8'd0, 20'd1, alu_add_sub[10:7], 8'd0};
assign arvalid_m_inf = {arvalid_inst, arvalid_data};

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) arvalid_inst <= 0;
  else if ((current_state == IF) && (NS == FETCH) && (CS != NS)) arvalid_inst <= 1;
  else if (arready_m_inf[1]) arvalid_inst <= 0;
  else arvalid_inst <= arvalid_inst;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) arvalid_data <= 0;
  else if ((current_state!= IF) && (NS == FETCH) && (CS != NS)) arvalid_data <= 1;
  else if (arready_m_inf[0]) arvalid_data <= 0;
  else arvalid_data <= arvalid_data;
end
//**********************************
//************  SRAM  **************
//**********************************
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) addr <= 0;
  else begin
    if(|rvalid_m_inf) addr <= addr + 1;
    else addr <= addr;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) sram_web <= 0;
  else begin
    if(|arready_m_inf) sram_web <= 0;  // DRAM put to SRAM (start)
    else if(addr == 127) sram_web <= 1;  // DRAM put to SRAM (end)
    else if(data_tag == alu_add_sub[10:7] && wvalid_m_inf) sram_web <= 0;  // store (start)
    else if(data_tag == alu_add_sub[10:7] && bvalid_m_inf) sram_web <= 1;  // store (end)
    else sram_web <= sram_web;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) sram_web_delay <= 0;
  else if(bvalid_m_inf) sram_web_delay <= 1;
  else sram_web_delay <= sram_web;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) sram_addr <= 0;
  else begin
    if(CS == FETCH) sram_addr <= addr;
    else begin
      if(current_state == IF) sram_addr <= program_cnt;
      else  sram_addr <= alu_add_sub[10:0];
    end
  end
end

/*
if the instruction is written from dram to sram, it will be upper half of rdata
else if the datais written from dram to sram, it will be lower half of rdata and only when load mode
as for write mode, there is no need to fetch from dram, just put the store_data back
*/

always @(posedge clk) begin
  sram_in_reg[0 ] <= rdata_m_inf[16] | ((CS != WRITE) & rdata_m_inf[0 ] | (CS == WRITE) & store_data[0 ]);
  sram_in_reg[1 ] <= rdata_m_inf[17] | ((CS != WRITE) & rdata_m_inf[1 ] | (CS == WRITE) & store_data[1 ]);
  sram_in_reg[2 ] <= rdata_m_inf[18] | ((CS != WRITE) & rdata_m_inf[2 ] | (CS == WRITE) & store_data[2 ]);
  sram_in_reg[3 ] <= rdata_m_inf[19] | ((CS != WRITE) & rdata_m_inf[3 ] | (CS == WRITE) & store_data[3 ]);
  sram_in_reg[4 ] <= rdata_m_inf[20] | ((CS != WRITE) & rdata_m_inf[4 ] | (CS == WRITE) & store_data[4 ]);
  sram_in_reg[5 ] <= rdata_m_inf[21] | ((CS != WRITE) & rdata_m_inf[5 ] | (CS == WRITE) & store_data[5 ]);
  sram_in_reg[6 ] <= rdata_m_inf[22] | ((CS != WRITE) & rdata_m_inf[6 ] | (CS == WRITE) & store_data[6 ]);
  sram_in_reg[7 ] <= rdata_m_inf[23] | ((CS != WRITE) & rdata_m_inf[7 ] | (CS == WRITE) & store_data[7 ]);
  sram_in_reg[8 ] <= rdata_m_inf[24] | ((CS != WRITE) & rdata_m_inf[8 ] | (CS == WRITE) & store_data[8 ]);
  sram_in_reg[9 ] <= rdata_m_inf[25] | ((CS != WRITE) & rdata_m_inf[9 ] | (CS == WRITE) & store_data[9 ]);
  sram_in_reg[10] <= rdata_m_inf[26] | ((CS != WRITE) & rdata_m_inf[10] | (CS == WRITE) & store_data[10]);
  sram_in_reg[11] <= rdata_m_inf[27] | ((CS != WRITE) & rdata_m_inf[11] | (CS == WRITE) & store_data[11]);
  sram_in_reg[12] <= rdata_m_inf[28] | ((CS != WRITE) & rdata_m_inf[12] | (CS == WRITE) & store_data[12]);
  sram_in_reg[13] <= rdata_m_inf[29] | ((CS != WRITE) & rdata_m_inf[13] | (CS == WRITE) & store_data[13]);
  sram_in_reg[14] <= rdata_m_inf[30] | ((CS != WRITE) & rdata_m_inf[14] | (CS == WRITE) & store_data[14]);
  sram_in_reg[15] <= rdata_m_inf[31] | ((CS != WRITE) & rdata_m_inf[15] | (CS == WRITE) & store_data[15]);
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) sram_out_reg <= 0;
  else sram_out_reg <= sram_out_tmp;
end

always @(*) begin
  sram_bus = sram_out_reg & {16{&CS}};
end

always @(*) begin
  if(((&CS) | bvalid_m_inf) && (current_state != IF)) out_valid_cache = 1;
  else out_valid_cache = 0;
end

//==========================================
//         ALU
//==========================================
always @(*) begin
  jump_flag = (sram_bus[15] & sram_bus[13]);
end

always @(*) begin
  program_cnt_add = program_cnt + 11'd1;
end

always @(*) begin
  ready2new = ((next_state == IF) && (current_state != next_state));
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) program_cnt <= 0;
  else begin
    if ((current_state == IF) && jump_flag) program_cnt <= jump_addr;
    else if(ready2new) begin
      if(opcode[2] && (br_rs == br_rt)) program_cnt <= program_cnt_add + immediate_br;
      else program_cnt <= program_cnt_add;
    end
    else program_cnt <= program_cnt;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) instruction <= 0;
  else if (next_state == EXE) instruction <= sram_bus;
  else instruction <= instruction;
end

always @(*) opcode = instruction[15:13];
always @(*) rs = instruction[12:9];
always @(*) rt = instruction[8:5];
always @(*) rd = instruction[4:1];
always @(*) func = instruction[0];
always @(*) immediate_br = instruction[4:0];
always @(*) immediate = sram_bus[4:0];
always @(*) jump_addr = sram_bus[11:1];

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) alu_in_1 <= 0;
  else begin
    if(next_state == EXE) alu_in_1 <= rs_data;
    else alu_in_1 <= alu_in_1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) alu_in_2 <= 0;
  else begin
    if(next_state == EXE) begin
      if(sram_bus[14]) alu_in_2 <= immediate;   // sign(rs+immediate)*2
      else alu_in_2 <= rt_data;
    end
    else alu_in_2 <= alu_in_2;
  end
end

DW02_mult_2_stage #(16, 16) mul0(.A(alu_in_1), .B(alu_in_2), .TC(1'b1), .CLK(clk), .PRODUCT(mult_out));

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) alu_add_sub <= 0;
  else begin
    if((opcode == 3'd0) && func)  alu_add_sub <= alu_in_1 - alu_in_2;
    else alu_add_sub <= alu_in_1 + alu_in_2;
  end
end
//==========================================
//         Core Value
//==========================================

always @(*) begin
  if(opcode[0] && !func) begin
    if(alu_in_2 > alu_in_1) rd_data = 16'd1;
    else rd_data = 16'd0;
  end
  else if (opcode[0] && func) rd_data = mult_out;
  else rd_data = alu_add_sub;
end

always@(*) begin
  if(current_state == IF) begin
    case (sram_bus[12:9])
      'd0 : rs_data = core_r0;
      'd1 : rs_data = core_r1;
      'd2 : rs_data = core_r2;
      'd3 : rs_data = core_r3;
      'd4 : rs_data = core_r4;
      'd5 : rs_data = core_r5;
      'd6 : rs_data = core_r6;
      'd7 : rs_data = core_r7;
      'd8 : rs_data = core_r8;
      'd9 : rs_data = core_r9;
      'd10: rs_data = core_r10;
      'd11: rs_data = core_r11;
      'd12: rs_data = core_r12;
      'd13: rs_data = core_r13;
      'd14: rs_data = core_r14;
      'd15: rs_data = core_r15;
    endcase
  end
  else begin
    case (rs)
      'd0 : rs_data = core_r0;
      'd1 : rs_data = core_r1;
      'd2 : rs_data = core_r2;
      'd3 : rs_data = core_r3;
      'd4 : rs_data = core_r4;
      'd5 : rs_data = core_r5;
      'd6 : rs_data = core_r6;
      'd7 : rs_data = core_r7;
      'd8 : rs_data = core_r8;
      'd9 : rs_data = core_r9;
      'd10: rs_data = core_r10;
      'd11: rs_data = core_r11;
      'd12: rs_data = core_r12;
      'd13: rs_data = core_r13;
      'd14: rs_data = core_r14;
      'd15: rs_data = core_r15;
    endcase
  end
end

always @(*) begin
  case (sram_bus[8:5])
    'd0: rt_data = core_r0;
    'd1: rt_data = core_r1;
    'd2: rt_data = core_r2;
    'd3: rt_data = core_r3;
    'd4: rt_data = core_r4;
    'd5: rt_data = core_r5;
    'd6: rt_data = core_r6;
    'd7: rt_data = core_r7;
    'd8: rt_data = core_r8;
    'd9: rt_data = core_r9;
    'd10: rt_data = core_r10;
    'd11: rt_data = core_r11;
    'd12: rt_data = core_r12;
    'd13: rt_data = core_r13;
    'd14: rt_data = core_r14;
    'd15: rt_data = core_r15;
    default: rt_data = 0;
  endcase
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    core_r0  <= 0;
    core_r1  <= 0;
    core_r2  <= 0;
    core_r3  <= 0;
    core_r4  <= 0;
    core_r5  <= 0;
    core_r6  <= 0;
    core_r7  <= 0;
    core_r8  <= 0;
    core_r9  <= 0;
    core_r10 <= 0;
    core_r11 <= 0;
    core_r12 <= 0;
    core_r13 <= 0;
    core_r14 <= 0;
    core_r15 <= 0;
  end
  else if(!delay_STALL)begin
    case (rd)
      'd0:  core_r0  <= rd_data;
      'd1:  core_r1  <= rd_data;
      'd2:  core_r2  <= rd_data;
      'd3:  core_r3  <= rd_data;
      'd4:  core_r4  <= rd_data;
      'd5:  core_r5  <= rd_data;
      'd6:  core_r6  <= rd_data;
      'd7:  core_r7  <= rd_data;
      'd8:  core_r8  <= rd_data;
      'd9:  core_r9  <= rd_data;
      'd10: core_r10 <= rd_data;
      'd11: core_r11 <= rd_data;
      'd12: core_r12 <= rd_data;
      'd13: core_r13 <= rd_data;
      'd14: core_r14 <= rd_data;
      'd15: core_r15 <= rd_data;
    endcase
  end
  else if (out_valid_cache && (opcode[0] == 0)) begin   // when Load stage
    case (rt)
      'd0:  core_r0  <= sram_bus;
      'd1:  core_r1  <= sram_bus;
      'd2:  core_r2  <= sram_bus;
      'd3:  core_r3  <= sram_bus;
      'd4:  core_r4  <= sram_bus;
      'd5:  core_r5  <= sram_bus;
      'd6:  core_r6  <= sram_bus;
      'd7:  core_r7  <= sram_bus;
      'd8:  core_r8  <= sram_bus;
      'd9:  core_r9  <= sram_bus;
      'd10: core_r10 <= sram_bus;
      'd11: core_r11 <= sram_bus;
      'd12: core_r12 <= sram_bus;
      'd13: core_r13 <= sram_bus;
      'd14: core_r14 <= sram_bus;
      'd15: core_r15 <= sram_bus;
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) store_data <= 0;
  else begin
    case (rt)
      'd0:  store_data <= core_r0;
      'd1:  store_data <= core_r1;
      'd2:  store_data <= core_r2;
      'd3:  store_data <= core_r3;
      'd4:  store_data <= core_r4;
      'd5:  store_data <= core_r5;
      'd6:  store_data <= core_r6;
      'd7:  store_data <= core_r7;
      'd8:  store_data <= core_r8;
      'd9:  store_data <= core_r9;
      'd10: store_data <= core_r10;
      'd11: store_data <= core_r11;
      'd12: store_data <= core_r12;
      'd13: store_data <= core_r13;
      'd14: store_data <= core_r14;
      'd15: store_data <= core_r15;
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) br_rs <= 0;
  else begin
    case (sram_bus[12:9])
      'd0:  br_rs <= core_r0;
      'd1:  br_rs <= core_r1;
      'd2:  br_rs <= core_r2;
      'd3:  br_rs <= core_r3;
      'd4:  br_rs <= core_r4;
      'd5:  br_rs <= core_r5;
      'd6:  br_rs <= core_r6;
      'd7:  br_rs <= core_r7;
      'd8:  br_rs <= core_r8;
      'd9:  br_rs <= core_r9;
      'd10: br_rs <= core_r10;
      'd11: br_rs <= core_r11;
      'd12: br_rs <= core_r12;
      'd13: br_rs <= core_r13;
      'd14: br_rs <= core_r14;
      'd15: br_rs <= core_r15; 
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) br_rt <= 0;
  else br_rt <= rt_data;
end

//==========================================
//         Output
//==========================================
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) delay_STALL <= 1;
  else begin
    if(ready2new && (opcode[2:1] == 2'd0)) delay_STALL <= 0;
    else delay_STALL <= 1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) IO_stall <= 1;
  else begin
    if((next_state == IF) && ((current_state != next_state) || jump_flag)) begin
      if(jump_flag) IO_stall <= 0;
      else if (opcode[2:1] == 2'd0) IO_stall <= 1;
      else IO_stall <= 0;
    end
    else begin
      IO_stall <= delay_STALL;
    end
  end
end

SRAM_Cache u_MEM(
  .addr({(current_state == IF), sram_addr}), 
  .sram_in(sram_in_reg), 
  .sram_out(sram_out_tmp), 
  .CK(clk), 
  .WEB(sram_web_delay)
  );


endmodule


module SRAM_Cache(
  addr, sram_in, sram_out, CK, WEB
);
input [7:0] addr;
input [15:0] sram_in;
input CK, WEB;
output [15:0] sram_out;

sram_256by16 MEM(
  .A0(addr[0]),.A1(addr[1]),.A2(addr[2]),.A3(addr[3]),.A4(addr[4]),.A5(addr[5]),.A6(addr[6]),.A7(addr[7]),
  .DO0(sram_out[0]),.DO1(sram_out[1]),.DO2(sram_out[2]),.DO3(sram_out[3]),.DO4(sram_out[4]),.DO5(sram_out[5]),.DO6(sram_out[6]),.DO7(sram_out[7]),
  .DO8(sram_out[8]),.DO9(sram_out[9]),.DO10(sram_out[10]),.DO11(sram_out[11]),.DO12(sram_out[12]),.DO13(sram_out[13]),.DO14(sram_out[14]),.DO15(sram_out[15]),

  .DI0(sram_in[0]),.DI1(sram_in[1]),.DI2(sram_in[2]),.DI3(sram_in[3]),.DI4(sram_in[4]),.DI5(sram_in[5]),.DI6(sram_in[6]),.DI7(sram_in[7]),
  .DI8(sram_in[8]),.DI9(sram_in[9]),.DI10(sram_in[10]),.DI11(sram_in[11]),.DI12(sram_in[12]),.DI13(sram_in[13]),.DI14(sram_in[14]),.DI15(sram_in[15]),
  .CK(CK),.WEB(WEB),.OE(1'b1),.CS(1'b1));
endmodule
