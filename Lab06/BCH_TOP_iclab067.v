//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//    (C) Copyright System Integration and Silicon Implementation Laboratory
//    All Right Reserved
//		Date		: 2025
//		Version		: v1.0
//   	File Name   : BCH_TOP.v
//   	Module Name : BCH_TOP
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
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


`include "Division_IP.v"


module BCH_TOP(
    // Input signals
    clk,
	rst_n,
	in_valid,
    in_syndrome, 
    // Output signals
    out_valid, 
	out_location
);

// ===============================================================
// Input & Output Declaration
// ===============================================================
input clk, rst_n, in_valid;
input [3:0] in_syndrome;

output reg out_valid;
output reg [3:0] out_location;

// ===============================================================
// Reg & Wire Declaration
// ===============================================================
typedef enum logic [2:0] {IDLE, IN_SYN, EUCLID, CHIEN, OUT} state_s;
state_s ns, cs;
// parameter IDLE = 3'd0;
// parameter IN_SYN = 3'd1;
// parameter EUCLID = 3'd2;
// parameter CHIEN = 3'd3;
// parameter OUT = 3'd4;
// reg [2:0] cs, ns;
reg [2:0] syn_cnt;
reg [3:0] chien_idx;
reg [1:0] out_cnt;
reg [7:0] euc_cnt; 
reg euclid_done;
reg [3:0] syndrome [0:5];
reg [3:0] sigma_pre1 [3:0];
reg [3:0] sigma_pre2 [3:0];
reg [3:0] sigma_curr [3:0];
reg [3:0] omega_pre1 [6:0];
reg [3:0] omega_pre2 [6:0];
reg [3:0] omega_curr [6:0];
reg [27:0] top_dividend, top_divisor, top_quotient; 
// reg [27:0] top_quotient_reg;
integer i;
wire [3:0] exp2poly[0:15];
wire [3:0] poly2exp[0:15];
wire [3:0] out00, out01, out02, out03, out04, out05, out06, out10, out11, out12, out13, out14, out15, out20, out21, out22, out23, out24, out30, out31, out32, out33, out40, out41, out42, out50, out51, out60;
reg [3:0] poly_00, poly_01, poly_02, poly_03, poly_04, poly_05, poly_06, poly_10, poly_11, poly_12, poly_13, poly_14, poly_15, poly_20, poly_21, poly_22, poly_23, poly_24, poly_30, poly_31, poly_32, poly_33, poly_40, poly_41, poly_42, poly_50, poly_51, poly_60;
reg [3:0] poly_omega_pre2[0:6];
reg [3:0] temp_omega[0:6];
wire [3:0] out00_s, out01_s, out02_s, out03_s, out10_s, out11_s, out12_s, out20_s, out21_s, out30_s;
reg [3:0] poly_00_s, poly_01_s, poly_02_s, poly_03_s, poly_10_s, poly_11_s, poly_12_s, poly_20_s, poly_21_s, poly_30_s;
reg [3:0] poly_sigma_pre2[0:3];
reg [3:0] temp_sigma[0:3];
reg [3:0] error_location[0:2];
wire [3:0] coeff_1;
wire [4:0] coeff_2;
wire [5:0] coeff_3;
reg [3:0] mul_result[0:3];
reg [3:0] poly_r0, poly_r1, poly_r2, poly_r3;
reg [3:0] sum_all;
reg [1:0] error_cnt;
wire [3:0] error;
///////////////////////////////////////////////////////////////////////
//Finite state Machine
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cs <= IDLE;
    else cs <= ns;
end
always @(*) begin
    case (cs)
        IDLE:begin
            if(in_valid) ns = IN_SYN;
            else ns = IDLE;
        end
        IN_SYN:begin
            if (syn_cnt==6) ns = EUCLID;
            else ns = IN_SYN;
        end
        EUCLID:begin
            if(euclid_done) ns = CHIEN;
            else ns = EUCLID;
        end
        CHIEN:begin
            if(chien_idx==14) ns = OUT;
            else ns = CHIEN;
        end
        OUT:begin
            if(out_cnt==2) ns = IDLE;
            else ns = OUT;
        end
        default: ns = cs;
    endcase
end
///////////////////////////////////////////////////////////////////////////////////////////////////////
/*input syndrome*/
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) syn_cnt <= 0;
    else begin
        if(ns == IDLE) syn_cnt <= 0;
        else if (in_valid) syn_cnt <= syn_cnt + 1;
        else syn_cnt <= 0;
    end
end
always @(posedge  clk or negedge rst_n) begin
    if(!rst_n) 
        for (i=0; i<6; i=i+1) 
            syndrome[i] <= 4'd15;
    else begin
        if (cs==IDLE) begin
            for (i=0; i<6; i=i+1) 
                syndrome[i] <= 4'd15;
        end
        if(in_valid) syndrome[syn_cnt] <= in_syndrome;
        else syndrome <= syndrome;
    end
end
///////////////////////////////////////////////////////////////////////////////////////////////////////
/*euclid algorithm*/
// convert LUT
assign exp2poly[0] = 4'd1;
assign exp2poly[1] = 4'd2;
assign exp2poly[2] = 4'd4;
assign exp2poly[3] = 4'd8;
assign exp2poly[4] = 4'd3;
assign exp2poly[5] = 4'd6;
assign exp2poly[6] = 4'd12;
assign exp2poly[7] = 4'd11;
assign exp2poly[8] = 4'd5;
assign exp2poly[9] = 4'd10;
assign exp2poly[10] = 4'd7;
assign exp2poly[11] = 4'd14;
assign exp2poly[12] = 4'd15;
assign exp2poly[13] = 4'd13;
assign exp2poly[14] = 4'd9;
assign exp2poly[15] = 4'd0;

assign poly2exp[0] = 4'd15;
assign poly2exp[1] = 4'd0;
assign poly2exp[2] = 4'd1;
assign poly2exp[3] = 4'd4;
assign poly2exp[4] = 4'd2;
assign poly2exp[5] = 4'd8;
assign poly2exp[6] = 4'd5;
assign poly2exp[7] = 4'd10;
assign poly2exp[8] = 4'd3;
assign poly2exp[9] = 4'd14;
assign poly2exp[10] = 4'd9;
assign poly2exp[11] = 4'd7;
assign poly2exp[12] = 4'd6;
assign poly2exp[13] = 4'd13;
assign poly2exp[14] = 4'd11;
assign poly2exp[15] = 4'd12;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) euc_cnt <= 0;
    else begin
        case (cs)
            IDLE: euc_cnt <= 0;
            EUCLID:euc_cnt <= euc_cnt + 1;
            default: euc_cnt <= 0;
        endcase
    end
end

always @(posedge clk) begin
    case (cs)
        IDLE: begin
            for (i=0; i<4; i=i+1) begin
                sigma_curr[i] <= 4'd15;
            end
        end
        EUCLID:begin
            if(euc_cnt>=2 && !euclid_done)begin
                for (i=0; i<4; i=i+1) begin
                    sigma_curr[i] <= poly2exp[temp_sigma[i]];
                end
            end
            else begin
                sigma_curr <= sigma_curr;
            end
        end
        default: sigma_curr <= sigma_curr;
    endcase
end

always @(posedge clk) begin
    case (cs)
        IDLE: begin
            for (i=0; i<4; i=i+1) begin
                sigma_pre1[i] <= 4'd15;
            end
        end
        IN_SYN:begin
            if(ns==EUCLID && cs==IN_SYN)begin
                for (i=1; i<4; i=i+1) begin
                    sigma_pre1[i] <= 4'd15;
                end
                sigma_pre1[0] <= 4'd0;  //sigma0 = 1(constant)
            end
        end
        EUCLID:begin
            if(euc_cnt>=2)begin
                for (i=0; i<4; i=i+1) begin
                    sigma_pre1[i] <= poly2exp[temp_sigma[i]];
                end
            end
            else begin
                sigma_pre1 <= sigma_pre1;
            end
        end
        default: sigma_pre1 <= sigma_pre1;
    endcase
end

always @(posedge clk) begin
    case (cs)
        IDLE: begin
            for (i=0; i<4; i=i+1) begin
                sigma_pre2[i] <= 4'd15; //sigma-1 = 0
            end
        end
        EUCLID:begin
            if(euc_cnt>=2)begin
                for (i=0; i<4; i=i+1) begin
                    sigma_pre2[i] <= sigma_pre1[i];
                end
            end
            else begin
                sigma_pre2 <= sigma_pre2;
            end
        end
        default: sigma_pre2 <= sigma_pre2;
    endcase
end

always @(posedge clk) begin
    case (cs)
        IDLE: begin
            for (i=0; i<7; i=i+1) begin
                omega_curr[i] <= 4'd15;
            end
        end
        EUCLID:begin
            if(euc_cnt>=2 && !euclid_done)begin
                for (i=0; i<7; i=i+1) begin
                    omega_curr[i] <= poly2exp[temp_omega[i]];
                end
            end
            else begin
                omega_curr <= omega_curr;
            end
        end
        default: omega_curr <= omega_curr;
    endcase
end

always @(posedge clk) begin
    case (cs)
        IDLE: begin
            for (i=0; i<7; i=i+1) begin
                omega_pre1[i] <= 4'd15;
            end
        end
        IN_SYN:begin
            if(ns==EUCLID && cs==IN_SYN)begin
                for (i=0; i<6; i=i+1) begin
                    omega_pre1[i] <= syndrome[i];
                end
                omega_pre1[6] <= 4'd15;
            end
        end
        EUCLID:begin
            if(euc_cnt>=2)begin
                for (i=0; i<7; i=i+1) begin
                    omega_pre1[i] <= poly2exp[temp_omega[i]];
                end
            end
            else begin
                omega_pre1 <= omega_pre1;
            end
        end
        default: omega_pre1 <= omega_pre1;
    endcase
end
always @(posedge clk) begin
    case (cs)
        IDLE:begin
            for (i=0; i<7; i=i+1) begin
                omega_pre2[i] <= 4'd15;
            end
        end
        IN_SYN:begin
            if(ns==EUCLID && cs==IN_SYN)begin
                for (i=0; i<6; i=i+1) 
                    omega_pre2[i] <= 4'd15; 
                omega_pre2[6] <= 4'd0;
            end
        end
        EUCLID: begin
            if(euc_cnt>=2)begin
                for (i=0; i<7; i=i+1) begin
                    omega_pre2[i] <= omega_pre1[i];
                end
            end
            else begin
                omega_pre2 <= omega_pre2;
            end
        end
        default: omega_pre2 <= omega_pre2;
    endcase
end

always @(*) begin
    case (cs)
        IDLE: top_dividend = 'd0;
        EUCLID:begin
            top_dividend = {omega_pre2[6], 
                            omega_pre2[5], 
                            omega_pre2[4], 
                            omega_pre2[3], 
                            omega_pre2[2], 
                            omega_pre2[1], 
                            omega_pre2[0]};
        end
        default: top_dividend = 'd0;
    endcase
end


always @(*) begin
    case (cs)
        IDLE: top_divisor = 'd0;
        EUCLID:begin
            top_divisor = {omega_pre1[6], 
                            omega_pre1[5], 
                            omega_pre1[4], 
                            omega_pre1[3], 
                            omega_pre1[2], 
                            omega_pre1[1], 
                            omega_pre1[0]};
        end
        default: top_divisor = 'd0;
    endcase
end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) top_quotient_reg <= {4'd15, 4'd15, 4'd15, 4'd15, 4'd15, 4'd15, 4'd15};
//     else begin
//         top_quotient_reg <= top_quotient;
//     end
// end

//////////////////////////////////////////////////////////////////////////////////////////////
//cal each term current omega
//omega6
GF_MUL MUL0n6 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[6]), .mul_out(out06));
GF_MUL MUL1n5 (.mul_in1(top_quotient[7:4]),   .mul_in2(omega_pre1[5]), .mul_out(out15));
GF_MUL MUL2n4 (.mul_in1(top_quotient[11:8]),  .mul_in2(omega_pre1[4]), .mul_out(out24));
GF_MUL MUL3n3 (.mul_in1(top_quotient[15:12]), .mul_in2(omega_pre1[3]), .mul_out(out33));
GF_MUL MUL4n2 (.mul_in1(top_quotient[19:16]), .mul_in2(omega_pre1[2]), .mul_out(out42));
GF_MUL MUL5n1 (.mul_in1(top_quotient[23:20]), .mul_in2(omega_pre1[1]), .mul_out(out51));
GF_MUL MUL6n0 (.mul_in1(top_quotient[27:24]), .mul_in2(omega_pre1[0]), .mul_out(out60));
always @(*) begin
    poly_06 = exp2poly[out06];
    poly_15 = exp2poly[out15];
    poly_24 = exp2poly[out24];
    poly_33 = exp2poly[out33];
    poly_42 = exp2poly[out42];
    poly_51 = exp2poly[out51];
    poly_60 = exp2poly[out60];
    poly_omega_pre2[6] = exp2poly[omega_pre2[6]];
end
always @(*) begin
    temp_omega[6] = poly_06 ^ poly_15 ^ poly_24 ^ poly_33 ^ poly_42 ^ poly_51 ^ poly_60 ^ poly_omega_pre2[6]; 
end
//omega5
GF_MUL MUL0n5 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[5]), .mul_out(out05));
GF_MUL MUL1n4 (.mul_in1(top_quotient[7:4]),   .mul_in2(omega_pre1[4]), .mul_out(out14));
GF_MUL MUL2n3 (.mul_in1(top_quotient[11:8]),  .mul_in2(omega_pre1[3]), .mul_out(out23));
GF_MUL MUL3n2 (.mul_in1(top_quotient[15:12]), .mul_in2(omega_pre1[2]), .mul_out(out32));
GF_MUL MUL4n1 (.mul_in1(top_quotient[19:16]), .mul_in2(omega_pre1[1]), .mul_out(out41));
GF_MUL MUL5n0 (.mul_in1(top_quotient[23:20]), .mul_in2(omega_pre1[0]), .mul_out(out50));
always @(*) begin
    poly_05 = exp2poly[out05];
    poly_14 = exp2poly[out14];
    poly_23 = exp2poly[out23];
    poly_32 = exp2poly[out32];
    poly_41 = exp2poly[out41];
    poly_50 = exp2poly[out50];
    poly_omega_pre2[5] = exp2poly[omega_pre2[5]];
end
always @(*) begin
    temp_omega[5] = poly_05 ^ poly_14 ^ poly_23 ^ poly_32 ^ poly_41 ^ poly_50 ^ poly_omega_pre2[5]; 
end
//omega4
GF_MUL MUL0n4 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[4]), .mul_out(out04));
GF_MUL MUL1n3 (.mul_in1(top_quotient[7:4]),   .mul_in2(omega_pre1[3]), .mul_out(out13));
GF_MUL MUL2n2 (.mul_in1(top_quotient[11:8]),  .mul_in2(omega_pre1[2]), .mul_out(out22));
GF_MUL MUL3n1 (.mul_in1(top_quotient[15:12]), .mul_in2(omega_pre1[1]), .mul_out(out31));
GF_MUL MUL4n0 (.mul_in1(top_quotient[19:16]), .mul_in2(omega_pre1[0]), .mul_out(out40));
always @(*) begin
    poly_04 = exp2poly[out04];
    poly_13 = exp2poly[out13];
    poly_22 = exp2poly[out22];
    poly_31 = exp2poly[out31];
    poly_40 = exp2poly[out40];
    poly_omega_pre2[4] = exp2poly[omega_pre2[4]];
end
always @(*) begin
    temp_omega[4] = poly_04 ^ poly_13 ^ poly_22 ^ poly_31 ^ poly_40 ^ poly_omega_pre2[4]; 
end
//omega3
GF_MUL MUL0n3 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[3]), .mul_out(out03));
GF_MUL MUL1n2 (.mul_in1(top_quotient[7:4]),   .mul_in2(omega_pre1[2]), .mul_out(out12));
GF_MUL MUL2n1 (.mul_in1(top_quotient[11:8]),  .mul_in2(omega_pre1[1]), .mul_out(out21));
GF_MUL MUL3n0 (.mul_in1(top_quotient[15:12]), .mul_in2(omega_pre1[0]), .mul_out(out30));
always @(*) begin
    poly_03 = exp2poly[out03];
    poly_12 = exp2poly[out12];
    poly_21 = exp2poly[out21];
    poly_30 = exp2poly[out30];
    poly_omega_pre2[3] = exp2poly[omega_pre2[3]];
end
always @(*) begin
    temp_omega[3] = poly_03 ^ poly_12 ^ poly_21 ^ poly_30 ^ poly_omega_pre2[3]; 
end
//omega2
GF_MUL MUL0n2 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[2]), .mul_out(out02));
GF_MUL MUL1n1 (.mul_in1(top_quotient[7:4]),   .mul_in2(omega_pre1[1]), .mul_out(out11));
GF_MUL MUL2n0 (.mul_in1(top_quotient[11:8]),  .mul_in2(omega_pre1[0]), .mul_out(out20));
always @(*) begin
    poly_02 = exp2poly[out02];
    poly_11 = exp2poly[out11];
    poly_20 = exp2poly[out20];
    poly_omega_pre2[2] = exp2poly[omega_pre2[2]];
end
always @(*) begin
    temp_omega[2] = poly_02 ^ poly_11 ^ poly_20 ^ poly_omega_pre2[2]; 
end
//omega1
GF_MUL MUL0n1 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[1]), .mul_out(out01));
GF_MUL MUL1n0 (.mul_in1(top_quotient[7:4]),   .mul_in2(omega_pre1[0]), .mul_out(out10));
always @(*) begin
    poly_01 = exp2poly[out01];
    poly_10 = exp2poly[out10];
    poly_omega_pre2[1] = exp2poly[omega_pre2[1]];
end
always @(*) begin
    temp_omega[1] = poly_01 ^ poly_10 ^ poly_omega_pre2[1]; 
end
//omega0
GF_MUL MUL0n0 (.mul_in1(top_quotient[3:0]),   .mul_in2(omega_pre1[0]), .mul_out(out00));
always @(*) begin
    poly_00 = exp2poly[out00];
    poly_omega_pre2[0] = exp2poly[omega_pre2[0]];
end
always @(*) begin
    temp_omega[0] = poly_00 ^ poly_omega_pre2[0]; 
end
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//cal each term of current sigma
//sigma3
GF_MUL MUL0n3_s (.mul_in1(top_quotient[3:0]),   .mul_in2(sigma_pre1[3]), .mul_out(out03_s));
GF_MUL MUL1n2_s (.mul_in1(top_quotient[7:4]),   .mul_in2(sigma_pre1[2]), .mul_out(out12_s));
GF_MUL MUL2n1_s (.mul_in1(top_quotient[11:8]),  .mul_in2(sigma_pre1[1]), .mul_out(out21_s));
GF_MUL MUL3n0_s (.mul_in1(top_quotient[15:12]), .mul_in2(sigma_pre1[0]), .mul_out(out30_s));
always @(*) begin
    poly_03_s = exp2poly[out03_s];
    poly_12_s = exp2poly[out12_s];
    poly_21_s = exp2poly[out21_s];
    poly_30_s = exp2poly[out30_s];
    poly_sigma_pre2[3] = exp2poly[sigma_pre2[3]];
end
always @(*) begin
    temp_sigma[3] = poly_03_s ^ poly_12_s ^ poly_21_s ^ poly_30_s ^ poly_sigma_pre2[3]; 
end
//sigma2
GF_MUL MUL0n2_s (.mul_in1(top_quotient[3:0]),   .mul_in2(sigma_pre1[2]), .mul_out(out02_s));
GF_MUL MUL1n1_s (.mul_in1(top_quotient[7:4]),   .mul_in2(sigma_pre1[1]), .mul_out(out11_s));
GF_MUL MUL2n0_s (.mul_in1(top_quotient[11:8]),  .mul_in2(sigma_pre1[0]), .mul_out(out20_s));
always @(*) begin
    poly_02_s = exp2poly[out02_s];
    poly_11_s = exp2poly[out11_s];
    poly_20_s = exp2poly[out20_s];
    poly_sigma_pre2[2] = exp2poly[sigma_pre2[2]];
end
always @(*) begin
    temp_sigma[2] = poly_02_s ^ poly_11_s ^ poly_20_s ^ poly_sigma_pre2[2]; 
end
//sigma1
GF_MUL MUL0n1_s (.mul_in1(top_quotient[3:0]),   .mul_in2(sigma_pre1[1]), .mul_out(out01_s));
GF_MUL MUL1n0_s (.mul_in1(top_quotient[7:4]),   .mul_in2(sigma_pre1[0]), .mul_out(out10_s));
always @(*) begin
    poly_01_s = exp2poly[out01_s];
    poly_10_s = exp2poly[out10_s];
    poly_sigma_pre2[1] = exp2poly[sigma_pre2[1]];
end
always @(*) begin
    temp_sigma[1] = poly_01_s ^ poly_10_s ^ poly_sigma_pre2[1]; 
end
//sigma0
GF_MUL MUL0n0_s (.mul_in1(top_quotient[3:0]),   .mul_in2(sigma_pre1[0]), .mul_out(out00_s));
always @(*) begin
    poly_00_s = exp2poly[out00_s];
    poly_sigma_pre2[0] = exp2poly[sigma_pre2[0]];
end
always @(*) begin
    temp_sigma[0] = poly_00_s ^ poly_sigma_pre2[0]; 
end
///////////////////////////////////////////////////////////////////////////////////////////////////////////
//check degree
always @(*) begin
    if(cs==EUCLID && euc_cnt>2) begin
        if(omega_curr[6]==4'd15 && omega_curr[5]==4'd15 && omega_curr[4]==4'd15 && omega_curr[3]==4'd15) euclid_done = 1;
        else euclid_done = 0;
    end
    else begin
        euclid_done = 0;
    end
end
//////////////////////////////////////////////////////////////////////////////////////////////////////////
/*chien's search*/
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) chien_idx <= 4'd0;
    else begin
        if(cs==CHIEN)begin
            if(chien_idx<14)begin
                chien_idx <= chien_idx + 1;
            end
            else begin
                chien_idx <= 0;
            end
        end
    end
end
assign coeff_3 = (((15 - chien_idx) << 2) - (15 - chien_idx));
assign coeff_2 = (15 - chien_idx) << 1;
assign coeff_1 = 15 - chien_idx;
always @(*) begin
    mul_result[0] = sigma_curr[0];
end
always @(*) begin
    if(sigma_curr[1] == 4'd15) mul_result[1] = 4'd15;
    else begin
        if((sigma_curr[1] + coeff_1) >= 15)begin
            mul_result[1] = sigma_curr[1] + coeff_1 - 15;
        end
        else begin
            mul_result[1] = sigma_curr[1] + coeff_1;
        end 
    end
end
always @(*) begin
    if(sigma_curr[2] == 4'd15) mul_result[2] = 4'd15;
    else begin
        if((sigma_curr[2] + coeff_2) >= 30)begin
            mul_result[2] = sigma_curr[2] + coeff_2 - 30;
        end
        else if ((sigma_curr[2] + coeff_2) >= 15) begin
            mul_result[2] = sigma_curr[2] + coeff_2 - 15;
        end
        else begin
            mul_result[2] = sigma_curr[2] + coeff_2;
        end 
    end
end
always @(*) begin
    if(sigma_curr[3] == 4'd15) mul_result[3] = 4'd15;
    else begin
        if((sigma_curr[3] + coeff_3) >= 45)begin
            mul_result[3] = sigma_curr[3] + coeff_3 - 45;
        end
        else if ((sigma_curr[3] + coeff_3) >= 30) begin
            mul_result[3] = sigma_curr[3] + coeff_3 - 30;
        end
        else if ((sigma_curr[3] + coeff_3) >= 15) begin
            mul_result[3] = sigma_curr[3] + coeff_3 - 15;
        end
        else begin
            mul_result[3] = sigma_curr[3] + coeff_3;
        end 
    end
end
always @(*) begin
    poly_r0 = exp2poly[mul_result[0]];
    poly_r1 = exp2poly[mul_result[1]];
    poly_r2 = exp2poly[mul_result[2]];
    poly_r3 = exp2poly[mul_result[3]];
    sum_all = poly_r0 ^ poly_r1 ^ poly_r2 ^ poly_r3; 
end 
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) error_cnt <= 0;
    else begin
        case (cs)
            CHIEN: begin
                if(sum_all == 4'd0)begin
                    error_cnt <= error_cnt + 1;
                end
                else begin
                    error_cnt <= error_cnt;
                end
            end 
            default: error_cnt <= 0;
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        error_location[0] <= 4'd15;
        error_location[1] <= 4'd15;
        error_location[2] <= 4'd15;
    end
    else begin
        if(error != 4'd15)begin
            error_location[error_cnt] <= error;
        end
        else begin
            error_location <= error_location;
        end
    end
end
assign  error = (cs==CHIEN && sum_all==4'd0) ? chien_idx : 4'd15;
//connect with soft ip
Division_IP #(.IP_WIDTH(3'd7)) I_DIV_IP(.IN_Dividend(top_dividend), .IN_Divisor(top_divisor), .OUT_Quotient(top_quotient));
///////////////////////////////////////////////////////////////////////////////////////////////////////
/*output phase*/
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_cnt <= 0;
    else begin
        if (cs==IDLE) out_cnt <= 0;
        else if (cs==OUT) out_cnt <= out_cnt + 1;
        else out_cnt <= out_cnt;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_valid <= 0;
    else if(cs==OUT) out_valid <= 1;
    else out_valid <= 0;
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_location <= 0;
    else  begin
        if(cs == OUT) out_location <= error_location[out_cnt];
        else out_location <= 0;
    end
end

endmodule


module GF_MUL(
    input [3:0] mul_in1, mul_in2,
    output [3:0] mul_out
);
    reg [4:0] mul_out_reg;
    always @(*) begin
        if(mul_in1==4'd15 || mul_in2==4'd15)begin
            mul_out_reg = 5'd15;
        end
        else if (mul_in1 + mul_in2 >= 5'd15) begin
            mul_out_reg = mul_in1 + mul_in2 - 5'd15;
        end
        else begin
            mul_out_reg = mul_in1 + mul_in2;
        end
    end
    assign mul_out = mul_out_reg[3:0];
endmodule