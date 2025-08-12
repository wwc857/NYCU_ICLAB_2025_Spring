//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//   (C) Copyright Laboratory System Integration and Silicon Implementation
//   All Right Reserved
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   ICLAB 2023 Fall
//   Lab04 Exercise		: Two Head Attention
//   Author     		: Yu-Chi Lin (a6121461214.st12@nycu.edu.tw)
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   File Name   : ATTN.v
//   Module Name : ATTN
//   Release version : V1.0 (Release Date: 2025-3)
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//############################################################################


module ATTN(
    //Input Port
    clk,
    rst_n,

    in_valid,
    in_str,
    q_weight,
    k_weight,
    v_weight,
    out_weight,

    //Output Port
    out_valid,
    out
    );

//---------------------------------------------------------------------
//   PARAMETER
//---------------------------------------------------------------------

// IEEE floating point parameter
parameter inst_sig_width = 23;
parameter inst_exp_width = 8;
parameter inst_ieee_compliance = 0;
parameter inst_arch_type = 0;
parameter inst_arch = 0;
parameter inst_faithful_round = 0;
parameter sqare_root_2 = 32'b00111111101101010000010011110011;

parameter IDLE = 3'd0;
parameter LOAD = 3'd1;
parameter QK = 3'd2;
parameter CAL = 3'd3;
parameter OUT = 3'd4;

input rst_n, clk, in_valid;
input [inst_sig_width+inst_exp_width:0] in_str, q_weight, k_weight, v_weight, out_weight;

output reg	out_valid;
output reg [inst_sig_width+inst_exp_width:0] out;


//---------------------------------------------------------------------
//   Reg & Wires
//---------------------------------------------------------------------
reg [2:0] current_state, next_state;
//LOAD
reg [inst_sig_width+inst_exp_width:0] in_str_reg[0:19];
reg [inst_sig_width+inst_exp_width:0] qt_weight_reg[0:15];
reg [inst_sig_width+inst_exp_width:0] kt_weight_reg[0:15];
reg [inst_sig_width+inst_exp_width:0] vt_weight_reg[0:15];
reg [inst_sig_width+inst_exp_width:0] outt_weight_reg[0:15];
//QK
reg [inst_sig_width+inst_exp_width:0] Q[0:19];
reg [inst_sig_width+inst_exp_width:0] K[0:19];
//SCORE 
reg [inst_sig_width+inst_exp_width:0] score_h1[0:24];
reg [inst_sig_width+inst_exp_width:0] score_h2[0:24];
//SCALE & V
reg [inst_sig_width+inst_exp_width:0] V[0:19];
reg [inst_sig_width+inst_exp_width:0] sum0[0:4];
reg [inst_sig_width+inst_exp_width:0] sum1[0:4];
//HEAD
reg [inst_sig_width+inst_exp_width:0] head_merge[0:19];
//LINEAR
reg [inst_sig_width+inst_exp_width:0] final_res[0:19];
//IP USAGE
reg [inst_sig_width+inst_exp_width:0] mac1_m0, mac1_m1, mac1_add, mac1_out;
reg [inst_sig_width+inst_exp_width:0] mac2_m0, mac2_m1, mac2_add, mac2_out;
reg [inst_sig_width+inst_exp_width:0] mac3_m0, mac3_m1, mac3_add, mac3_out;
reg [inst_sig_width+inst_exp_width:0] mac4_m0, mac4_m1, mac4_add, mac4_out;
reg [inst_sig_width+inst_exp_width:0] mac5_m0, mac5_m1, mac5_add, mac5_out;
reg [inst_sig_width+inst_exp_width:0] mac6_m0, mac6_m1, mac6_add, mac6_out;
reg [inst_sig_width+inst_exp_width:0] mac7_m0, mac7_m1, mac7_add, mac7_out;
reg [inst_sig_width+inst_exp_width:0] mac8_m0, mac8_m1, mac8_add, mac8_out;
reg [inst_sig_width+inst_exp_width:0] mac9_m0, mac9_m1, mac9_add, mac9_out;
reg [inst_sig_width+inst_exp_width:0] mac10_m0, mac10_m1, mac10_add, mac10_out;
reg [inst_sig_width+inst_exp_width:0] div1_n, div1_d, div1_out;
reg [inst_sig_width+inst_exp_width:0] div2_n, div2_d, div2_out;
reg [inst_sig_width+inst_exp_width:0] exp1_in, exp1_out, exp2_in, exp2_out;
reg [inst_sig_width+inst_exp_width:0] add1_a, add1_b, add1_out;
reg [inst_sig_width+inst_exp_width:0] add2_a, add2_b, add2_out;
reg [inst_sig_width+inst_exp_width:0] mac1_reg, mac2_reg, mac3_reg, mac4_reg, mac5_reg, mac6_reg, mac7_reg, mac8_reg, mac9_reg, mac10_reg;
reg [inst_sig_width+inst_exp_width:0] div1_reg, div2_reg, exp1_reg, exp2_reg, add1_reg, add2_reg;
//the other
reg [4:0] input_cnt, out_cnt;
reg [3:0] qk_cnt;
reg [5:0] cal_cnt;

//---------------------------------------------------------------------
// IPs
//---------------------------------------------------------------------
//synopsys translate_off
// `include "/usr/cad/synopsys/synthesis/cur/dw/sim_ver/DW_fp_mac.v"
// `include "/usr/cad/synopsys/synthesis/cur/dw/sim_ver/DW_fp_div.v"
// `include "/usr/cad/synopsys/synthesis/cur/dw/sim_ver/DW_fp_exp.v"
// `include "/usr/cad/synopsys/synthesis/cur/dw/sim_ver/DW_fp_add.v"
//synopsys translate_on

// ex.
// DW_fp_mult #(inst_sig_width, inst_exp_width, inst_ieee_compliance)
// MUL1 ( .a(mul1_a), .b(mul1_b), .rnd(3'b000), .z(mul1_res), .status(mul_status1));
DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC1 (.a(mac1_m0),.b(mac1_m1),.c(mac1_add),.rnd(3'b000),.z(mac1_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC2 (.a(mac2_m0),.b(mac2_m1),.c(mac2_add),.rnd(3'b000),.z(mac2_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC3 (.a(mac3_m0),.b(mac3_m1),.c(mac3_add),.rnd(3'b000),.z(mac3_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC4 (.a(mac4_m0),.b(mac4_m1),.c(mac4_add),.rnd(3'b000),.z(mac4_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC5 (.a(mac5_m0),.b(mac5_m1),.c(mac5_add),.rnd(3'b000),.z(mac5_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC6 (.a(mac6_m0),.b(mac6_m1),.c(mac6_add),.rnd(3'b000),.z(mac6_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC7 (.a(mac7_m0),.b(mac7_m1),.c(mac7_add),.rnd(3'b000),.z(mac7_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC8 (.a(mac8_m0),.b(mac8_m1),.c(mac8_add),.rnd(3'b000),.z(mac8_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC9 (.a(mac9_m0),.b(mac9_m1),.c(mac9_add),.rnd(3'b000),.z(mac9_out),.status() );

DW_fp_mac #(inst_sig_width, inst_exp_width, inst_ieee_compliance) 
MAC10 (.a(mac10_m0),.b(mac10_m1),.c(mac10_add),.rnd(3'b000),.z(mac10_out),.status() );

DW_fp_div #(inst_sig_width, inst_exp_width, inst_ieee_compliance, inst_faithful_round) 
DIV1 (.a(div1_n),.b(div1_d),.rnd(3'b000),.z(div1_out),.status() );//n for numerator ; d for denominator

DW_fp_div #(inst_sig_width, inst_exp_width, inst_ieee_compliance, inst_faithful_round) 
DIV2 (.a(div2_n),.b(div2_d),.rnd(3'b000),.z(div2_out),.status() );//n for numerator ; d for denominator

DW_fp_exp #(inst_sig_width, inst_exp_width, inst_ieee_compliance, inst_arch) 
EXP1 (.a(exp1_in),.z(exp1_out),.status() );

DW_fp_exp #(inst_sig_width, inst_exp_width, inst_ieee_compliance, inst_arch) 
EXP2 (.a(exp2_in),.z(exp2_out),.status() );

DW_fp_add #(inst_sig_width, inst_exp_width, inst_ieee_compliance)
ADD1 ( .a(add1_a), .b(add1_b), .rnd(3'b000), .z(add1_out), .status() );

DW_fp_add #(inst_sig_width, inst_exp_width, inst_ieee_compliance)
ADD2 ( .a(add2_a), .b(add2_b), .rnd(3'b000), .z(add2_out), .status() );
//---------------------------------------------------------------------
// Design
//---------------------------------------------------------------------
integer i;
//FSM
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) current_state <= IDLE;
    else current_state <= next_state;
end
always @(*) begin
    case (current_state)
        IDLE:begin
            if(in_valid) next_state = LOAD;
            else next_state = IDLE;
        end
        LOAD:begin
            if(!in_valid) next_state = QK;
            else next_state = LOAD;
        end
        QK:begin
            if(qk_cnt==15) next_state = CAL;
            else next_state = QK;
        end
        CAL:begin
            if(cal_cnt==62) next_state = OUT;
            else next_state = CAL;
        end
        OUT:begin
            if(out_cnt==19) next_state = IDLE;
            else next_state = OUT;
        end
        default: next_state = current_state;
    endcase
end
//LOAD
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        input_cnt <= 0;
    end
    else begin
        if (in_valid)input_cnt <= input_cnt + 1;
        else if(current_state==IDLE) input_cnt <= 0;
        else input_cnt <= input_cnt;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<20; i=i+1) begin
            in_str_reg[i] <= 0;
        end
    end
    else begin
        if(current_state==IDLE && !in_valid)begin
            for (i=0; i<20; i=i+1) begin
                in_str_reg[i] <= 0;
            end
        end
        else if (in_valid) begin
            in_str_reg[input_cnt] <= in_str;
        end
        else begin
            in_str_reg <= in_str_reg;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<16; i=i+1) begin
            kt_weight_reg[i] <= 0;
        end
    end
    else begin
        if(current_state==IDLE && !in_valid)begin
            for (i=0; i<16; i=i+1) begin
                kt_weight_reg[i] <= 0;
            end
        end
        else if (in_valid) begin
            kt_weight_reg[input_cnt] <= k_weight;
        end
        else begin
            kt_weight_reg <= kt_weight_reg;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<16; i=i+1) begin
            qt_weight_reg[i] <= 0;
        end
    end
    else begin
        if(current_state==IDLE && !in_valid)begin
            for (i=0; i<16; i=i+1) begin
                qt_weight_reg[i] <= 0;
            end
        end
        else if (in_valid) begin
            qt_weight_reg[input_cnt] <= q_weight;
        end
        else begin
            qt_weight_reg <= qt_weight_reg;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<16; i=i+1) begin
            vt_weight_reg[i] <= 0;
        end
    end
    else begin
        if(current_state==IDLE && !in_valid)begin
            for (i=0; i<16; i=i+1) begin
                vt_weight_reg[i] <= 0;
            end
        end
        else if (in_valid) begin
            vt_weight_reg[input_cnt] <= v_weight;
        end
        else begin
            vt_weight_reg <= vt_weight_reg;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<16; i=i+1) begin
            outt_weight_reg[i] <= 0;
        end
    end
    else begin
        if(current_state==IDLE && !in_valid)begin
            for (i=0; i<16; i=i+1) begin
                outt_weight_reg[i] <= 0;
            end
        end
        else if (in_valid) begin
            outt_weight_reg[input_cnt] <= out_weight;
        end
        else begin
            outt_weight_reg <= outt_weight_reg;
        end
    end
end
//compute QK
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        qk_cnt <= 0;
    end
    else begin
        if(current_state==IDLE) qk_cnt <= 0;
        else if (current_state==QK) qk_cnt <= qk_cnt + 1;
        else qk_cnt <= qk_cnt; 
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac1_reg <= 0;
    else mac1_reg <= mac1_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac1_m0 = in_str_reg[0];
                    mac1_m1 = kt_weight_reg[0];
                    mac1_add = 0;
                end
                4'd1: begin
                    mac1_m0 = in_str_reg[1];
                    mac1_m1 = kt_weight_reg[1];
                    mac1_add = mac1_reg;
                end
                4'd2: begin
                    mac1_m0 = in_str_reg[2];
                    mac1_m1 = kt_weight_reg[2];
                    mac1_add = mac1_reg;
                end
                4'd3: begin
                    mac1_m0 = in_str_reg[3];
                    mac1_m1 = kt_weight_reg[3];
                    mac1_add = mac1_reg;
                end
                4'd4: begin
                    mac1_m0 = in_str_reg[4];
                    mac1_m1 = kt_weight_reg[0];
                    mac1_add = 0;
                end
                4'd5: begin
                    mac1_m0 = in_str_reg[5];
                    mac1_m1 = kt_weight_reg[1];
                    mac1_add = mac1_reg;
                end
                4'd6: begin
                    mac1_m0 = in_str_reg[6];
                    mac1_m1 = kt_weight_reg[2];
                    mac1_add = mac1_reg;
                end
                4'd7: begin
                    mac1_m0 = in_str_reg[7];
                    mac1_m1 = kt_weight_reg[3];
                    mac1_add = mac1_reg;
                end
                4'd8: begin
                    mac1_m0 = in_str_reg[8];
                    mac1_m1 = kt_weight_reg[0];
                    mac1_add = 0;
                end
                4'd9: begin
                    mac1_m0 = in_str_reg[9];
                    mac1_m1 = kt_weight_reg[1];
                    mac1_add = mac1_reg;
                end
                4'd10: begin
                    mac1_m0 = in_str_reg[10];
                    mac1_m1 = kt_weight_reg[2];
                    mac1_add = mac1_reg;
                end
                4'd11: begin
                    mac1_m0 = in_str_reg[11];
                    mac1_m1 = kt_weight_reg[3];
                    mac1_add = mac1_reg;
                end
                4'd12: begin
                    mac1_m0 = in_str_reg[12];
                    mac1_m1 = kt_weight_reg[0];
                    mac1_add = 0;
                end
                4'd13: begin
                    mac1_m0 = in_str_reg[13];
                    mac1_m1 = kt_weight_reg[1];
                    mac1_add = mac1_reg;
                end
                4'd14: begin
                    mac1_m0 = in_str_reg[14];
                    mac1_m1 = kt_weight_reg[2];
                    mac1_add = mac1_reg;
                end
                4'd15: begin
                    mac1_m0 = in_str_reg[15];
                    mac1_m1 = kt_weight_reg[3];
                    mac1_add = mac1_reg;
                end
                default: begin
                    mac1_m0 = 0;
                    mac1_m1 = 0;
                    mac1_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac1_m0 = Q[0];
                    mac1_m1 = K[0];
                    mac1_add = 0;
                end
                6'd1:begin
                    mac1_m0 = Q[1];
                    mac1_m1 = K[1];
                    mac1_add = mac1_reg;
                end
                6'd2:begin
                    mac1_m0 = Q[4];
                    mac1_m1 = K[0];
                    mac1_add = 0;
                end
                6'd3:begin
                    mac1_m0 = Q[5];
                    mac1_m1 = K[1];
                    mac1_add = mac1_reg;
                end
                6'd4:begin
                    mac1_m0 = Q[8];
                    mac1_m1 = K[0];
                    mac1_add = 0;
                end
                6'd5:begin
                    mac1_m0 = Q[9];
                    mac1_m1 = K[1];
                    mac1_add = mac1_reg;
                end
                6'd6:begin
                    mac1_m0 = Q[12];
                    mac1_m1 = K[0];
                    mac1_add = 0;
                end
                6'd7:begin
                    mac1_m0 = Q[13];
                    mac1_m1 = K[1];
                    mac1_add = mac1_reg;
                end
                6'd8:begin
                    mac1_m0 = Q[16];
                    mac1_m1 = K[0];
                    mac1_add = 0;
                end
                6'd9:begin
                    mac1_m0 = Q[17];
                    mac1_m1 = K[1];
                    mac1_add = mac1_reg;
                end
                6'd10:begin
                    mac1_m0 = in_str_reg[0];
                    mac1_m1 = vt_weight_reg[0];
                    mac1_add = 0;
                end
                6'd11:begin
                    mac1_m0 = in_str_reg[1];
                    mac1_m1 = vt_weight_reg[1];
                    mac1_add = mac1_reg;
                end
                6'd12:begin
                    mac1_m0 = in_str_reg[2];
                    mac1_m1 = vt_weight_reg[2];
                    mac1_add = mac1_reg;
                end
                6'd13:begin
                    mac1_m0 = in_str_reg[3];
                    mac1_m1 = vt_weight_reg[3];
                    mac1_add = mac1_reg;
                end
                6'd14:begin
                    mac1_m0 = in_str_reg[0];
                    mac1_m1 = vt_weight_reg[8];
                    mac1_add = 0;
                end
                6'd15:begin
                    mac1_m0 = in_str_reg[1];
                    mac1_m1 = vt_weight_reg[9];
                    mac1_add = mac1_reg;
                end
                6'd16:begin
                    mac1_m0 = in_str_reg[2];
                    mac1_m1 = vt_weight_reg[10];
                    mac1_add = mac1_reg;
                end
                6'd17:begin
                    mac1_m0 = in_str_reg[3];
                    mac1_m1 = vt_weight_reg[11];
                    mac1_add = mac1_reg;
                end
                6'd43:begin
                    mac1_m0 = score_h1[0];
                    mac1_m1 = V[0];
                    mac1_add = 0;
                end
                6'd44:begin
                    mac1_m0 = score_h1[1];
                    mac1_m1 = V[4];
                    mac1_add = mac1_reg;
                end
                6'd45:begin
                    mac1_m0 = score_h1[2];
                    mac1_m1 = V[8];
                    mac1_add = mac1_reg;
                end
                6'd46:begin
                    mac1_m0 = score_h1[3];
                    mac1_m1 = V[12];
                    mac1_add = mac1_reg;
                end
                6'd47:begin
                    mac1_m0 = score_h1[4];
                    mac1_m1 = V[16];
                    mac1_add = mac1_reg;
                end
                6'd48:begin
                    mac1_m0 = score_h1[10];
                    mac1_m1 = V[1];
                    mac1_add = 0;
                end
                6'd49:begin
                    mac1_m0 = score_h1[11];
                    mac1_m1 = V[5];
                    mac1_add = mac1_reg;
                end
                6'd50:begin
                    mac1_m0 = score_h1[12];
                    mac1_m1 = V[9];
                    mac1_add = mac1_reg;
                end
                6'd51:begin
                    mac1_m0 = score_h1[13];
                    mac1_m1 = V[13];
                    mac1_add = mac1_reg;
                end
                6'd52:begin
                    mac1_m0 = score_h1[14];
                    mac1_m1 = V[17];
                    mac1_add = mac1_reg;
                end
                6'd53:begin
                    mac1_m0 = head_merge[0];
                    mac1_m1 = outt_weight_reg[0];
                    mac1_add = 0;
                end
                6'd54:begin
                    mac1_m0 = head_merge[1];
                    mac1_m1 = outt_weight_reg[1];
                    mac1_add = mac1_reg;
                end
                6'd55:begin
                    mac1_m0 = head_merge[2];
                    mac1_m1 = outt_weight_reg[2];
                    mac1_add = mac1_reg;
                end
                6'd56:begin
                    mac1_m0 = head_merge[3];
                    mac1_m1 = outt_weight_reg[3];
                    mac1_add = mac1_reg;
                end
                6'd57:begin
                    mac1_m0 = head_merge[0];
                    mac1_m1 = outt_weight_reg[8];
                    mac1_add = 0;
                end
                6'd58:begin
                    mac1_m0 = head_merge[1];
                    mac1_m1 = outt_weight_reg[9];
                    mac1_add = mac1_reg;
                end
                6'd59:begin
                    mac1_m0 = head_merge[2];
                    mac1_m1 = outt_weight_reg[10];
                    mac1_add = mac1_reg;
                end
                6'd60:begin
                    mac1_m0 = head_merge[3];
                    mac1_m1 = outt_weight_reg[11];
                    mac1_add = mac1_reg;
                end
                default: begin
                    mac1_m0 = 0;
                    mac1_m1 = 0;
                    mac1_add = 0;
                end
            endcase
        end
        default: begin
                    mac1_m0 = 0;
                    mac1_m1 = 0;
                    mac1_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac2_reg <= 0;
    else mac2_reg <= mac2_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac2_m0 = in_str_reg[0];
                    mac2_m1 = kt_weight_reg[4];
                    mac2_add = 0;
                end
                4'd1: begin
                    mac2_m0 = in_str_reg[1];
                    mac2_m1 = kt_weight_reg[5];
                    mac2_add = mac2_reg;
                end
                4'd2: begin
                    mac2_m0 = in_str_reg[2];
                    mac2_m1 = kt_weight_reg[6];
                    mac2_add = mac2_reg;
                end
                4'd3: begin
                    mac2_m0 = in_str_reg[3];
                    mac2_m1 = kt_weight_reg[7];
                    mac2_add = mac2_reg;
                end
                4'd4: begin
                    mac2_m0 = in_str_reg[4];
                    mac2_m1 = kt_weight_reg[4];
                    mac2_add = 0;
                end
                4'd5: begin
                    mac2_m0 = in_str_reg[5];
                    mac2_m1 = kt_weight_reg[5];
                    mac2_add = mac2_reg;
                end
                4'd6: begin
                    mac2_m0 = in_str_reg[6];
                    mac2_m1 = kt_weight_reg[6];
                    mac2_add = mac2_reg;
                end
                4'd7: begin
                    mac2_m0 = in_str_reg[7];
                    mac2_m1 = kt_weight_reg[7];
                    mac2_add = mac2_reg;
                end
                4'd8: begin
                    mac2_m0 = in_str_reg[8];
                    mac2_m1 = kt_weight_reg[4];
                    mac2_add = 0;
                end
                4'd9: begin
                    mac2_m0 = in_str_reg[9];
                    mac2_m1 = kt_weight_reg[5];
                    mac2_add = mac2_reg;
                end
                4'd10: begin
                    mac2_m0 = in_str_reg[10];
                    mac2_m1 = kt_weight_reg[6];
                    mac2_add = mac2_reg;
                end
                4'd11: begin
                    mac2_m0 = in_str_reg[11];
                    mac2_m1 = kt_weight_reg[7];
                    mac2_add = mac2_reg;
                end
                4'd12: begin
                    mac2_m0 = in_str_reg[12];
                    mac2_m1 = kt_weight_reg[4];
                    mac2_add = 0;
                end
                4'd13: begin
                    mac2_m0 = in_str_reg[13];
                    mac2_m1 = kt_weight_reg[5];
                    mac2_add = mac2_reg;
                end
                4'd14: begin
                    mac2_m0 = in_str_reg[14];
                    mac2_m1 = kt_weight_reg[6];
                    mac2_add = mac2_reg;
                end
                4'd15: begin
                    mac2_m0 = in_str_reg[15];
                    mac2_m1 = kt_weight_reg[7];
                    mac2_add = mac2_reg;
                end
                default: begin
                    mac2_m0 = 0;
                    mac2_m1 = 0;
                    mac2_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac2_m0 = Q[0];
                    mac2_m1 = K[4];
                    mac2_add = 0;
                end
                6'd1:begin
                    mac2_m0 = Q[1];
                    mac2_m1 = K[5];
                    mac2_add = mac2_reg;
                end
                6'd2:begin
                    mac2_m0 = Q[4];
                    mac2_m1 = K[4];
                    mac2_add = 0;
                end
                6'd3:begin
                    mac2_m0 = Q[5];
                    mac2_m1 = K[5];
                    mac2_add = mac2_reg;
                end
                6'd4:begin
                    mac2_m0 = Q[8];
                    mac2_m1 = K[4];
                    mac2_add = 0;
                end
                6'd5:begin
                    mac2_m0 = Q[9];
                    mac2_m1 = K[5];
                    mac2_add = mac2_reg;
                end
                6'd6:begin
                    mac2_m0 = Q[12];
                    mac2_m1 = K[4];
                    mac2_add = 0;
                end
                6'd7:begin
                    mac2_m0 = Q[13];
                    mac2_m1 = K[5];
                    mac2_add = mac2_reg;
                end
                6'd8:begin
                    mac2_m0 = Q[16];
                    mac2_m1 = K[4];
                    mac2_add = 0;
                end
                6'd9:begin
                    mac2_m0 = Q[17];
                    mac2_m1 = K[5];
                    mac2_add = mac2_reg;
                end
                6'd10:begin
                    mac2_m0 = in_str_reg[4];
                    mac2_m1 = vt_weight_reg[0];
                    mac2_add = 0;
                end
                6'd11:begin
                    mac2_m0 = in_str_reg[5];
                    mac2_m1 = vt_weight_reg[1];
                    mac2_add = mac2_reg;
                end
                6'd12:begin
                    mac2_m0 = in_str_reg[6];
                    mac2_m1 = vt_weight_reg[2];
                    mac2_add = mac2_reg;
                end
                6'd13:begin
                    mac2_m0 = in_str_reg[7];
                    mac2_m1 = vt_weight_reg[3];
                    mac2_add = mac2_reg;
                end
                6'd14:begin
                    mac2_m0 = in_str_reg[4];
                    mac2_m1 = vt_weight_reg[8];
                    mac2_add = 0;
                end
                6'd15:begin
                    mac2_m0 = in_str_reg[5];
                    mac2_m1 = vt_weight_reg[9];
                    mac2_add = mac2_reg;
                end
                6'd16:begin
                    mac2_m0 = in_str_reg[6];
                    mac2_m1 = vt_weight_reg[10];
                    mac2_add = mac2_reg;
                end
                6'd17:begin
                    mac2_m0 = in_str_reg[7];
                    mac2_m1 = vt_weight_reg[11];
                    mac2_add = mac2_reg;
                end
                6'd43:begin
                    mac2_m0 = score_h1[0];
                    mac2_m1 = V[1];
                    mac2_add = 0;
                end
                6'd44:begin
                    mac2_m0 = score_h1[1];
                    mac2_m1 = V[5];
                    mac2_add = mac2_reg;
                end
                6'd45:begin
                    mac2_m0 = score_h1[2];
                    mac2_m1 = V[9];
                    mac2_add = mac2_reg;
                end
                6'd46:begin
                    mac2_m0 = score_h1[3];
                    mac2_m1 = V[13];
                    mac2_add = mac2_reg;
                end
                6'd47:begin
                    mac2_m0 = score_h1[4];
                    mac2_m1 = V[17];
                    mac2_add = mac2_reg;
                end
                6'd48:begin
                    mac2_m0 = score_h1[15];
                    mac2_m1 = V[0];
                    mac2_add = 0;
                end
                6'd49:begin
                    mac2_m0 = score_h1[16];
                    mac2_m1 = V[4];
                    mac2_add = mac2_reg;
                end
                6'd50:begin
                    mac2_m0 = score_h1[17];
                    mac2_m1 = V[8];
                    mac2_add = mac2_reg;
                end
                6'd51:begin
                    mac2_m0 = score_h1[18];
                    mac2_m1 = V[12];
                    mac2_add = mac2_reg;
                end
                6'd52:begin
                    mac2_m0 = score_h1[19];
                    mac2_m1 = V[16];
                    mac2_add = mac2_reg;
                end
                6'd53:begin
                    mac2_m0 = head_merge[4];
                    mac2_m1 = outt_weight_reg[0];
                    mac2_add = 0;
                end
                6'd54:begin
                    mac2_m0 = head_merge[5];
                    mac2_m1 = outt_weight_reg[1];
                    mac2_add = mac2_reg;
                end
                6'd55:begin
                    mac2_m0 = head_merge[6];
                    mac2_m1 = outt_weight_reg[2];
                    mac2_add = mac2_reg;
                end
                6'd56:begin
                    mac2_m0 = head_merge[7];
                    mac2_m1 = outt_weight_reg[3];
                    mac2_add = mac2_reg;
                end
                6'd57:begin
                    mac2_m0 = head_merge[4];
                    mac2_m1 = outt_weight_reg[8];
                    mac2_add = 0;
                end
                6'd58:begin
                    mac2_m0 = head_merge[5];
                    mac2_m1 = outt_weight_reg[9];
                    mac2_add = mac2_reg;
                end
                6'd59:begin
                    mac2_m0 = head_merge[6];
                    mac2_m1 = outt_weight_reg[10];
                    mac2_add = mac2_reg;
                end
                6'd60:begin
                    mac2_m0 = head_merge[7];
                    mac2_m1 = outt_weight_reg[11];
                    mac2_add = mac2_reg;
                end
                default: begin
                    mac2_m0 = 0;
                    mac2_m1 = 0;
                    mac2_add = 0;
                end
            endcase
        end
        default: begin
                    mac2_m0 = 0;
                    mac2_m1 = 0;
                    mac2_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac3_reg <= 0;
    else mac3_reg <= mac3_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac3_m0 = in_str_reg[0];
                    mac3_m1 = kt_weight_reg[8];
                    mac3_add = 0;
                end
                4'd1: begin
                    mac3_m0 = in_str_reg[1];
                    mac3_m1 = kt_weight_reg[9];
                    mac3_add = mac3_reg;
                end
                4'd2: begin
                    mac3_m0 = in_str_reg[2];
                    mac3_m1 = kt_weight_reg[10];
                    mac3_add = mac3_reg;
                end
                4'd3: begin
                    mac3_m0 = in_str_reg[3];
                    mac3_m1 = kt_weight_reg[11];
                    mac3_add = mac3_reg;
                end
                4'd4: begin
                    mac3_m0 = in_str_reg[4];
                    mac3_m1 = kt_weight_reg[8];
                    mac3_add = 0;
                end
                4'd5: begin
                    mac3_m0 = in_str_reg[5];
                    mac3_m1 = kt_weight_reg[9];
                    mac3_add = mac3_reg;
                end
                4'd6: begin
                    mac3_m0 = in_str_reg[6];
                    mac3_m1 = kt_weight_reg[10];
                    mac3_add = mac3_reg;
                end
                4'd7: begin
                    mac3_m0 = in_str_reg[7];
                    mac3_m1 = kt_weight_reg[11];
                    mac3_add = mac3_reg;
                end
                4'd8: begin
                    mac3_m0 = in_str_reg[8];
                    mac3_m1 = kt_weight_reg[8];
                    mac3_add = 0;
                end
                4'd9: begin
                    mac3_m0 = in_str_reg[9];
                    mac3_m1 = kt_weight_reg[9];
                    mac3_add = mac3_reg;
                end
                4'd10: begin
                    mac3_m0 = in_str_reg[10];
                    mac3_m1 = kt_weight_reg[10];
                    mac3_add = mac3_reg;
                end
                4'd11: begin
                    mac3_m0 = in_str_reg[11];
                    mac3_m1 = kt_weight_reg[11];
                    mac3_add = mac3_reg;
                end
                4'd12: begin
                    mac3_m0 = in_str_reg[12];
                    mac3_m1 = kt_weight_reg[8];
                    mac3_add = 0;
                end
                4'd13: begin
                    mac3_m0 = in_str_reg[13];
                    mac3_m1 = kt_weight_reg[9];
                    mac3_add = mac3_reg;
                end
                4'd14: begin
                    mac3_m0 = in_str_reg[14];
                    mac3_m1 = kt_weight_reg[10];
                    mac3_add = mac3_reg;
                end
                4'd15: begin
                    mac3_m0 = in_str_reg[15];
                    mac3_m1 = kt_weight_reg[11];
                    mac3_add = mac3_reg;
                end
                default: begin
                    mac3_m0 = 0;
                    mac3_m1 = 0;
                    mac3_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac3_m0 = Q[0];
                    mac3_m1 = K[8];
                    mac3_add = 0;
                end
                6'd1:begin
                    mac3_m0 = Q[1];
                    mac3_m1 = K[9];
                    mac3_add = mac3_reg;
                end
                6'd2:begin
                    mac3_m0 = Q[4];
                    mac3_m1 = K[8];
                    mac3_add = 0;
                end
                6'd3:begin
                    mac3_m0 = Q[5];
                    mac3_m1 = K[9];
                    mac3_add = mac3_reg;
                end
                6'd4:begin
                    mac3_m0 = Q[8];
                    mac3_m1 = K[8];
                    mac3_add = 0;
                end
                6'd5:begin
                    mac3_m0 = Q[9];
                    mac3_m1 = K[9];
                    mac3_add = mac3_reg;
                end
                6'd6:begin
                    mac3_m0 = Q[12];
                    mac3_m1 = K[8];
                    mac3_add = 0;
                end
                6'd7:begin
                    mac3_m0 = Q[13];
                    mac3_m1 = K[9];
                    mac3_add = mac3_reg;
                end
                6'd8:begin
                    mac3_m0 = Q[16];
                    mac3_m1 = K[8];
                    mac3_add = 0;
                end
                6'd9:begin
                    mac3_m0 = Q[17];
                    mac3_m1 = K[9];
                    mac3_add = mac3_reg;
                end
                6'd10:begin
                    mac3_m0 = in_str_reg[8];
                    mac3_m1 = vt_weight_reg[0];
                    mac3_add = 0;
                end
                6'd11:begin
                    mac3_m0 = in_str_reg[9];
                    mac3_m1 = vt_weight_reg[1];
                    mac3_add = mac3_reg;
                end
                6'd12:begin
                    mac3_m0 = in_str_reg[10];
                    mac3_m1 = vt_weight_reg[2];
                    mac3_add = mac3_reg;
                end
                6'd13:begin
                    mac3_m0 = in_str_reg[11];
                    mac3_m1 = vt_weight_reg[3];
                    mac3_add = mac3_reg;
                end
                6'd14:begin
                    mac3_m0 = in_str_reg[8];
                    mac3_m1 = vt_weight_reg[8];
                    mac3_add = 0;
                end
                6'd15:begin
                    mac3_m0 = in_str_reg[9];
                    mac3_m1 = vt_weight_reg[9];
                    mac3_add = mac3_reg;
                end
                6'd16:begin
                    mac3_m0 = in_str_reg[10];
                    mac3_m1 = vt_weight_reg[10];
                    mac3_add = mac3_reg;
                end
                6'd17:begin
                    mac3_m0 = in_str_reg[11];
                    mac3_m1 = vt_weight_reg[11];
                    mac3_add = mac3_reg;
                end
                6'd43:begin
                    mac3_m0 = score_h1[5];
                    mac3_m1 = V[0];
                    mac3_add = 0;
                end
                6'd44:begin
                    mac3_m0 = score_h1[6];
                    mac3_m1 = V[4];
                    mac3_add = mac3_reg;
                end
                6'd45:begin
                    mac3_m0 = score_h1[7];
                    mac3_m1 = V[8];
                    mac3_add = mac3_reg;
                end
                6'd46:begin
                    mac3_m0 = score_h1[8];
                    mac3_m1 = V[12];
                    mac3_add = mac3_reg;
                end
                6'd47:begin
                    mac3_m0 = score_h1[9];
                    mac3_m1 = V[16];
                    mac3_add = mac3_reg;
                end
                6'd48:begin
                    mac3_m0 = score_h1[15];
                    mac3_m1 = V[1];
                    mac3_add = 0;
                end
                6'd49:begin
                    mac3_m0 = score_h1[16];
                    mac3_m1 = V[5];
                    mac3_add = mac3_reg;
                end
                6'd50:begin
                    mac3_m0 = score_h1[17];
                    mac3_m1 = V[9];
                    mac3_add = mac3_reg;
                end
                6'd51:begin
                    mac3_m0 = score_h1[18];
                    mac3_m1 = V[13];
                    mac3_add = mac3_reg;
                end
                6'd52:begin
                    mac3_m0 = score_h1[19];
                    mac3_m1 = V[17];
                    mac3_add = mac3_reg;
                end
                6'd53:begin
                    mac3_m0 = head_merge[8];
                    mac3_m1 = outt_weight_reg[0];
                    mac3_add = 0;
                end
                6'd54:begin
                    mac3_m0 = head_merge[9];
                    mac3_m1 = outt_weight_reg[1];
                    mac3_add = mac3_reg;
                end
                6'd55:begin
                    mac3_m0 = head_merge[10];
                    mac3_m1 = outt_weight_reg[2];
                    mac3_add = mac3_reg;
                end
                6'd56:begin
                    mac3_m0 = head_merge[11];
                    mac3_m1 = outt_weight_reg[3];
                    mac3_add = mac3_reg;
                end
                6'd57:begin
                    mac3_m0 = head_merge[8];
                    mac3_m1 = outt_weight_reg[8];
                    mac3_add = 0;
                end
                6'd58:begin
                    mac3_m0 = head_merge[9];
                    mac3_m1 = outt_weight_reg[9];
                    mac3_add = mac3_reg;
                end
                6'd59:begin
                    mac3_m0 = head_merge[10];
                    mac3_m1 = outt_weight_reg[10];
                    mac3_add = mac3_reg;
                end
                6'd60:begin
                    mac3_m0 = head_merge[11];
                    mac3_m1 = outt_weight_reg[11];
                    mac3_add = mac3_reg;
                end
                default: begin
                    mac3_m0 = 0;
                    mac3_m1 = 0;
                    mac3_add = 0;
                end
            endcase
        end
        default: begin
                    mac3_m0 = 0;
                    mac3_m1 = 0;
                    mac3_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac4_reg <= 0;
    else mac4_reg <= mac4_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac4_m0 = in_str_reg[0];
                    mac4_m1 = kt_weight_reg[12];
                    mac4_add = 0;
                end
                4'd1: begin
                    mac4_m0 = in_str_reg[1];
                    mac4_m1 = kt_weight_reg[13];
                    mac4_add = mac4_reg;
                end
                4'd2: begin
                    mac4_m0 = in_str_reg[2];
                    mac4_m1 = kt_weight_reg[14];
                    mac4_add = mac4_reg;
                end
                4'd3: begin
                    mac4_m0 = in_str_reg[3];
                    mac4_m1 = kt_weight_reg[15];
                    mac4_add = mac4_reg;
                end
                4'd4: begin
                    mac4_m0 = in_str_reg[4];
                    mac4_m1 = kt_weight_reg[12];
                    mac4_add = 0;
                end
                4'd5: begin
                    mac4_m0 = in_str_reg[5];
                    mac4_m1 = kt_weight_reg[13];
                    mac4_add = mac4_reg;
                end
                4'd6: begin
                    mac4_m0 = in_str_reg[6];
                    mac4_m1 = kt_weight_reg[14];
                    mac4_add = mac4_reg;
                end
                4'd7: begin
                    mac4_m0 = in_str_reg[7];
                    mac4_m1 = kt_weight_reg[15];
                    mac4_add = mac4_reg;
                end
                4'd8: begin
                    mac4_m0 = in_str_reg[8];
                    mac4_m1 = kt_weight_reg[12];
                    mac4_add = 0;
                end
                4'd9: begin
                    mac4_m0 = in_str_reg[9];
                    mac4_m1 = kt_weight_reg[13];
                    mac4_add = mac4_reg;
                end
                4'd10: begin
                    mac4_m0 = in_str_reg[10];
                    mac4_m1 = kt_weight_reg[14];
                    mac4_add = mac4_reg;
                end
                4'd11: begin
                    mac4_m0 = in_str_reg[11];
                    mac4_m1 = kt_weight_reg[15];
                    mac4_add = mac4_reg;
                end
                4'd12: begin
                    mac4_m0 = in_str_reg[12];
                    mac4_m1 = kt_weight_reg[12];
                    mac4_add = 0;
                end
                4'd13: begin
                    mac4_m0 = in_str_reg[13];
                    mac4_m1 = kt_weight_reg[13];
                    mac4_add = mac4_reg;
                end
                4'd14: begin
                    mac4_m0 = in_str_reg[14];
                    mac4_m1 = kt_weight_reg[14];
                    mac4_add = mac4_reg;
                end
                4'd15: begin
                    mac4_m0 = in_str_reg[15];
                    mac4_m1 = kt_weight_reg[15];
                    mac4_add = mac4_reg;
                end
                default: begin
                    mac4_m0 = 0;
                    mac4_m1 = 0;
                    mac4_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac4_m0 = Q[0];
                    mac4_m1 = K[12];
                    mac4_add = 0;
                end
                6'd1:begin
                    mac4_m0 = Q[1];
                    mac4_m1 = K[13];
                    mac4_add = mac4_reg;
                end
                6'd2:begin
                    mac4_m0 = Q[4];
                    mac4_m1 = K[12];
                    mac4_add = 0;
                end
                6'd3:begin
                    mac4_m0 = Q[5];
                    mac4_m1 = K[13];
                    mac4_add = mac4_reg;
                end
                6'd4:begin
                    mac4_m0 = Q[8];
                    mac4_m1 = K[12];
                    mac4_add = 0;
                end
                6'd5:begin
                    mac4_m0 = Q[9];
                    mac4_m1 = K[13];
                    mac4_add = mac4_reg;
                end
                6'd6:begin
                    mac4_m0 = Q[12];
                    mac4_m1 = K[12];
                    mac4_add = 0;
                end
                6'd7:begin
                    mac4_m0 = Q[13];
                    mac4_m1 = K[13];
                    mac4_add = mac4_reg;
                end
                6'd8:begin
                    mac4_m0 = Q[16];
                    mac4_m1 = K[12];
                    mac4_add = 0;
                end
                6'd9:begin
                    mac4_m0 = Q[17];
                    mac4_m1 = K[13];
                    mac4_add = mac4_reg;
                end
                6'd10:begin
                    mac4_m0 = in_str_reg[12];
                    mac4_m1 = vt_weight_reg[0];
                    mac4_add = 0;
                end
                6'd11:begin
                    mac4_m0 = in_str_reg[13];
                    mac4_m1 = vt_weight_reg[1];
                    mac4_add = mac4_reg;
                end
                6'd12:begin
                    mac4_m0 = in_str_reg[14];
                    mac4_m1 = vt_weight_reg[2];
                    mac4_add = mac4_reg;
                end
                6'd13:begin
                    mac4_m0 = in_str_reg[15];
                    mac4_m1 = vt_weight_reg[3];
                    mac4_add = mac4_reg;
                end
                6'd14:begin
                    mac4_m0 = in_str_reg[12];
                    mac4_m1 = vt_weight_reg[8];
                    mac4_add = 0;
                end
                6'd15:begin
                    mac4_m0 = in_str_reg[13];
                    mac4_m1 = vt_weight_reg[9];
                    mac4_add = mac4_reg;
                end
                6'd16:begin
                    mac4_m0 = in_str_reg[14];
                    mac4_m1 = vt_weight_reg[10];
                    mac4_add = mac4_reg;
                end
                6'd17:begin
                    mac4_m0 = in_str_reg[15];
                    mac4_m1 = vt_weight_reg[11];
                    mac4_add = mac4_reg;
                end
                6'd43:begin
                    mac4_m0 = score_h1[5];
                    mac4_m1 = V[1];
                    mac4_add = 0;
                end
                6'd44:begin
                    mac4_m0 = score_h1[6];
                    mac4_m1 = V[5];
                    mac4_add = mac4_reg;
                end
                6'd45:begin
                    mac4_m0 = score_h1[7];
                    mac4_m1 = V[9];
                    mac4_add = mac4_reg;
                end
                6'd46:begin
                    mac4_m0 = score_h1[8];
                    mac4_m1 = V[13];
                    mac4_add = mac4_reg;
                end
                6'd47:begin
                    mac4_m0 = score_h1[9];
                    mac4_m1 = V[17];
                    mac4_add = mac4_reg;
                end
                6'd49:begin
                    mac4_m0 = div1_reg;
                    mac4_m1 = V[0];
                    mac4_add = 0;
                end
                6'd50:begin
                    mac4_m0 = div1_reg;
                    mac4_m1 = V[4];
                    mac4_add = mac4_reg;
                end
                6'd51:begin
                    mac4_m0 = div1_reg;
                    mac4_m1 = V[8];
                    mac4_add = mac4_reg;
                end
                6'd52:begin
                    mac4_m0 = div1_reg;
                    mac4_m1 = V[12];
                    mac4_add = mac4_reg;
                end
                6'd53:begin
                    mac4_m0 = div1_reg;
                    mac4_m1 = V[16];
                    mac4_add = mac4_reg;
                end
                6'd54:begin
                    mac4_m0 = head_merge[12];
                    mac4_m1 = outt_weight_reg[0];
                    mac4_add = 0;
                end
                6'd55:begin
                    mac4_m0 = head_merge[13];
                    mac4_m1 = outt_weight_reg[1];
                    mac4_add = mac4_reg;
                end
                6'd56:begin
                    mac4_m0 = head_merge[14];
                    mac4_m1 = outt_weight_reg[2];
                    mac4_add = mac4_reg;
                end
                6'd57:begin
                    mac4_m0 = head_merge[15];
                    mac4_m1 = outt_weight_reg[3];
                    mac4_add = mac4_reg;
                end
                6'd58:begin
                    mac4_m0 = head_merge[12];
                    mac4_m1 = outt_weight_reg[8];
                    mac4_add = 0;
                end
                6'd59:begin
                    mac4_m0 = head_merge[13];
                    mac4_m1 = outt_weight_reg[9];
                    mac4_add = mac4_reg;
                end
                6'd60:begin
                    mac4_m0 = head_merge[14];
                    mac4_m1 = outt_weight_reg[10];
                    mac4_add = mac4_reg;
                end
                6'd61:begin
                    mac4_m0 = head_merge[15];
                    mac4_m1 = outt_weight_reg[11];
                    mac4_add = mac4_reg;
                end
                default: begin
                    mac4_m0 = 0;
                    mac4_m1 = 0;
                    mac4_add = 0;
                end
            endcase
        end
        default: begin
                    mac4_m0 = 0;
                    mac4_m1 = 0;
                    mac4_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac5_reg <= 0;
    else mac5_reg <= mac5_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac5_m0 = in_str_reg[16];
                    mac5_m1 = kt_weight_reg[0];
                    mac5_add = 0;
                end
                4'd1: begin
                    mac5_m0 = in_str_reg[17];
                    mac5_m1 = kt_weight_reg[1];
                    mac5_add = mac5_reg;
                end
                4'd2: begin
                    mac5_m0 = in_str_reg[18];
                    mac5_m1 = kt_weight_reg[2];
                    mac5_add = mac5_reg;
                end
                4'd3: begin
                    mac5_m0 = in_str_reg[19];
                    mac5_m1 = kt_weight_reg[3];
                    mac5_add = mac5_reg;
                end
                4'd4: begin
                    mac5_m0 = in_str_reg[16];
                    mac5_m1 = kt_weight_reg[4];
                    mac5_add = 0;
                end
                4'd5: begin
                    mac5_m0 = in_str_reg[17];
                    mac5_m1 = kt_weight_reg[5];
                    mac5_add = mac5_reg;
                end
                4'd6: begin
                    mac5_m0 = in_str_reg[18];
                    mac5_m1 = kt_weight_reg[6];
                    mac5_add = mac5_reg;
                end
                4'd7: begin
                    mac5_m0 = in_str_reg[19];
                    mac5_m1 = kt_weight_reg[7];
                    mac5_add = mac5_reg;
                end
                4'd8: begin
                    mac5_m0 = in_str_reg[16];
                    mac5_m1 = kt_weight_reg[8];
                    mac5_add = 0;
                end
                4'd9: begin
                    mac5_m0 = in_str_reg[17];
                    mac5_m1 = kt_weight_reg[9];
                    mac5_add = mac5_reg;
                end
                4'd10: begin
                    mac5_m0 = in_str_reg[18];
                    mac5_m1 = kt_weight_reg[10];
                    mac5_add = mac5_reg;
                end
                4'd11: begin
                    mac5_m0 = in_str_reg[19];
                    mac5_m1 = kt_weight_reg[11];
                    mac5_add = mac5_reg;
                end
                4'd12: begin
                    mac5_m0 = in_str_reg[16];
                    mac5_m1 = kt_weight_reg[12];
                    mac5_add = 0;
                end
                4'd13: begin
                    mac5_m0 = in_str_reg[17];
                    mac5_m1 = kt_weight_reg[13];
                    mac5_add = mac5_reg;
                end
                4'd14: begin
                    mac5_m0 = in_str_reg[18];
                    mac5_m1 = kt_weight_reg[14];
                    mac5_add = mac5_reg;
                end
                4'd15: begin
                    mac5_m0 = in_str_reg[19];
                    mac5_m1 = kt_weight_reg[15];
                    mac5_add = mac5_reg;
                end
                default: begin
                    mac5_m0 = 0;
                    mac5_m1 = 0;
                    mac5_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac5_m0 = Q[0];
                    mac5_m1 = K[16];
                    mac5_add = 0;
                end
                6'd1:begin
                    mac5_m0 = Q[1];
                    mac5_m1 = K[17];
                    mac5_add = mac5_reg;
                end
                6'd2:begin
                    mac5_m0 = Q[4];
                    mac5_m1 = K[16];
                    mac5_add = 0;
                end
                6'd3:begin
                    mac5_m0 = Q[5];
                    mac5_m1 = K[17];
                    mac5_add = mac5_reg;
                end
                6'd4:begin
                    mac5_m0 = Q[8];
                    mac5_m1 = K[16];
                    mac5_add = 0;
                end
                6'd5:begin
                    mac5_m0 = Q[9];
                    mac5_m1 = K[17];
                    mac5_add = mac5_reg;
                end
                6'd6:begin
                    mac5_m0 = Q[12];
                    mac5_m1 = K[16];
                    mac5_add = 0;
                end
                6'd7:begin
                    mac5_m0 = Q[13];
                    mac5_m1 = K[17];
                    mac5_add = mac5_reg;
                end
                6'd8:begin
                    mac5_m0 = Q[16];
                    mac5_m1 = K[16];
                    mac5_add = 0;
                end
                6'd9:begin
                    mac5_m0 = Q[17];
                    mac5_m1 = K[17];
                    mac5_add = mac5_reg;
                end
                6'd10:begin
                    mac5_m0 = in_str_reg[16];
                    mac5_m1 = vt_weight_reg[0];
                    mac5_add = 0;
                end
                6'd11:begin
                    mac5_m0 = in_str_reg[17];
                    mac5_m1 = vt_weight_reg[1];
                    mac5_add = mac5_reg;
                end
                6'd12:begin
                    mac5_m0 = in_str_reg[18];
                    mac5_m1 = vt_weight_reg[2];
                    mac5_add = mac5_reg;
                end
                6'd13:begin
                    mac5_m0 = in_str_reg[19];
                    mac5_m1 = vt_weight_reg[3];
                    mac5_add = mac5_reg;
                end
                6'd14:begin
                    mac5_m0 = in_str_reg[16];
                    mac5_m1 = vt_weight_reg[8];
                    mac5_add = 0;
                end
                6'd15:begin
                    mac5_m0 = in_str_reg[17];
                    mac5_m1 = vt_weight_reg[9];
                    mac5_add = mac5_reg;
                end
                6'd16:begin
                    mac5_m0 = in_str_reg[18];
                    mac5_m1 = vt_weight_reg[10];
                    mac5_add = mac5_reg;
                end
                6'd17:begin
                    mac5_m0 = in_str_reg[19];
                    mac5_m1 = vt_weight_reg[11];
                    mac5_add = mac5_reg;
                end
                6'd43:begin
                    mac5_m0 = score_h1[10];
                    mac5_m1 = V[0];
                    mac5_add = 0;
                end
                6'd44:begin
                    mac5_m0 = score_h1[11];
                    mac5_m1 = V[4];
                    mac5_add = mac5_reg;
                end
                6'd45:begin
                    mac5_m0 = score_h1[12];
                    mac5_m1 = V[8];
                    mac5_add = mac5_reg;
                end
                6'd46:begin
                    mac5_m0 = score_h1[13];
                    mac5_m1 = V[12];
                    mac5_add = mac5_reg;
                end
                6'd47:begin
                    mac5_m0 = score_h1[14];
                    mac5_m1 = V[16];
                    mac5_add = mac5_reg;
                end
                6'd49:begin
                    mac5_m0 = div1_reg;
                    mac5_m1 = V[1];
                    mac5_add = 0;
                end
                6'd50:begin
                    mac5_m0 = div1_reg;
                    mac5_m1 = V[5];
                    mac5_add = mac5_reg;
                end
                6'd51:begin
                    mac5_m0 = div1_reg;
                    mac5_m1 = V[9];
                    mac5_add = mac5_reg;
                end
                6'd52:begin
                    mac5_m0 = div1_reg;
                    mac5_m1 = V[13];
                    mac5_add = mac5_reg;
                end
                6'd53:begin
                    mac5_m0 = div1_reg;
                    mac5_m1 = V[17];
                    mac5_add = mac5_reg;
                end
                6'd54:begin
                    mac5_m0 = mac4_reg;
                    mac5_m1 = outt_weight_reg[0];
                    mac5_add = 0;
                end
                6'd55:begin
                    mac5_m0 = head_merge[17];
                    mac5_m1 = outt_weight_reg[1];
                    mac5_add = mac5_reg;
                end
                6'd56:begin
                    mac5_m0 = head_merge[18];
                    mac5_m1 = outt_weight_reg[2];
                    mac5_add = mac5_reg;
                end
                6'd57:begin
                    mac5_m0 = head_merge[19];
                    mac5_m1 = outt_weight_reg[3];
                    mac5_add = mac5_reg;
                end
                6'd58:begin
                    mac5_m0 = head_merge[16];
                    mac5_m1 = outt_weight_reg[8];
                    mac5_add = 0;
                end
                6'd59:begin
                    mac5_m0 = head_merge[17];
                    mac5_m1 = outt_weight_reg[9];
                    mac5_add = mac5_reg;
                end
                6'd60:begin
                    mac5_m0 = head_merge[18];
                    mac5_m1 = outt_weight_reg[10];
                    mac5_add = mac5_reg;
                end
                6'd61:begin
                    mac5_m0 = head_merge[19];
                    mac5_m1 = outt_weight_reg[11];
                    mac5_add = mac5_reg;
                end
                default: begin
                    mac5_m0 = 0;
                    mac5_m1 = 0;
                    mac5_add = 0;
                end
            endcase
        end
        default: begin
                    mac5_m0 = 0;
                    mac5_m1 = 0;
                    mac5_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<20; i=i+1) begin
            K[i] <= 0;
        end
    end 
    else begin
        if(current_state==QK)begin
            case (qk_cnt)
                4'd3: begin
                    K[0] <= mac1_out;
                    K[1] <= mac2_out;
                    K[2] <= mac3_out;
                    K[3] <= mac4_out;
                    K[16] <= mac5_out;
                end
                4'd7: begin
                    K[4] <= mac1_out;
                    K[5] <= mac2_out;
                    K[6] <= mac3_out;
                    K[7] <= mac4_out;
                    K[17] <= mac5_out;
                end
                4'd11: begin
                    K[8] <= mac1_out;
                    K[9] <= mac2_out;
                    K[10] <= mac3_out;
                    K[11] <= mac4_out;
                    K[18] <= mac5_out;
                end
                4'd15: begin
                    K[12] <= mac1_out;
                    K[13] <= mac2_out;
                    K[14] <= mac3_out;
                    K[15] <= mac4_out;
                    K[19] <= mac5_out;
                end
                default: K <= K;
            endcase
        end
        else begin
            K <= K;
        end
    end
end
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac6_reg <= 0;
    else mac6_reg <= mac6_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac6_m0 = in_str_reg[0];
                    mac6_m1 = qt_weight_reg[0];
                    mac6_add = 0;
                end
                4'd1: begin
                    mac6_m0 = in_str_reg[1];
                    mac6_m1 = qt_weight_reg[1];
                    mac6_add = mac6_reg;
                end
                4'd2: begin
                    mac6_m0 = in_str_reg[2];
                    mac6_m1 = qt_weight_reg[2];
                    mac6_add = mac6_reg;
                end
                4'd3: begin
                    mac6_m0 = in_str_reg[3];
                    mac6_m1 = qt_weight_reg[3];
                    mac6_add = mac6_reg;
                end
                4'd4: begin
                    mac6_m0 = in_str_reg[4];
                    mac6_m1 = qt_weight_reg[0];
                    mac6_add = 0;
                end
                4'd5: begin
                    mac6_m0 = in_str_reg[5];
                    mac6_m1 = qt_weight_reg[1];
                    mac6_add = mac6_reg;
                end
                4'd6: begin
                    mac6_m0 = in_str_reg[6];
                    mac6_m1 = qt_weight_reg[2];
                    mac6_add = mac6_reg;
                end
                4'd7: begin
                    mac6_m0 = in_str_reg[7];
                    mac6_m1 = qt_weight_reg[3];
                    mac6_add = mac6_reg;
                end
                4'd8: begin
                    mac6_m0 = in_str_reg[8];
                    mac6_m1 = qt_weight_reg[0];
                    mac6_add = 0;
                end
                4'd9: begin
                    mac6_m0 = in_str_reg[9];
                    mac6_m1 = qt_weight_reg[1];
                    mac6_add = mac6_reg;
                end
                4'd10: begin
                    mac6_m0 = in_str_reg[10];
                    mac6_m1 = qt_weight_reg[2];
                    mac6_add = mac6_reg;
                end
                4'd11: begin
                    mac6_m0 = in_str_reg[11];
                    mac6_m1 = qt_weight_reg[3];
                    mac6_add = mac6_reg;
                end
                4'd12: begin
                    mac6_m0 = in_str_reg[12];
                    mac6_m1 = qt_weight_reg[0];
                    mac6_add = 0;
                end
                4'd13: begin
                    mac6_m0 = in_str_reg[13];
                    mac6_m1 = qt_weight_reg[1];
                    mac6_add = mac6_reg;
                end
                4'd14: begin
                    mac6_m0 = in_str_reg[14];
                    mac6_m1 = qt_weight_reg[2];
                    mac6_add = mac6_reg;
                end
                4'd15: begin
                    mac6_m0 = in_str_reg[15];
                    mac6_m1 = qt_weight_reg[3];
                    mac6_add = mac6_reg;
                end
                default: begin
                    mac6_m0 = 0;
                    mac6_m1 = 0;
                    mac6_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac6_m0 = Q[2];
                    mac6_m1 = K[2];
                    mac6_add = 0;
                end
                6'd1:begin
                    mac6_m0 = Q[3];
                    mac6_m1 = K[3];
                    mac6_add = mac6_reg;
                end
                6'd2:begin
                    mac6_m0 = Q[6];
                    mac6_m1 = K[2];
                    mac6_add = 0;
                end
                6'd3:begin
                    mac6_m0 = Q[7];
                    mac6_m1 = K[3];
                    mac6_add = mac6_reg;
                end
                6'd4:begin
                    mac6_m0 = Q[10];
                    mac6_m1 = K[2];
                    mac6_add = 0;
                end
                6'd5:begin
                    mac6_m0 = Q[11];
                    mac6_m1 = K[3];
                    mac6_add = mac6_reg;
                end
                6'd6:begin
                    mac6_m0 = Q[14];
                    mac6_m1 = K[2];
                    mac6_add = 0;
                end
                6'd7:begin
                    mac6_m0 = Q[15];
                    mac6_m1 = K[3];
                    mac6_add = mac6_reg;
                end
                6'd8:begin
                    mac6_m0 = Q[18];
                    mac6_m1 = K[2];
                    mac6_add = 0;
                end
                6'd9:begin
                    mac6_m0 = Q[19];
                    mac6_m1 = K[3];
                    mac6_add = mac6_reg;
                end
                6'd10:begin
                    mac6_m0 = in_str_reg[0];
                    mac6_m1 = vt_weight_reg[4];
                    mac6_add = 0;
                end
                6'd11:begin
                    mac6_m0 = in_str_reg[1];
                    mac6_m1 = vt_weight_reg[5];
                    mac6_add = mac6_reg;
                end
                6'd12:begin
                    mac6_m0 = in_str_reg[2];
                    mac6_m1 = vt_weight_reg[6];
                    mac6_add = mac6_reg;
                end
                6'd13:begin
                    mac6_m0 = in_str_reg[3];
                    mac6_m1 = vt_weight_reg[7];
                    mac6_add = mac6_reg;
                end
                6'd14:begin
                    mac6_m0 = in_str_reg[0];
                    mac6_m1 = vt_weight_reg[12];
                    mac6_add = 0;
                end
                6'd15:begin
                    mac6_m0 = in_str_reg[1];
                    mac6_m1 = vt_weight_reg[13];
                    mac6_add = mac6_reg;
                end
                6'd16:begin
                    mac6_m0 = in_str_reg[2];
                    mac6_m1 = vt_weight_reg[14];
                    mac6_add = mac6_reg;
                end
                6'd17:begin
                    mac6_m0 = in_str_reg[3];
                    mac6_m1 = vt_weight_reg[15];
                    mac6_add = mac6_reg;
                end
                6'd43:begin
                    mac6_m0 = score_h2[0];
                    mac6_m1 = V[2];
                    mac6_add = 0;
                end
                6'd44:begin
                    mac6_m0 = score_h2[1];
                    mac6_m1 = V[6];
                    mac6_add = mac6_reg;
                end
                6'd45:begin
                    mac6_m0 = score_h2[2];
                    mac6_m1 = V[10];
                    mac6_add = mac6_reg;
                end
                6'd46:begin
                    mac6_m0 = score_h2[3];
                    mac6_m1 = V[14];
                    mac6_add = mac6_reg;
                end
                6'd47:begin
                    mac6_m0 = score_h2[4];
                    mac6_m1 = V[18];
                    mac6_add = mac6_reg;
                end
                6'd48:begin
                    mac6_m0 = score_h2[10];
                    mac6_m1 = V[3];
                    mac6_add = 0;
                end
                6'd49:begin
                    mac6_m0 = score_h2[11];
                    mac6_m1 = V[7];
                    mac6_add = mac6_reg;
                end
                6'd50:begin
                    mac6_m0 = score_h2[12];
                    mac6_m1 = V[11];
                    mac6_add = mac6_reg;
                end
                6'd51:begin
                    mac6_m0 = score_h2[13];
                    mac6_m1 = V[15];
                    mac6_add = mac6_reg;
                end
                6'd52:begin
                    mac6_m0 = score_h2[14];
                    mac6_m1 = V[19];
                    mac6_add = mac6_reg;
                end
                6'd53:begin
                    mac6_m0 = head_merge[0];
                    mac6_m1 = outt_weight_reg[4];
                    mac6_add = 0;
                end
                6'd54:begin
                    mac6_m0 = head_merge[1];
                    mac6_m1 = outt_weight_reg[5];
                    mac6_add = mac6_reg;
                end
                6'd55:begin
                    mac6_m0 = head_merge[2];
                    mac6_m1 = outt_weight_reg[6];
                    mac6_add = mac6_reg;
                end
                6'd56:begin
                    mac6_m0 = head_merge[3];
                    mac6_m1 = outt_weight_reg[7];
                    mac6_add = mac6_reg;
                end
                6'd57:begin
                    mac6_m0 = head_merge[0];
                    mac6_m1 = outt_weight_reg[12];
                    mac6_add = 0;
                end
                6'd58:begin
                    mac6_m0 = head_merge[1];
                    mac6_m1 = outt_weight_reg[13];
                    mac6_add = mac6_reg;
                end
                6'd59:begin
                    mac6_m0 = head_merge[2];
                    mac6_m1 = outt_weight_reg[14];
                    mac6_add = mac6_reg;
                end
                6'd60:begin
                    mac6_m0 = head_merge[3];
                    mac6_m1 = outt_weight_reg[15];
                    mac6_add = mac6_reg;
                end
                default: begin
                    mac6_m0 = 0;
                    mac6_m1 = 0;
                    mac6_add = 0;
                end
            endcase
        end
        default: begin
                    mac6_m0 = 0;
                    mac6_m1 = 0;
                    mac6_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac7_reg <= 0;
    else mac7_reg <= mac7_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac7_m0 = in_str_reg[0];
                    mac7_m1 = qt_weight_reg[4];
                    mac7_add = 0;
                end
                4'd1: begin
                    mac7_m0 = in_str_reg[1];
                    mac7_m1 = qt_weight_reg[5];
                    mac7_add = mac7_reg;
                end
                4'd2: begin
                    mac7_m0 = in_str_reg[2];
                    mac7_m1 = qt_weight_reg[6];
                    mac7_add = mac7_reg;
                end
                4'd3: begin
                    mac7_m0 = in_str_reg[3];
                    mac7_m1 = qt_weight_reg[7];
                    mac7_add = mac7_reg;
                end
                4'd4: begin
                    mac7_m0 = in_str_reg[4];
                    mac7_m1 = qt_weight_reg[4];
                    mac7_add = 0;
                end
                4'd5: begin
                    mac7_m0 = in_str_reg[5];
                    mac7_m1 = qt_weight_reg[5];
                    mac7_add = mac7_reg;
                end
                4'd6: begin
                    mac7_m0 = in_str_reg[6];
                    mac7_m1 = qt_weight_reg[6];
                    mac7_add = mac7_reg;
                end
                4'd7: begin
                    mac7_m0 = in_str_reg[7];
                    mac7_m1 = qt_weight_reg[7];
                    mac7_add = mac7_reg;
                end
                4'd8: begin
                    mac7_m0 = in_str_reg[8];
                    mac7_m1 = qt_weight_reg[4];
                    mac7_add = 0;
                end
                4'd9: begin
                    mac7_m0 = in_str_reg[9];
                    mac7_m1 = qt_weight_reg[5];
                    mac7_add = mac7_reg;
                end
                4'd10: begin
                    mac7_m0 = in_str_reg[10];
                    mac7_m1 = qt_weight_reg[6];
                    mac7_add = mac7_reg;
                end
                4'd11: begin
                    mac7_m0 = in_str_reg[11];
                    mac7_m1 = qt_weight_reg[7];
                    mac7_add = mac7_reg;
                end
                4'd12: begin
                    mac7_m0 = in_str_reg[12];
                    mac7_m1 = qt_weight_reg[4];
                    mac7_add = 0;
                end
                4'd13: begin
                    mac7_m0 = in_str_reg[13];
                    mac7_m1 = qt_weight_reg[5];
                    mac7_add = mac7_reg;
                end
                4'd14: begin
                    mac7_m0 = in_str_reg[14];
                    mac7_m1 = qt_weight_reg[6];
                    mac7_add = mac7_reg;
                end
                4'd15: begin
                    mac7_m0 = in_str_reg[15];
                    mac7_m1 = qt_weight_reg[7];
                    mac7_add = mac7_reg;
                end
                default: begin
                    mac7_m0 = 0;
                    mac7_m1 = 0;
                    mac7_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac7_m0 = Q[2];
                    mac7_m1 = K[6];
                    mac7_add = 0;
                end
                6'd1:begin
                    mac7_m0 = Q[3];
                    mac7_m1 = K[7];
                    mac7_add = mac7_reg;
                end
                6'd2:begin
                    mac7_m0 = Q[6];
                    mac7_m1 = K[6];
                    mac7_add = 0;
                end
                6'd3:begin
                    mac7_m0 = Q[7];
                    mac7_m1 = K[7];
                    mac7_add = mac7_reg;
                end
                6'd4:begin
                    mac7_m0 = Q[10];
                    mac7_m1 = K[6];
                    mac7_add = 0;
                end
                6'd5:begin
                    mac7_m0 = Q[11];
                    mac7_m1 = K[7];
                    mac7_add = mac7_reg;
                end
                6'd6:begin
                    mac7_m0 = Q[14];
                    mac7_m1 = K[6];
                    mac7_add = 0;
                end
                6'd7:begin
                    mac7_m0 = Q[15];
                    mac7_m1 = K[7];
                    mac7_add = mac7_reg;
                end
                6'd8:begin
                    mac7_m0 = Q[18];
                    mac7_m1 = K[6];
                    mac7_add = 0;
                end
                6'd9:begin
                    mac7_m0 = Q[19];
                    mac7_m1 = K[7];
                    mac7_add = mac7_reg;
                end
                6'd10:begin
                    mac7_m0 = in_str_reg[4];
                    mac7_m1 = vt_weight_reg[4];
                    mac7_add = 0;
                end
                6'd11:begin
                    mac7_m0 = in_str_reg[5];
                    mac7_m1 = vt_weight_reg[5];
                    mac7_add = mac7_reg;
                end
                6'd12:begin
                    mac7_m0 = in_str_reg[6];
                    mac7_m1 = vt_weight_reg[6];
                    mac7_add = mac7_reg;
                end
                6'd13:begin
                    mac7_m0 = in_str_reg[7];
                    mac7_m1 = vt_weight_reg[7];
                    mac7_add = mac7_reg;
                end
                6'd14:begin
                    mac7_m0 = in_str_reg[4];
                    mac7_m1 = vt_weight_reg[12];
                    mac7_add = 0;
                end
                6'd15:begin
                    mac7_m0 = in_str_reg[5];
                    mac7_m1 = vt_weight_reg[13];
                    mac7_add = mac7_reg;
                end
                6'd16:begin
                    mac7_m0 = in_str_reg[6];
                    mac7_m1 = vt_weight_reg[14];
                    mac7_add = mac7_reg;
                end
                6'd17:begin
                    mac7_m0 = in_str_reg[7];
                    mac7_m1 = vt_weight_reg[15];
                    mac7_add = mac7_reg;
                end
                6'd43:begin
                    mac7_m0 = score_h2[0];
                    mac7_m1 = V[3];
                    mac7_add = 0;
                end
                6'd44:begin
                    mac7_m0 = score_h2[1];
                    mac7_m1 = V[7];
                    mac7_add = mac7_reg;
                end
                6'd45:begin
                    mac7_m0 = score_h2[2];
                    mac7_m1 = V[11];
                    mac7_add = mac7_reg;
                end
                6'd46:begin
                    mac7_m0 = score_h2[3];
                    mac7_m1 = V[15];
                    mac7_add = mac7_reg;
                end
                6'd47:begin
                    mac7_m0 = score_h2[4];
                    mac7_m1 = V[19];
                    mac7_add = mac7_reg;
                end
                6'd48:begin
                    mac7_m0 = score_h2[15];
                    mac7_m1 = V[2];
                    mac7_add = 0;
                end
                6'd49:begin
                    mac7_m0 = score_h2[16];
                    mac7_m1 = V[6];
                    mac7_add = mac7_reg;
                end
                6'd50:begin
                    mac7_m0 = score_h2[17];
                    mac7_m1 = V[10];
                    mac7_add = mac7_reg;
                end
                6'd51:begin
                    mac7_m0 = score_h2[18];
                    mac7_m1 = V[14];
                    mac7_add = mac7_reg;
                end
                6'd52:begin
                    mac7_m0 = score_h2[19];
                    mac7_m1 = V[18];
                    mac7_add = mac7_reg;
                end
                6'd53:begin
                    mac7_m0 = head_merge[4];
                    mac7_m1 = outt_weight_reg[4];
                    mac7_add = 0;
                end
                6'd54:begin
                    mac7_m0 = head_merge[5];
                    mac7_m1 = outt_weight_reg[5];
                    mac7_add = mac7_reg;
                end
                6'd55:begin
                    mac7_m0 = head_merge[6];
                    mac7_m1 = outt_weight_reg[6];
                    mac7_add = mac7_reg;
                end
                6'd56:begin
                    mac7_m0 = head_merge[7];
                    mac7_m1 = outt_weight_reg[7];
                    mac7_add = mac7_reg;
                end
                6'd57:begin
                    mac7_m0 = head_merge[4];
                    mac7_m1 = outt_weight_reg[12];
                    mac7_add = 0;
                end
                6'd58:begin
                    mac7_m0 = head_merge[5];
                    mac7_m1 = outt_weight_reg[13];
                    mac7_add = mac7_reg;
                end
                6'd59:begin
                    mac7_m0 = head_merge[6];
                    mac7_m1 = outt_weight_reg[14];
                    mac7_add = mac7_reg;
                end
                6'd60:begin
                    mac7_m0 = head_merge[7];
                    mac7_m1 = outt_weight_reg[15];
                    mac7_add = mac7_reg;
                end
                default: begin
                    mac7_m0 = 0;
                    mac7_m1 = 0;
                    mac7_add = 0;
                end
            endcase
        end
        default: begin
                    mac7_m0 = 0;
                    mac7_m1 = 0;
                    mac7_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac8_reg <= 0;
    else mac8_reg <= mac8_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac8_m0 = in_str_reg[0];
                    mac8_m1 = qt_weight_reg[8];
                    mac8_add = 0;
                end
                4'd1: begin
                    mac8_m0 = in_str_reg[1];
                    mac8_m1 = qt_weight_reg[9];
                    mac8_add = mac8_reg;
                end
                4'd2: begin
                    mac8_m0 = in_str_reg[2];
                    mac8_m1 = qt_weight_reg[10];
                    mac8_add = mac8_reg;
                end
                4'd3: begin
                    mac8_m0 = in_str_reg[3];
                    mac8_m1 = qt_weight_reg[11];
                    mac8_add = mac8_reg;
                end
                4'd4: begin
                    mac8_m0 = in_str_reg[4];
                    mac8_m1 = qt_weight_reg[8];
                    mac8_add = 0;
                end
                4'd5: begin
                    mac8_m0 = in_str_reg[5];
                    mac8_m1 = qt_weight_reg[9];
                    mac8_add = mac8_reg;
                end
                4'd6: begin
                    mac8_m0 = in_str_reg[6];
                    mac8_m1 = qt_weight_reg[10];
                    mac8_add = mac8_reg;
                end
                4'd7: begin
                    mac8_m0 = in_str_reg[7];
                    mac8_m1 = qt_weight_reg[11];
                    mac8_add = mac8_reg;
                end
                4'd8: begin
                    mac8_m0 = in_str_reg[8];
                    mac8_m1 = qt_weight_reg[8];
                    mac8_add = 0;
                end
                4'd9: begin
                    mac8_m0 = in_str_reg[9];
                    mac8_m1 = qt_weight_reg[9];
                    mac8_add = mac8_reg;
                end
                4'd10: begin
                    mac8_m0 = in_str_reg[10];
                    mac8_m1 = qt_weight_reg[10];
                    mac8_add = mac8_reg;
                end
                4'd11: begin
                    mac8_m0 = in_str_reg[11];
                    mac8_m1 = qt_weight_reg[11];
                    mac8_add = mac8_reg;
                end
                4'd12: begin
                    mac8_m0 = in_str_reg[12];
                    mac8_m1 = qt_weight_reg[8];
                    mac8_add = 0;
                end
                4'd13: begin
                    mac8_m0 = in_str_reg[13];
                    mac8_m1 = qt_weight_reg[9];
                    mac8_add = mac8_reg;
                end
                4'd14: begin
                    mac8_m0 = in_str_reg[14];
                    mac8_m1 = qt_weight_reg[10];
                    mac8_add = mac8_reg;
                end
                4'd15: begin
                    mac8_m0 = in_str_reg[15];
                    mac8_m1 = qt_weight_reg[11];
                    mac8_add = mac8_reg;
                end
                default: begin
                    mac8_m0 = 0;
                    mac8_m1 = 0;
                    mac8_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac8_m0 = Q[2];
                    mac8_m1 = K[10];
                    mac8_add = 0;
                end
                6'd1:begin
                    mac8_m0 = Q[3];
                    mac8_m1 = K[11];
                    mac8_add = mac8_reg;
                end
                6'd2:begin
                    mac8_m0 = Q[6];
                    mac8_m1 = K[10];
                    mac8_add = 0;
                end
                6'd3:begin
                    mac8_m0 = Q[7];
                    mac8_m1 = K[11];
                    mac8_add = mac8_reg;
                end
                6'd4:begin
                    mac8_m0 = Q[10];
                    mac8_m1 = K[10];
                    mac8_add = 0;
                end
                6'd5:begin
                    mac8_m0 = Q[11];
                    mac8_m1 = K[11];
                    mac8_add = mac8_reg;
                end
                6'd6:begin
                    mac8_m0 = Q[14];
                    mac8_m1 = K[10];
                    mac8_add = 0;
                end
                6'd7:begin
                    mac8_m0 = Q[15];
                    mac8_m1 = K[11];
                    mac8_add = mac8_reg;
                end
                6'd8:begin
                    mac8_m0 = Q[18];
                    mac8_m1 = K[10];
                    mac8_add = 0;
                end
                6'd9:begin
                    mac8_m0 = Q[19];
                    mac8_m1 = K[11];
                    mac8_add = mac8_reg;
                end
                6'd10:begin
                    mac8_m0 = in_str_reg[8];
                    mac8_m1 = vt_weight_reg[4];
                    mac8_add = 0;
                end
                6'd11:begin
                    mac8_m0 = in_str_reg[9];
                    mac8_m1 = vt_weight_reg[5];
                    mac8_add = mac8_reg;
                end
                6'd12:begin
                    mac8_m0 = in_str_reg[10];
                    mac8_m1 = vt_weight_reg[6];
                    mac8_add = mac8_reg;
                end
                6'd13:begin
                    mac8_m0 = in_str_reg[11];
                    mac8_m1 = vt_weight_reg[7];
                    mac8_add = mac8_reg;
                end
                6'd14:begin
                    mac8_m0 = in_str_reg[8];
                    mac8_m1 = vt_weight_reg[12];
                    mac8_add = 0;
                end
                6'd15:begin
                    mac8_m0 = in_str_reg[9];
                    mac8_m1 = vt_weight_reg[13];
                    mac8_add = mac8_reg;
                end
                6'd16:begin
                    mac8_m0 = in_str_reg[10];
                    mac8_m1 = vt_weight_reg[14];
                    mac8_add = mac8_reg;
                end
                6'd17:begin
                    mac8_m0 = in_str_reg[11];
                    mac8_m1 = vt_weight_reg[15];
                    mac8_add = mac8_reg;
                end
                6'd43:begin
                    mac8_m0 = score_h2[5];
                    mac8_m1 = V[2];
                    mac8_add = 0;
                end
                6'd44:begin
                    mac8_m0 = score_h2[6];
                    mac8_m1 = V[6];
                    mac8_add = mac8_reg;
                end
                6'd45:begin
                    mac8_m0 = score_h2[7];
                    mac8_m1 = V[10];
                    mac8_add = mac8_reg;
                end
                6'd46:begin
                    mac8_m0 = score_h2[8];
                    mac8_m1 = V[14];
                    mac8_add = mac8_reg;
                end
                6'd47:begin
                    mac8_m0 = score_h2[9];
                    mac8_m1 = V[18];
                    mac8_add = mac8_reg;
                end
                6'd48:begin
                    mac8_m0 = score_h2[15];
                    mac8_m1 = V[3];
                    mac8_add = 0;
                end
                6'd49:begin
                    mac8_m0 = score_h2[16];
                    mac8_m1 = V[7];
                    mac8_add = mac8_reg;
                end
                6'd50:begin
                    mac8_m0 = score_h2[17];
                    mac8_m1 = V[11];
                    mac8_add = mac8_reg;
                end
                6'd51:begin
                    mac8_m0 = score_h2[18];
                    mac8_m1 = V[15];
                    mac8_add = mac8_reg;
                end
                6'd52:begin
                    mac8_m0 = score_h2[19];
                    mac8_m1 = V[19];
                    mac8_add = mac8_reg;
                end
                6'd53:begin
                    mac8_m0 = head_merge[8];
                    mac8_m1 = outt_weight_reg[4];
                    mac8_add = 0;
                end
                6'd54:begin
                    mac8_m0 = head_merge[9];
                    mac8_m1 = outt_weight_reg[5];
                    mac8_add = mac8_reg;
                end
                6'd55:begin
                    mac8_m0 = head_merge[10];
                    mac8_m1 = outt_weight_reg[6];
                    mac8_add = mac8_reg;
                end
                6'd56:begin
                    mac8_m0 = head_merge[11];
                    mac8_m1 = outt_weight_reg[7];
                    mac8_add = mac8_reg;
                end
                6'd57:begin
                    mac8_m0 = head_merge[8];
                    mac8_m1 = outt_weight_reg[12];
                    mac8_add = 0;
                end
                6'd58:begin
                    mac8_m0 = head_merge[9];
                    mac8_m1 = outt_weight_reg[13];
                    mac8_add = mac8_reg;
                end
                6'd59:begin
                    mac8_m0 = head_merge[10];
                    mac8_m1 = outt_weight_reg[14];
                    mac8_add = mac8_reg;
                end
                6'd60:begin
                    mac8_m0 = head_merge[11];
                    mac8_m1 = outt_weight_reg[15];
                    mac8_add = mac8_reg;
                end
                default: begin
                    mac8_m0 = 0;
                    mac8_m1 = 0;
                    mac8_add = 0;
                end
            endcase
        end
        default: begin
                    mac8_m0 = 0;
                    mac8_m1 = 0;
                    mac8_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac9_reg <= 0;
    else mac9_reg <= mac9_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac9_m0 = in_str_reg[0];
                    mac9_m1 = qt_weight_reg[12];
                    mac9_add = 0;
                end
                4'd1: begin
                    mac9_m0 = in_str_reg[1];
                    mac9_m1 = qt_weight_reg[13];
                    mac9_add = mac9_reg;
                end
                4'd2: begin
                    mac9_m0 = in_str_reg[2];
                    mac9_m1 = qt_weight_reg[14];
                    mac9_add = mac9_reg;
                end
                4'd3: begin
                    mac9_m0 = in_str_reg[3];
                    mac9_m1 = qt_weight_reg[15];
                    mac9_add = mac9_reg;
                end
                4'd4: begin
                    mac9_m0 = in_str_reg[4];
                    mac9_m1 = qt_weight_reg[12];
                    mac9_add = 0;
                end
                4'd5: begin
                    mac9_m0 = in_str_reg[5];
                    mac9_m1 = qt_weight_reg[13];
                    mac9_add = mac9_reg;
                end
                4'd6: begin
                    mac9_m0 = in_str_reg[6];
                    mac9_m1 = qt_weight_reg[14];
                    mac9_add = mac9_reg;
                end
                4'd7: begin
                    mac9_m0 = in_str_reg[7];
                    mac9_m1 = qt_weight_reg[15];
                    mac9_add = mac9_reg;
                end
                4'd8: begin
                    mac9_m0 = in_str_reg[8];
                    mac9_m1 = qt_weight_reg[12];
                    mac9_add = 0;
                end
                4'd9: begin
                    mac9_m0 = in_str_reg[9];
                    mac9_m1 = qt_weight_reg[13];
                    mac9_add = mac9_reg;
                end
                4'd10: begin
                    mac9_m0 = in_str_reg[10];
                    mac9_m1 = qt_weight_reg[14];
                    mac9_add = mac9_reg;
                end
                4'd11: begin
                    mac9_m0 = in_str_reg[11];
                    mac9_m1 = qt_weight_reg[15];
                    mac9_add = mac9_reg;
                end
                4'd12: begin
                    mac9_m0 = in_str_reg[12];
                    mac9_m1 = qt_weight_reg[12];
                    mac9_add = 0;
                end
                4'd13: begin
                    mac9_m0 = in_str_reg[13];
                    mac9_m1 = qt_weight_reg[13];
                    mac9_add = mac9_reg;
                end
                4'd14: begin
                    mac9_m0 = in_str_reg[14];
                    mac9_m1 = qt_weight_reg[14];
                    mac9_add = mac9_reg;
                end
                4'd15: begin
                    mac9_m0 = in_str_reg[15];
                    mac9_m1 = qt_weight_reg[15];
                    mac9_add = mac9_reg;
                end
                default: begin
                    mac9_m0 = 0;
                    mac9_m1 = 0;
                    mac9_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac9_m0 = Q[2];
                    mac9_m1 = K[14];
                    mac9_add = 0;
                end
                6'd1:begin
                    mac9_m0 = Q[3];
                    mac9_m1 = K[15];
                    mac9_add = mac9_reg;
                end
                6'd2:begin
                    mac9_m0 = Q[6];
                    mac9_m1 = K[14];
                    mac9_add = 0;
                end
                6'd3:begin
                    mac9_m0 = Q[7];
                    mac9_m1 = K[15];
                    mac9_add = mac9_reg;
                end
                6'd4:begin
                    mac9_m0 = Q[10];
                    mac9_m1 = K[14];
                    mac9_add = 0;
                end
                6'd5:begin
                    mac9_m0 = Q[11];
                    mac9_m1 = K[15];
                    mac9_add = mac9_reg;
                end
                6'd6:begin
                    mac9_m0 = Q[14];
                    mac9_m1 = K[14];
                    mac9_add = 0;
                end
                6'd7:begin
                    mac9_m0 = Q[15];
                    mac9_m1 = K[15];
                    mac9_add = mac9_reg;
                end
                6'd8:begin
                    mac9_m0 = Q[18];
                    mac9_m1 = K[14];
                    mac9_add = 0;
                end
                6'd9:begin
                    mac9_m0 = Q[19];
                    mac9_m1 = K[15];
                    mac9_add = mac9_reg;
                end
                6'd10:begin
                    mac9_m0 = in_str_reg[12];
                    mac9_m1 = vt_weight_reg[4];
                    mac9_add = 0;
                end
                6'd11:begin
                    mac9_m0 = in_str_reg[13];
                    mac9_m1 = vt_weight_reg[5];
                    mac9_add = mac9_reg;
                end
                6'd12:begin
                    mac9_m0 = in_str_reg[14];
                    mac9_m1 = vt_weight_reg[6];
                    mac9_add = mac9_reg;
                end
                6'd13:begin
                    mac9_m0 = in_str_reg[15];
                    mac9_m1 = vt_weight_reg[7];
                    mac9_add = mac9_reg;
                end
                6'd14:begin
                    mac9_m0 = in_str_reg[12];
                    mac9_m1 = vt_weight_reg[12];
                    mac9_add = 0;
                end
                6'd15:begin
                    mac9_m0 = in_str_reg[13];
                    mac9_m1 = vt_weight_reg[13];
                    mac9_add = mac9_reg;
                end
                6'd16:begin
                    mac9_m0 = in_str_reg[14];
                    mac9_m1 = vt_weight_reg[14];
                    mac9_add = mac9_reg;
                end
                6'd17:begin
                    mac9_m0 = in_str_reg[15];
                    mac9_m1 = vt_weight_reg[15];
                    mac9_add = mac9_reg;
                end
                6'd43:begin
                    mac9_m0 = score_h2[5];
                    mac9_m1 = V[3];
                    mac9_add = 0;
                end
                6'd44:begin
                    mac9_m0 = score_h2[6];
                    mac9_m1 = V[7];
                    mac9_add = mac9_reg;
                end
                6'd45:begin
                    mac9_m0 = score_h2[7];
                    mac9_m1 = V[11];
                    mac9_add = mac9_reg;
                end
                6'd46:begin
                    mac9_m0 = score_h2[8];
                    mac9_m1 = V[15];
                    mac9_add = mac9_reg;
                end
                6'd47:begin
                    mac9_m0 = score_h2[9];
                    mac9_m1 = V[19];
                    mac9_add = mac9_reg;
                end
                6'd49:begin
                    mac9_m0 = div2_reg;
                    mac9_m1 = V[2];
                    mac9_add = 0;
                end
                6'd50:begin
                    mac9_m0 = div2_reg;
                    mac9_m1 = V[6];
                    mac9_add = mac9_reg;
                end
                6'd51:begin
                    mac9_m0 = div2_reg;
                    mac9_m1 = V[10];
                    mac9_add = mac9_reg;
                end
                6'd52:begin
                    mac9_m0 = div2_reg;
                    mac9_m1 = V[14];
                    mac9_add = mac9_reg;
                end
                6'd53:begin
                    mac9_m0 = div2_reg;
                    mac9_m1 = V[18];
                    mac9_add = mac9_reg;
                end
                6'd54:begin
                    mac9_m0 = head_merge[12];
                    mac9_m1 = outt_weight_reg[4];
                    mac9_add = 0;
                end
                6'd55:begin
                    mac9_m0 = head_merge[13];
                    mac9_m1 = outt_weight_reg[5];
                    mac9_add = mac9_reg;
                end
                6'd56:begin
                    mac9_m0 = head_merge[14];
                    mac9_m1 = outt_weight_reg[6];
                    mac9_add = mac9_reg;
                end
                6'd57:begin
                    mac9_m0 = head_merge[15];
                    mac9_m1 = outt_weight_reg[7];
                    mac9_add = mac9_reg;
                end
                6'd58:begin
                    mac9_m0 = head_merge[12];
                    mac9_m1 = outt_weight_reg[12];
                    mac9_add = 0;
                end
                6'd59:begin
                    mac9_m0 = head_merge[13];
                    mac9_m1 = outt_weight_reg[13];
                    mac9_add = mac9_reg;
                end
                6'd60:begin
                    mac9_m0 = head_merge[14];
                    mac9_m1 = outt_weight_reg[14];
                    mac9_add = mac9_reg;
                end
                6'd61:begin
                    mac9_m0 = head_merge[15];
                    mac9_m1 = outt_weight_reg[15];
                    mac9_add = mac9_reg;
                end
                default: begin
                    mac9_m0 = 0;
                    mac9_m1 = 0;
                    mac9_add = 0;
                end
            endcase
        end
        default: begin
                    mac9_m0 = 0;
                    mac9_m1 = 0;
                    mac9_add = 0;
                end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) mac10_reg <= 0;
    else mac10_reg <= mac10_out;
end
always @(*) begin
    case (current_state)
        QK:begin
            case (qk_cnt)
                4'd0: begin
                    mac10_m0 = in_str_reg[16];
                    mac10_m1 = qt_weight_reg[0];
                    mac10_add = 0;
                end
                4'd1: begin
                    mac10_m0 = in_str_reg[17];
                    mac10_m1 = qt_weight_reg[1];
                    mac10_add = mac10_reg;
                end
                4'd2: begin
                    mac10_m0 = in_str_reg[18];
                    mac10_m1 = qt_weight_reg[2];
                    mac10_add = mac10_reg;
                end
                4'd3: begin
                    mac10_m0 = in_str_reg[19];
                    mac10_m1 = qt_weight_reg[3];
                    mac10_add = mac10_reg;
                end
                4'd4: begin
                    mac10_m0 = in_str_reg[16];
                    mac10_m1 = qt_weight_reg[4];
                    mac10_add = 0;
                end
                4'd5: begin
                    mac10_m0 = in_str_reg[17];
                    mac10_m1 = qt_weight_reg[5];
                    mac10_add = mac10_reg;
                end
                4'd6: begin
                    mac10_m0 = in_str_reg[18];
                    mac10_m1 = qt_weight_reg[6];
                    mac10_add = mac10_reg;
                end
                4'd7: begin
                    mac10_m0 = in_str_reg[19];
                    mac10_m1 = qt_weight_reg[7];
                    mac10_add = mac10_reg;
                end
                4'd8: begin
                    mac10_m0 = in_str_reg[16];
                    mac10_m1 = qt_weight_reg[8];
                    mac10_add = 0;
                end
                4'd9: begin
                    mac10_m0 = in_str_reg[17];
                    mac10_m1 = qt_weight_reg[9];
                    mac10_add = mac10_reg;
                end
                4'd10: begin
                    mac10_m0 = in_str_reg[18];
                    mac10_m1 = qt_weight_reg[10];
                    mac10_add = mac10_reg;
                end
                4'd11: begin
                    mac10_m0 = in_str_reg[19];
                    mac10_m1 = qt_weight_reg[11];
                    mac10_add = mac10_reg;
                end
                4'd12: begin
                    mac10_m0 = in_str_reg[16];
                    mac10_m1 = qt_weight_reg[12];
                    mac10_add = 0;
                end
                4'd13: begin
                    mac10_m0 = in_str_reg[17];
                    mac10_m1 = qt_weight_reg[13];
                    mac10_add = mac10_reg;
                end
                4'd14: begin
                    mac10_m0 = in_str_reg[18];
                    mac10_m1 = qt_weight_reg[14];
                    mac10_add = mac10_reg;
                end
                4'd15: begin
                    mac10_m0 = in_str_reg[19];
                    mac10_m1 = qt_weight_reg[15];
                    mac10_add = mac10_reg;
                end
                default: begin
                    mac10_m0 = 0;
                    mac10_m1 = 0;
                    mac10_add = 0;
                end
            endcase
        end
        CAL:begin
            case (cal_cnt)
                6'd0:begin
                    mac10_m0 = Q[2];
                    mac10_m1 = K[18];
                    mac10_add = 0;
                end
                6'd1:begin
                    mac10_m0 = Q[3];
                    mac10_m1 = K[19];
                    mac10_add = mac10_reg;
                end
                6'd2:begin
                    mac10_m0 = Q[6];
                    mac10_m1 = K[18];
                    mac10_add = 0;
                end
                6'd3:begin
                    mac10_m0 = Q[7];
                    mac10_m1 = K[19];
                    mac10_add = mac10_reg;
                end
                6'd4:begin
                    mac10_m0 = Q[10];
                    mac10_m1 = K[18];
                    mac10_add = 0;
                end
                6'd5:begin
                    mac10_m0 = Q[11];
                    mac10_m1 = K[19];
                    mac10_add = mac10_reg;
                end
                6'd6:begin
                    mac10_m0 = Q[14];
                    mac10_m1 = K[18];
                    mac10_add = 0;
                end
                6'd7:begin
                    mac10_m0 = Q[15];
                    mac10_m1 = K[19];
                    mac10_add = mac10_reg;
                end
                6'd8:begin
                    mac10_m0 = Q[18];
                    mac10_m1 = K[18];
                    mac10_add = 0;
                end
                6'd9:begin
                    mac10_m0 = Q[19];
                    mac10_m1 = K[19];
                    mac10_add = mac10_reg;
                end
                6'd10:begin
                    mac10_m0 = in_str_reg[16];
                    mac10_m1 = vt_weight_reg[4];
                    mac10_add = 0;
                end
                6'd11:begin
                    mac10_m0 = in_str_reg[17];
                    mac10_m1 = vt_weight_reg[5];
                    mac10_add = mac10_reg;
                end
                6'd12:begin
                    mac10_m0 = in_str_reg[18];
                    mac10_m1 = vt_weight_reg[6];
                    mac10_add = mac10_reg;
                end
                6'd13:begin
                    mac10_m0 = in_str_reg[19];
                    mac10_m1 = vt_weight_reg[7];
                    mac10_add = mac10_reg;
                end
                6'd14:begin
                    mac10_m0 = in_str_reg[16];
                    mac10_m1 = vt_weight_reg[12];
                    mac10_add = 0;
                end
                6'd15:begin
                    mac10_m0 = in_str_reg[17];
                    mac10_m1 = vt_weight_reg[13];
                    mac10_add = mac10_reg;
                end
                6'd16:begin
                    mac10_m0 = in_str_reg[18];
                    mac10_m1 = vt_weight_reg[14];
                    mac10_add = mac10_reg;
                end
                6'd17:begin
                    mac10_m0 = in_str_reg[19];
                    mac10_m1 = vt_weight_reg[15];
                    mac10_add = mac10_reg;
                end
                6'd43:begin
                    mac10_m0 = score_h2[10];
                    mac10_m1 = V[2];
                    mac10_add = 0;
                end
                6'd44:begin
                    mac10_m0 = score_h2[11];
                    mac10_m1 = V[6];
                    mac10_add = mac10_reg;
                end
                6'd45:begin
                    mac10_m0 = score_h2[12];
                    mac10_m1 = V[10];
                    mac10_add = mac10_reg;
                end
                6'd46:begin
                    mac10_m0 = score_h2[13];
                    mac10_m1 = V[14];
                    mac10_add = mac10_reg;
                end
                6'd47:begin
                    mac10_m0 = score_h2[14];
                    mac10_m1 = V[18];
                    mac10_add = mac10_reg;
                end
                6'd49:begin
                    mac10_m0 = div2_reg;
                    mac10_m1 = V[3];
                    mac10_add = 0;
                end
                6'd50:begin
                    mac10_m0 = div2_reg;
                    mac10_m1 = V[7];
                    mac10_add = mac10_reg;
                end
                6'd51:begin
                    mac10_m0 = div2_reg;
                    mac10_m1 = V[11];
                    mac10_add = mac10_reg;
                end
                6'd52:begin
                    mac10_m0 = div2_reg;
                    mac10_m1 = V[15];
                    mac10_add = mac10_reg;
                end
                6'd53:begin
                    mac10_m0 = div2_reg;
                    mac10_m1 = V[19];
                    mac10_add = mac10_reg;
                end
                6'd54:begin
                    mac10_m0 = mac4_reg;
                    mac10_m1 = outt_weight_reg[4];
                    mac10_add = 0;
                end
                6'd55:begin
                    mac10_m0 = head_merge[17];
                    mac10_m1 = outt_weight_reg[5];
                    mac10_add = mac10_reg;
                end
                6'd56:begin
                    mac10_m0 = head_merge[18];
                    mac10_m1 = outt_weight_reg[6];
                    mac10_add = mac10_reg;
                end
                6'd57:begin
                    mac10_m0 = head_merge[19];
                    mac10_m1 = outt_weight_reg[7];
                    mac10_add = mac10_reg;
                end
                6'd58:begin
                    mac10_m0 = head_merge[16];
                    mac10_m1 = outt_weight_reg[12];
                    mac10_add = 0;
                end
                6'd59:begin
                    mac10_m0 = head_merge[17];
                    mac10_m1 = outt_weight_reg[13];
                    mac10_add = mac10_reg;
                end
                6'd60:begin
                    mac10_m0 = head_merge[18];
                    mac10_m1 = outt_weight_reg[14];
                    mac10_add = mac10_reg;
                end
                6'd61:begin
                    mac10_m0 = head_merge[19];
                    mac10_m1 = outt_weight_reg[15];
                    mac10_add = mac10_reg;
                end
                default: begin
                    mac10_m0 = 0;
                    mac10_m1 = 0;
                    mac10_add = 0;
                end
            endcase
        end
        default: begin
                    mac10_m0 = 0;
                    mac10_m1 = 0;
                    mac10_add = 0;
                end
    endcase
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<20; i=i+1) begin
            Q[i] <= 0;
        end
    end 
    else begin
        if(current_state==QK)begin
            case (qk_cnt)
                4'd3: begin
                    Q[0] <= mac6_out;
                    Q[1] <= mac7_out;
                    Q[2] <= mac8_out;
                    Q[3] <= mac9_out;
                    Q[16] <= mac10_out;
                end
                4'd7: begin
                    Q[4] <= mac6_out;
                    Q[5] <= mac7_out;
                    Q[6] <= mac8_out;
                    Q[7] <= mac9_out;
                    Q[17] <= mac10_out;
                end
                4'd11: begin
                    Q[8] <= mac6_out;
                    Q[9] <= mac7_out;
                    Q[10] <= mac8_out;
                    Q[11] <= mac9_out;
                    Q[18] <= mac10_out;
                end
                4'd15: begin
                    Q[12] <= mac6_out;
                    Q[13] <= mac7_out;
                    Q[14] <= mac8_out;
                    Q[15] <= mac9_out;
                    Q[19] <= mac10_out;
                end
                default: Q <= Q;
            endcase
        end
        else begin
            Q <= Q;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<20; i=i+1) begin
            V[i] <= 0;
        end
    end 
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
                6'd13: begin
                    V[0] <= mac1_out;
                    V[1] <= mac6_out;
                    V[4] <= mac2_out;
                    V[5] <= mac7_out;
                    V[8] <= mac3_out;
                    V[9] <= mac8_out;
                    V[12] <= mac4_out;
                    V[13] <= mac9_out;
                    V[16] <= mac5_out;
                    V[17] <= mac10_out;
                end
                6'd17: begin
                    V[2] <= mac1_out;
                    V[3] <= mac6_out;
                    V[6] <= mac2_out;
                    V[7] <= mac7_out;
                    V[10] <= mac3_out; 
                    V[11] <= mac8_out; 
                    V[14] <= mac4_out; 
                    V[15] <= mac9_out; 
                    V[18] <= mac5_out; 
                    V[19] <= mac10_out;
                end
                default: V <= V;
            endcase
        end
        else begin
            V <= V;
        end
    end
end
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//CALCULATE
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cal_cnt <= 0;
    else begin
        if(current_state==IDLE) cal_cnt <= 0;
        else if (current_state==CAL) cal_cnt <= cal_cnt + 1;
        else cal_cnt <= cal_cnt;
    end 
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<25; i=i+1) begin
            score_h1[i] <= 0;
        end
    end
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
            6'd2: begin
                score_h1[0] <= mac1_reg;
                score_h1[1] <= mac2_reg;
                score_h1[2] <= mac3_reg;
                score_h1[3] <= mac4_reg;
                score_h1[4] <= mac5_reg;
            end
            6'd4: begin
                score_h1[5] <= mac1_reg;
                score_h1[6] <= mac2_reg;
                score_h1[7] <= mac3_reg;
                score_h1[8] <= mac4_reg;
                score_h1[9] <= mac5_reg;
                score_h1[0] <= div1_reg;
            end
            6'd5: begin
                score_h1[1] <= div1_reg;
                score_h1[0] <= exp1_reg;
            end
            6'd6: begin
                score_h1[10] <= mac1_reg;
                score_h1[11] <= mac2_reg;
                score_h1[12] <= mac3_reg;
                score_h1[13] <= mac4_reg;
                score_h1[14] <= mac5_reg;
                score_h1[2] <= div1_reg;
                score_h1[1] <= exp1_reg;
            end
            6'd7: begin
                score_h1[3] <= div1_reg;
                score_h1[2] <= exp1_reg;
            end
            6'd8: begin
                score_h1[15] <= mac1_reg;
                score_h1[16] <= mac2_reg;
                score_h1[17] <= mac3_reg;
                score_h1[18] <= mac4_reg;
                score_h1[19] <= mac5_reg;
                score_h1[4] <= div1_reg;
                score_h1[3] <= exp1_reg;
            end
            6'd9: begin
                score_h1[5] <= div1_reg;
                score_h1[4] <= exp1_reg;
            end
            6'd10: begin
                score_h1[20] <= mac1_reg;
                score_h1[21] <= mac2_reg;
                score_h1[22] <= mac3_reg;
                score_h1[23] <= mac4_reg;
                score_h1[24] <= mac5_reg;
                score_h1[6] <= div1_reg;
                score_h1[5] <= exp1_reg;
            end
            6'd11: begin
                score_h1[7] <= div1_reg;
                score_h1[6] <= exp1_reg;
            end
            6'd12: begin
                score_h1[8] <= div1_reg;
                score_h1[7] <= exp1_reg;
            end
            6'd13: begin
                score_h1[9] <= div1_reg;
                score_h1[8] <= exp1_reg;
            end
            6'd14: begin
                score_h1[10] <= div1_reg;
                score_h1[9] <= exp1_reg;
            end
            6'd15: begin
                score_h1[11] <= div1_reg;
                score_h1[10] <= exp1_reg;
            end
            6'd16: begin
                score_h1[12] <= div1_reg;
                score_h1[11] <= exp1_reg;
            end
            6'd17: begin
                score_h1[13] <= div1_reg;
                score_h1[12] <= exp1_reg;
            end
            6'd18: begin
                score_h1[14] <= div1_reg;
                score_h1[13] <= exp1_reg;
            end
            6'd19: begin
                score_h1[15] <= div1_reg;
                score_h1[14] <= exp1_reg;
            end
            6'd20: begin
                score_h1[16] <= div1_reg;
                score_h1[15] <= exp1_reg;
            end
            6'd21: begin
                score_h1[17] <= div1_reg;
                score_h1[16] <= exp1_reg;
            end
            6'd22: begin
                score_h1[18] <= div1_reg;
                score_h1[17] <= exp1_reg;
            end
            6'd23: begin
                score_h1[19] <= div1_reg;
                score_h1[18] <= exp1_reg;
            end
            6'd24: begin
                score_h1[20] <= div1_reg;
                score_h1[19] <= exp1_reg;
            end
            6'd25: begin
                score_h1[21] <= div1_reg;
                score_h1[20] <= exp1_reg;
            end
            6'd26: begin
                score_h1[22] <= div1_reg;
                score_h1[21] <= exp1_reg;
            end
            6'd27: begin
                score_h1[23] <= div1_reg;
                score_h1[22] <= exp1_reg;
            end
            6'd28: begin
                score_h1[24] <= div1_reg;
                score_h1[23] <= exp1_reg;
            end
            6'd29: begin
                score_h1[24] <= exp1_reg;
                score_h1[0] <= div1_reg;
            end    
            6'd30: score_h1[1] <= div1_reg;
            6'd31: score_h1[2] <= div1_reg;
            6'd32: score_h1[3] <= div1_reg;
            6'd33: score_h1[4] <= div1_reg;
            6'd34: score_h1[5] <= div1_reg;
            6'd35: score_h1[6] <= div1_reg;
            6'd36: score_h1[7] <= div1_reg;
            6'd37: score_h1[8] <= div1_reg;
            6'd38: score_h1[9] <= div1_reg;
            6'd39: score_h1[10] <= div1_reg;
            6'd40: score_h1[11] <= div1_reg;
            6'd41: score_h1[12] <= div1_reg;
            6'd42: score_h1[13] <= div1_reg;
            6'd43: score_h1[14] <= div1_reg;
            6'd44: score_h1[15] <= div1_reg;
            6'd45: score_h1[16] <= div1_reg;
            6'd46: score_h1[17] <= div1_reg;
            6'd47: score_h1[18] <= div1_reg;
            6'd48: score_h1[19] <= div1_reg;
            6'd49: score_h1[20] <= div1_reg;
            6'd50: score_h1[21] <= div1_reg;
            6'd51: score_h1[22] <= div1_reg;
            6'd52: score_h1[23] <= div1_reg;
            6'd53: score_h1[24] <= div1_reg;
            default: score_h1 <= score_h1;
            endcase
        end
        else begin
            score_h1 <= score_h1;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<25; i=i+1) begin
            score_h2[i] <= 0;
        end
    end
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
            6'd2: begin
                score_h2[0] <= mac6_reg;
                score_h2[1] <= mac7_reg;
                score_h2[2] <= mac8_reg;
                score_h2[3] <= mac9_reg;
                score_h2[4] <= mac10_reg;
            end
            6'd4: begin
                score_h2[5] <= mac6_reg;
                score_h2[6] <= mac7_reg;
                score_h2[7] <= mac8_reg;
                score_h2[8] <= mac9_reg;
                score_h2[9] <= mac10_reg;
                score_h2[0] <= div2_reg;
            end
            6'd5: begin
                score_h2[1] <= div2_reg;
                score_h2[0] <= exp2_reg;
            end
            6'd6: begin
                score_h2[10] <= mac6_reg;
                score_h2[11] <= mac7_reg;
                score_h2[12] <= mac8_reg;
                score_h2[13] <= mac9_reg;
                score_h2[14] <= mac10_reg;
                score_h2[2] <= div2_reg;
                score_h2[1] <= exp2_reg;
            end
            6'd7: begin
                score_h2[3] <= div2_reg;
                score_h2[2] <= exp2_reg;
            end
            6'd8: begin
                score_h2[15] <= mac6_reg;
                score_h2[16] <= mac7_reg;
                score_h2[17] <= mac8_reg;
                score_h2[18] <= mac9_reg;
                score_h2[19] <= mac10_reg;
                score_h2[4] <= div2_reg;
                score_h2[3] <= exp2_reg;
            end
            6'd9: begin
                score_h2[5] <= div2_reg;
                score_h2[4] <= exp2_reg;
            end
            6'd10: begin
                score_h2[20] <= mac6_reg;
                score_h2[21] <= mac7_reg;
                score_h2[22] <= mac8_reg;
                score_h2[23] <= mac9_reg;
                score_h2[24] <= mac10_reg;
                score_h2[6] <= div2_reg;
                score_h2[5] <= exp2_reg;
            end
            6'd11: begin
                score_h2[7] <= div2_reg;
                score_h2[6] <= exp2_reg;
            end
            6'd12: begin
                score_h2[8] <= div2_reg;
                score_h2[7] <= exp2_reg;
            end
            6'd13: begin
                score_h2[9] <= div2_reg;
                score_h2[8] <= exp2_reg;
            end
            6'd14: begin
                score_h2[10] <= div2_reg;
                score_h2[9] <= exp2_reg;
            end
            6'd15: begin
                score_h2[11] <= div2_reg;
                score_h2[10] <= exp2_reg;
            end
            6'd16: begin
                score_h2[12] <= div2_reg;
                score_h2[11] <= exp2_reg;
            end
            6'd17: begin
                score_h2[13] <= div2_reg;
                score_h2[12] <= exp2_reg;
            end
            6'd18: begin
                score_h2[14] <= div2_reg;
                score_h2[13] <= exp2_reg;
            end
            6'd19: begin
                score_h2[15] <= div2_reg;
                score_h2[14] <= exp2_reg;
            end
            6'd20: begin
                score_h2[16] <= div2_reg;
                score_h2[15] <= exp2_reg;
            end
            6'd21: begin
                score_h2[17] <= div2_reg;
                score_h2[16] <= exp2_reg;
            end
            6'd22: begin
                score_h2[18] <= div2_reg;
                score_h2[17] <= exp2_reg;
            end
            6'd23: begin
                score_h2[19] <= div2_reg;
                score_h2[18] <= exp2_reg;
            end
            6'd24: begin
                score_h2[20] <= div2_reg;
                score_h2[19] <= exp2_reg;
            end
            6'd25: begin
                score_h2[21] <= div2_reg;
                score_h2[20] <= exp2_reg;
            end
            6'd26: begin
                score_h2[22] <= div2_reg;
                score_h2[21] <= exp2_reg;
            end
            6'd27: begin
                score_h2[23] <= div2_reg;
                score_h2[22] <= exp2_reg;
            end
            6'd28: begin
                score_h2[24] <= div2_reg;
                score_h2[23] <= exp2_reg;
            end
            6'd29: begin
                score_h2[24] <= exp2_reg;
                score_h2[0] <= div2_reg;
            end    
            6'd30: score_h2[1] <= div2_reg;
            6'd31: score_h2[2] <= div2_reg;
            6'd32: score_h2[3] <= div2_reg;
            6'd33: score_h2[4] <= div2_reg;
            6'd34: score_h2[5] <= div2_reg;
            6'd35: score_h2[6] <= div2_reg;
            6'd36: score_h2[7] <= div2_reg;
            6'd37: score_h2[8] <= div2_reg;
            6'd38: score_h2[9] <= div2_reg;
            6'd39: score_h2[10] <= div2_reg;
            6'd40: score_h2[11] <= div2_reg;
            6'd41: score_h2[12] <= div2_reg;
            6'd42: score_h2[13] <= div2_reg;
            6'd43: score_h2[14] <= div2_reg;
            6'd44: score_h2[15] <= div2_reg;
            6'd45: score_h2[16] <= div2_reg;
            6'd46: score_h2[17] <= div2_reg;
            6'd47: score_h2[18] <= div2_reg;
            6'd48: score_h2[19] <= div2_reg;
            6'd49: score_h2[20] <= div2_reg;
            6'd50: score_h2[21] <= div2_reg;
            6'd51: score_h2[22] <= div2_reg;
            6'd52: score_h2[23] <= div2_reg;
            6'd53: score_h2[24] <= div2_reg;
            default: score_h2 <= score_h2;
            endcase
        end
        else begin
            score_h2 <= score_h2;
        end
    end
end
//////////////////////////////////////////////////////////////////////////////////////////////////////////////

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) div1_reg <= 0;
    else div1_reg <= div1_out;
end
always @(*) begin
    if(current_state==CAL)begin
        case (cal_cnt)
            6'd3:begin
                div1_n = score_h1[0];
                div1_d = sqare_root_2;
            end
            6'd4:begin
                div1_n = score_h1[1];
                div1_d = sqare_root_2;
            end
            6'd5:begin
                div1_n = score_h1[2];
                div1_d = sqare_root_2;
            end
            6'd6:begin
                div1_n = score_h1[3];
                div1_d = sqare_root_2;
            end
            6'd7:begin
                div1_n = score_h1[4];
                div1_d = sqare_root_2;
            end
            6'd8:begin
                div1_n = score_h1[5];
                div1_d = sqare_root_2;
            end
            6'd9:begin
                div1_n = score_h1[6];
                div1_d = sqare_root_2;
            end
            6'd10:begin
                div1_n = score_h1[7];
                div1_d = sqare_root_2;
            end
            6'd11:begin
                div1_n = score_h1[8];
                div1_d = sqare_root_2;
            end
            6'd12:begin
                div1_n = score_h1[9];
                div1_d = sqare_root_2;
            end
            6'd13:begin
                div1_n = score_h1[10];
                div1_d = sqare_root_2;
            end
            6'd14:begin
                div1_n = score_h1[11];
                div1_d = sqare_root_2;
            end
            6'd15:begin
                div1_n = score_h1[12];
                div1_d = sqare_root_2;
            end
            6'd16:begin
                div1_n = score_h1[13];
                div1_d = sqare_root_2;
            end
            6'd17:begin
                div1_n = score_h1[14];
                div1_d = sqare_root_2;
            end
            6'd18:begin
                div1_n = score_h1[15];
                div1_d = sqare_root_2;
            end
            6'd19:begin
                div1_n = score_h1[16];
                div1_d = sqare_root_2;
            end
            6'd20:begin
                div1_n = score_h1[17];
                div1_d = sqare_root_2;
            end
            6'd21:begin
                div1_n = score_h1[18];
                div1_d = sqare_root_2;
            end
            6'd22:begin
                div1_n = score_h1[19];
                div1_d = sqare_root_2;
            end
            6'd23:begin
                div1_n = score_h1[20];
                div1_d = sqare_root_2;
            end
            6'd24:begin
                div1_n = score_h1[21];
                div1_d = sqare_root_2;
            end
            6'd25:begin
                div1_n = score_h1[22];
                div1_d = sqare_root_2;
            end
            6'd26:begin
                div1_n = score_h1[23];
                div1_d = sqare_root_2;
            end
            6'd27:begin
                div1_n = score_h1[24];
                div1_d = sqare_root_2;
            end
            6'd28:begin
                div1_n = score_h1[0];
                div1_d = sum0[0];
            end
            6'd29:begin
                div1_n = score_h1[1];
                div1_d = sum0[0];
            end
            6'd30:begin
                div1_n = score_h1[2];
                div1_d = sum0[0];
            end
            6'd31:begin
                div1_n = score_h1[3];
                div1_d = sum0[0];
            end
            6'd32:begin
                div1_n = score_h1[4];
                div1_d = sum0[0];
            end
            6'd33:begin
                div1_n = score_h1[5];
                div1_d = sum0[1];
            end
            6'd34:begin
                div1_n = score_h1[6];
                div1_d = sum0[1];
            end
            6'd35:begin
                div1_n = score_h1[7];
                div1_d = sum0[1];
            end
            6'd36:begin
                div1_n = score_h1[8];
                div1_d = sum0[1];
            end
            6'd37:begin
                div1_n = score_h1[9];
                div1_d = sum0[1];
            end
            6'd38:begin
                div1_n = score_h1[10];
                div1_d = sum0[2];
            end
            6'd39:begin
                div1_n = score_h1[11];
                div1_d = sum0[2];
            end
            6'd40:begin
                div1_n = score_h1[12];
                div1_d = sum0[2];
            end
            6'd41:begin
                div1_n = score_h1[13];
                div1_d = sum0[2];
            end
            6'd42:begin
                div1_n = score_h1[14];
                div1_d = sum0[2];
            end
            6'd43:begin
                div1_n = score_h1[15];
                div1_d = sum0[3];
            end
            6'd44:begin
                div1_n = score_h1[16];
                div1_d = sum0[3];
            end
            6'd45:begin
                div1_n = score_h1[17];
                div1_d = sum0[3];
            end
            6'd46:begin
                div1_n = score_h1[18];
                div1_d = sum0[3];
            end
            6'd47:begin
                div1_n = score_h1[19];
                div1_d = sum0[3];
            end
            6'd48:begin
                div1_n = score_h1[20];
                div1_d = sum0[4];
            end
            6'd49:begin
                div1_n = score_h1[21];
                div1_d = sum0[4];
            end
            6'd50:begin
                div1_n = score_h1[22];
                div1_d = sum0[4];
            end
            6'd51:begin
                div1_n = score_h1[23];
                div1_d = sum0[4];
            end
            6'd52:begin
                div1_n = score_h1[24];
                div1_d = sum0[4];
            end
            default:begin
                div1_n = 0;
                div1_d = 0;
            end
        endcase
    end
    else begin
        div1_n = 0;
        div1_d = 0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) div2_reg <= 0;
    else div2_reg <= div2_out;
end
always @(*) begin
    if(current_state==CAL)begin
        case (cal_cnt)
            6'd3:begin
                div2_n = score_h2[0];
                div2_d = sqare_root_2;
            end
            6'd4:begin
                div2_n = score_h2[1];
                div2_d = sqare_root_2;
            end
            6'd5:begin
                div2_n = score_h2[2];
                div2_d = sqare_root_2;
            end
            6'd6:begin
                div2_n = score_h2[3];
                div2_d = sqare_root_2;
            end
            6'd7:begin
                div2_n = score_h2[4];
                div2_d = sqare_root_2;
            end
            6'd8:begin
                div2_n = score_h2[5];
                div2_d = sqare_root_2;
            end
            6'd9:begin
                div2_n = score_h2[6];
                div2_d = sqare_root_2;
            end
            6'd10:begin
                div2_n = score_h2[7];
                div2_d = sqare_root_2;
            end
            6'd11:begin
                div2_n = score_h2[8];
                div2_d = sqare_root_2;
            end
            6'd12:begin
                div2_n = score_h2[9];
                div2_d = sqare_root_2;
            end
            6'd13:begin
                div2_n = score_h2[10];
                div2_d = sqare_root_2;
            end
            6'd14:begin
                div2_n = score_h2[11];
                div2_d = sqare_root_2;
            end
            6'd15:begin
                div2_n = score_h2[12];
                div2_d = sqare_root_2;
            end
            6'd16:begin
                div2_n = score_h2[13];
                div2_d = sqare_root_2;
            end
            6'd17:begin
                div2_n = score_h2[14];
                div2_d = sqare_root_2;
            end
            6'd18:begin
                div2_n = score_h2[15];
                div2_d = sqare_root_2;
            end
            6'd19:begin
                div2_n = score_h2[16];
                div2_d = sqare_root_2;
            end
            6'd20:begin
                div2_n = score_h2[17];
                div2_d = sqare_root_2;
            end
            6'd21:begin
                div2_n = score_h2[18];
                div2_d = sqare_root_2;
            end
            6'd22:begin
                div2_n = score_h2[19];
                div2_d = sqare_root_2;
            end
            6'd23:begin
                div2_n = score_h2[20];
                div2_d = sqare_root_2;
            end
            6'd24:begin
                div2_n = score_h2[21];
                div2_d = sqare_root_2;
            end
            6'd25:begin
                div2_n = score_h2[22];
                div2_d = sqare_root_2;
            end
            6'd26:begin
                div2_n = score_h2[23];
                div2_d = sqare_root_2;
            end
            6'd27:begin
                div2_n = score_h2[24];
                div2_d = sqare_root_2;
            end
            6'd28:begin
                div2_n = score_h2[0];
                div2_d = sum1[0];
            end
            6'd29:begin
                div2_n = score_h2[1];
                div2_d = sum1[0];
            end
            6'd30:begin
                div2_n = score_h2[2];
                div2_d = sum1[0];
            end
            6'd31:begin
                div2_n = score_h2[3];
                div2_d = sum1[0];
            end
            6'd32:begin
                div2_n = score_h2[4];
                div2_d = sum1[0];
            end
            6'd33:begin
                div2_n = score_h2[5];
                div2_d = sum1[1];
            end
            6'd34:begin
                div2_n = score_h2[6];
                div2_d = sum1[1];
            end
            6'd35:begin
                div2_n = score_h2[7];
                div2_d = sum1[1];
            end
            6'd36:begin
                div2_n = score_h2[8];
                div2_d = sum1[1];
            end
            6'd37:begin
                div2_n = score_h2[9];
                div2_d = sum1[1];
            end
            6'd38:begin
                div2_n = score_h2[10];
                div2_d = sum1[2];
            end
            6'd39:begin
                div2_n = score_h2[11];
                div2_d = sum1[2];
            end
            6'd40:begin
                div2_n = score_h2[12];
                div2_d = sum1[2];
            end
            6'd41:begin
                div2_n = score_h2[13];
                div2_d = sum1[2];
            end
            6'd42:begin
                div2_n = score_h2[14];
                div2_d = sum1[2];
            end
            6'd43:begin
                div2_n = score_h2[15];
                div2_d = sum1[3];
            end
            6'd44:begin
                div2_n = score_h2[16];
                div2_d = sum1[3];
            end
            6'd45:begin
                div2_n = score_h2[17];
                div2_d = sum1[3];
            end
            6'd46:begin
                div2_n = score_h2[18];
                div2_d = sum1[3];
            end
            6'd47:begin
                div2_n = score_h2[19];
                div2_d = sum1[3];
            end
            6'd48:begin
                div2_n = score_h2[20];
                div2_d = sum1[4];
            end
            6'd49:begin
                div2_n = score_h2[21];
                div2_d = sum1[4];
            end
            6'd50:begin
                div2_n = score_h2[22];
                div2_d = sum1[4];
            end
            6'd51:begin
                div2_n = score_h2[23];
                div2_d = sum1[4];
            end
            6'd52:begin
                div2_n = score_h2[24];
                div2_d = sum1[4];
            end
            default:begin
                div2_n = 0;
                div2_d = 0;
            end
        endcase
    end
    else begin
        div2_n = 0;
        div2_d = 0;
    end
end
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) exp1_reg <= 0;
    else exp1_reg <= exp1_out;
end
always @(*) begin
    if(current_state==CAL)begin
        case (cal_cnt)
            // 6'd3:  
            6'd4:  exp1_in = div1_reg;
            6'd5:  exp1_in = div1_reg;
            6'd6:  exp1_in = div1_reg;
            6'd7:  exp1_in = div1_reg;
            6'd8:  exp1_in = div1_reg;
            6'd9:  exp1_in = div1_reg;
            6'd10: exp1_in = div1_reg;
            6'd11: exp1_in = div1_reg;
            6'd12: exp1_in = div1_reg;
            6'd13: exp1_in = div1_reg;
            6'd14: exp1_in = div1_reg;
            6'd15: exp1_in = div1_reg;
            6'd16: exp1_in = div1_reg;
            6'd17: exp1_in = div1_reg;
            6'd18: exp1_in = div1_reg;
            6'd19: exp1_in = div1_reg;
            6'd20: exp1_in = div1_reg;
            6'd21: exp1_in = div1_reg;
            6'd22: exp1_in = div1_reg;
            6'd23: exp1_in = div1_reg;
            6'd24: exp1_in = div1_reg;
            6'd25: exp1_in = div1_reg;
            6'd26: exp1_in = div1_reg;
            6'd27: exp1_in = div1_reg;
            6'd28: exp1_in = div1_reg;
            default:exp1_in = 0;
        endcase
    end
    else begin
        exp1_in = 0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) exp2_reg <= 0;
    else exp2_reg <= exp2_out;
end
always @(*) begin
    if(current_state==CAL)begin
        case (cal_cnt)
            // 6'd3:  
            6'd4:  exp2_in = div2_reg;
            6'd5:  exp2_in = div2_reg;
            6'd6:  exp2_in = div2_reg;
            6'd7:  exp2_in = div2_reg;
            6'd8:  exp2_in = div2_reg;
            6'd9:  exp2_in = div2_reg;
            6'd10: exp2_in = div2_reg;
            6'd11: exp2_in = div2_reg;
            6'd12: exp2_in = div2_reg;
            6'd13: exp2_in = div2_reg;
            6'd14: exp2_in = div2_reg;
            6'd15: exp2_in = div2_reg;
            6'd16: exp2_in = div2_reg;
            6'd17: exp2_in = div2_reg;
            6'd18: exp2_in = div2_reg;
            6'd19: exp2_in = div2_reg;
            6'd20: exp2_in = div2_reg;
            6'd21: exp2_in = div2_reg;
            6'd22: exp2_in = div2_reg;
            6'd23: exp2_in = div2_reg;
            6'd24: exp2_in = div2_reg;
            6'd25: exp2_in = div2_reg;
            6'd26: exp2_in = div2_reg;
            6'd27: exp2_in = div2_reg;
            6'd28: exp2_in = div2_reg;
            default:exp2_in = 0;
        endcase
    end
    else begin
        exp2_in = 0;
    end
end
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) add1_reg <= 0;
    else add1_reg <= add1_out; 
end
always @(*) begin
    if(current_state==CAL)begin
        case (cal_cnt)
            6'd7:begin
                add1_a = score_h1[0];
                add1_b = score_h1[1];
            end
            6'd8:begin
                add1_a = score_h1[2];
                add1_b = add1_reg;
            end
            6'd9:begin
                add1_a = score_h1[3];
                add1_b = add1_reg;
            end
            6'd10:begin
                add1_a = score_h1[4];
                add1_b = add1_reg;
            end
            6'd12:begin
                add1_a = score_h1[5];
                add1_b = score_h1[6];
            end
            6'd13:begin
                add1_a = score_h1[7];
                add1_b = add1_reg;
            end
            6'd14:begin
                add1_a = score_h1[8];
                add1_b = add1_reg;
            end
            6'd15:begin
                add1_a = score_h1[9];
                add1_b = add1_reg;
            end
            6'd17:begin
                add1_a = score_h1[10];
                add1_b = score_h1[11];
            end
            6'd18:begin
                add1_a = score_h1[12];
                add1_b = add1_reg;
            end
            6'd19:begin
                add1_a = score_h1[13];
                add1_b = add1_reg;
            end
            6'd20:begin
                add1_a = score_h1[14];
                add1_b = add1_reg;
            end
            6'd22:begin
                add1_a = score_h1[15];
                add1_b = score_h1[16];
            end
            6'd23:begin
                add1_a = score_h1[17];
                add1_b = add1_reg;
            end
            6'd24:begin
                add1_a = score_h1[18];
                add1_b = add1_reg;
            end
            6'd25:begin
                add1_a = score_h1[19];
                add1_b = add1_reg;
            end
            6'd27:begin
                add1_a = score_h1[20];
                add1_b = score_h1[21];
            end
            6'd28:begin
                add1_a = score_h1[22];
                add1_b = add1_reg;
            end
            6'd29:begin
                add1_a = score_h1[23];
                add1_b = add1_reg;
            end
            6'd30:begin
                add1_a = score_h1[24];
                add1_b = add1_reg;
            end
            default:begin
                add1_a = 0;
                add1_b = 0;
            end
        endcase
    end
    else begin
        add1_a = 0;
        add1_b = 0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) add2_reg <= 0;
    else add2_reg <= add2_out; 
end
always @(*) begin
    if(current_state==CAL)begin
        case (cal_cnt)
            6'd7:begin
                add2_a = score_h2[0];
                add2_b = score_h2[1];
            end
            6'd8:begin
                add2_a = score_h2[2];
                add2_b = add2_reg;
            end
            6'd9:begin
                add2_a = score_h2[3];
                add2_b = add2_reg;
            end
            6'd10:begin
                add2_a = score_h2[4];
                add2_b = add2_reg;
            end
            6'd12:begin
                add2_a = score_h2[5];
                add2_b = score_h2[6];
            end
            6'd13:begin
                add2_a = score_h2[7];
                add2_b = add2_reg;
            end
            6'd14:begin
                add2_a = score_h2[8];
                add2_b = add2_reg;
            end
            6'd15:begin
                add2_a = score_h2[9];
                add2_b = add2_reg;
            end
            6'd17:begin
                add2_a = score_h2[10];
                add2_b = score_h2[11];
            end
            6'd18:begin
                add2_a = score_h2[12];
                add2_b = add2_reg;
            end
            6'd19:begin
                add2_a = score_h2[13];
                add2_b = add2_reg;
            end
            6'd20:begin
                add2_a = score_h2[14];
                add2_b = add2_reg;
            end
            6'd22:begin
                add2_a = score_h2[15];
                add2_b = score_h2[16];
            end
            6'd23:begin
                add2_a = score_h2[17];
                add2_b = add2_reg;
            end
            6'd24:begin
                add2_a = score_h2[18];
                add2_b = add2_reg;
            end
            6'd25:begin
                add2_a = score_h2[19];
                add2_b = add2_reg;
            end
            6'd27:begin
                add2_a = score_h2[20];
                add2_b = score_h2[21];
            end
            6'd28:begin
                add2_a = score_h2[22];
                add2_b = add2_reg;
            end
            6'd29:begin
                add2_a = score_h2[23];
                add2_b = add2_reg;
            end
            6'd30:begin
                add2_a = score_h2[24];
                add2_b = add2_reg;
            end
            default:begin
                add2_a = 0;
                add2_b = 0;
            end
        endcase
    end
    else begin
        add2_a = 0;
        add2_b = 0;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<5; i=i+1) begin
            sum0[i] <= 0;
        end
    end
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
                6'd11: sum0[0] <= add1_reg;
                6'd16: sum0[1] <= add1_reg;
                6'd21: sum0[2] <= add1_reg;
                6'd26: sum0[3] <= add1_reg;
                6'd31: sum0[4] <= add1_reg;
            endcase
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<5; i=i+1) begin
            sum1[i] <= 0;
        end
    end
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
                6'd11: sum1[0] <= add2_reg;
                6'd16: sum1[1] <= add2_reg;
                6'd21: sum1[2] <= add2_reg;
                6'd26: sum1[3] <= add2_reg;
                6'd31: sum1[4] <= add2_reg;
            endcase
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<20; i=i+1) begin
            head_merge[i] <= 0;
        end
    end
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
                6'd48:begin
                    head_merge[0] <= mac1_reg;
                    head_merge[1] <= mac2_reg;
                    head_merge[4] <= mac3_reg;
                    head_merge[5] <= mac4_reg;
                    head_merge[8] <= mac5_reg;
                    head_merge[2] <= mac6_reg;
                    head_merge[3] <= mac7_reg;
                    head_merge[6] <= mac8_reg;
                    head_merge[7] <= mac9_reg;
                    head_merge[10] <= mac10_reg;
                end
                6'd53:begin
                    head_merge[9] <= mac1_reg;
                    head_merge[12] <= mac2_reg;
                    head_merge[13] <= mac3_reg;
                    head_merge[11] <= mac6_reg;
                    head_merge[14] <= mac7_reg;
                    head_merge[15] <= mac8_reg;
                end
                6'd54:begin
                    head_merge[16] <= mac4_reg;
                    head_merge[17] <= mac5_reg;
                    head_merge[18] <= mac9_reg;
                    head_merge[19] <= mac10_reg;
                end
            endcase
        end
        else begin
            head_merge <= head_merge;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for (i=0; i<20; i=i+1) begin
            final_res[i] <= 0;
        end
    end
    else begin
        if(current_state==CAL)begin
            case (cal_cnt)
                6'd57:begin
                    final_res[0] <= mac1_reg;
                    final_res[4] <= mac2_reg;
                    final_res[8] <= mac3_reg;
                    final_res[1] <= mac6_reg;
                    final_res[5] <= mac7_reg;
                    final_res[9] <= mac8_reg;
                end
                6'd58:begin
                    final_res[12] <= mac4_reg;
                    final_res[16] <= mac5_reg;
                    final_res[13] <= mac9_reg;
                    final_res[17] <= mac10_reg;
                end
                6'd61:begin
                    final_res[2] <= mac1_reg;
                    final_res[6] <= mac2_reg;
                    final_res[10] <= mac3_reg;
                    final_res[3] <= mac6_reg;
                    final_res[7] <= mac7_reg;
                    final_res[11] <= mac8_reg;
                end
                6'd62:begin
                    final_res[14] <= mac4_reg;
                    final_res[18] <= mac5_reg;
                    final_res[15] <= mac9_reg;
                    final_res[19] <= mac10_reg;
                end
            endcase
        end
        else begin
            final_res <= final_res;
        end
    end
end
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//output
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_cnt <= 0;
    else begin
        if (current_state==IDLE) out_cnt <= 0;
        else if (current_state==OUT) out_cnt <= out_cnt + 1;
        else out_cnt <= out_cnt;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_valid <= 0;
    else if(current_state==OUT) out_valid <= 1;
    else out_valid <= 0;
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out <= 0;
    else  begin
        if(current_state==OUT) out <= final_res[out_cnt];
        else out <= 0;
    end
end
endmodule
