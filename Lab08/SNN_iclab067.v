// synopsys translate_off
`ifdef RTL
	`include "GATED_OR.v"
`else
	`include "Netlist/GATED_OR_SYN.v"
`endif
// synopsys translate_on

module SNN(
	// Input signals
	
	clk,
	rst_n,
	cg_en,
	in_valid,
	img,
	ker,
	weight,

	// Output signals
	out_valid,
	out_data
);

input clk;
input rst_n;
input in_valid;
input cg_en;
input [7:0] img;
input [7:0] ker;
input [7:0] weight;

output reg out_valid;
output reg [9:0] out_data;
//==============================================//
//       parameter & integer declaration        //
//==============================================//
integer i;
genvar ii;
//==============================================//
//           reg & wire declaration             //
//==============================================//
reg [7:0] img_reg[0:35];
// reg [7:0] next_img_reg[0:35];
reg [7:0] ker_reg[0:8];
// reg [7:0] next_ker_reg[0:8];
reg [7:0] weight_reg[0:3];
// reg [7:0] next_weight_reg[0:3];
reg [6:0] global_cnt;
reg [7:0] mult_in_a[0:8];
reg [7:0] mult_in_b[0:8];
reg [15:0] mult_out[0:8];
reg [19:0] next_fm_factor, fm_factor; 	//9*16bits = at least 20bits
reg [19:0] div_in_a;
reg [11:0] div_in_b;
reg [7:0] div_out;
// reg [7:0] next_fm8[0:15];
reg [7:0] fm8[0:15];
reg [7:0] compare[0:3];
reg [7:0] bigger[0:1];
reg [7:0] much_bigger;
reg [7:0] next_mp[0:3];
reg [7:0] mp[0:3];
reg [16:0] next_fc[0:3]; 	//8bits*8bits + 8bits*8bits = 17bits
reg [16:0] fc[0:3];
reg [7:0] enc1[0:3];
reg [7:0] enc2[0:3];
reg [7:0] sub_in_a[0:3];
reg [7:0] sub_in_b[0:3];
reg [7:0] sub_out[0:3];
reg [9:0] L1;
// clock gating
reg sleep_img[0:35];
wire gated_img_clk[0:35];
reg sleep_ker[0:8];
wire gated_ker_clk[0:8];
reg sleep_weight[0:3];
wire gated_weight_clk[0:3];
reg sleep_fm;
wire gated_fm_clk;
reg sleep_fm8[0:15];
wire gated_fm8_clk[0:15];
reg sleep_mp[0:3];
wire gated_mp_clk[0:3];
reg sleep_fc[0:3];
wire gated_fc_clk[0:3];
reg sleep_enc1[0:3];
wire gated_enc1_clk[0:3];
reg sleep_enc2[0:3];
wire gated_enc2_clk[0:3];
reg sleep_out;
wire gated_out_clk;

//==============================================//
//                  input                      //
//==============================================//
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) global_cnt <= 0;
	else begin
		if(!in_valid && global_cnt == 0) global_cnt <= 0;
		else if (global_cnt == 'd78) global_cnt <= 0;
		else global_cnt <= global_cnt + 1; 
	end
end

generate
    for (ii = 0; ii < 36; ii = ii + 1) begin: gated_img_reg_block
        always @(posedge gated_img_clk[ii]) begin
            if (global_cnt == ii || global_cnt == ii + 36) img_reg[ii] <= img;
            else img_reg[ii] <= img_reg[ii]; 
        end
    end
endgenerate
always @(*) begin
	for (i = 0; i < 36; i = i + 1)begin
		sleep_img[i] = (cg_en && (global_cnt != i && global_cnt != i + 'd36));
	end
end

GATED_OR CG_IMG_0  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[0]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[0]));
GATED_OR CG_IMG_1  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[1]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[1]));
GATED_OR CG_IMG_2  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[2]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[2]));
GATED_OR CG_IMG_3  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[3]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[3]));
GATED_OR CG_IMG_4  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[4]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[4]));
GATED_OR CG_IMG_5  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[5]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[5]));
GATED_OR CG_IMG_6  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[6]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[6]));
GATED_OR CG_IMG_7  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[7]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[7]));
GATED_OR CG_IMG_8  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[8]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[8]));
GATED_OR CG_IMG_9  (.CLOCK(clk), .SLEEP_CTRL(sleep_img[9]),  .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[9]));
GATED_OR CG_IMG_10 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[10]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[10]));
GATED_OR CG_IMG_11 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[11]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[11]));
GATED_OR CG_IMG_12 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[12]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[12]));
GATED_OR CG_IMG_13 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[13]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[13]));
GATED_OR CG_IMG_14 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[14]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[14]));
GATED_OR CG_IMG_15 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[15]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[15]));
GATED_OR CG_IMG_16 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[16]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[16]));
GATED_OR CG_IMG_17 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[17]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[17]));
GATED_OR CG_IMG_18 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[18]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[18]));
GATED_OR CG_IMG_19 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[19]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[19]));
GATED_OR CG_IMG_20 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[20]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[20]));
GATED_OR CG_IMG_21 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[21]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[21]));
GATED_OR CG_IMG_22 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[22]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[22]));
GATED_OR CG_IMG_23 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[23]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[23]));
GATED_OR CG_IMG_24 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[24]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[24]));
GATED_OR CG_IMG_25 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[25]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[25]));
GATED_OR CG_IMG_26 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[26]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[26]));
GATED_OR CG_IMG_27 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[27]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[27]));
GATED_OR CG_IMG_28 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[28]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[28]));
GATED_OR CG_IMG_29 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[29]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[29]));
GATED_OR CG_IMG_30 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[30]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[30]));
GATED_OR CG_IMG_31 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[31]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[31]));
GATED_OR CG_IMG_32 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[32]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[32]));
GATED_OR CG_IMG_33 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[33]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[33]));
GATED_OR CG_IMG_34 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[34]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[34]));
GATED_OR CG_IMG_35 (.CLOCK(clk), .SLEEP_CTRL(sleep_img[35]), .RST_N(rst_n), .CLOCK_GATED(gated_img_clk[35]));

generate
    for (ii = 0; ii < 9; ii = ii + 1) begin: gated_ker_reg_block
        always @(posedge gated_ker_clk[ii]) begin
            if (global_cnt == ii) ker_reg[ii] <= ker;
            else ker_reg[ii] <= ker_reg[ii]; 
        end
    end
endgenerate
always @(*) begin
	for (i = 0; i < 9; i = i + 1)begin
		sleep_ker[i] = cg_en && global_cnt != i;
	end
end
GATED_OR CG_KER_0  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[0]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[0]));
GATED_OR CG_KER_1  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[1]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[1]));
GATED_OR CG_KER_2  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[2]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[2]));
GATED_OR CG_KER_3  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[3]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[3]));
GATED_OR CG_KER_4  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[4]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[4]));
GATED_OR CG_KER_5  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[5]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[5]));
GATED_OR CG_KER_6  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[6]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[6]));
GATED_OR CG_KER_7  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[7]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[7]));
GATED_OR CG_KER_8  (.CLOCK(clk), .SLEEP_CTRL(sleep_ker[8]),  .RST_N(rst_n), .CLOCK_GATED(gated_ker_clk[8]));

generate
    for (ii = 0; ii < 4; ii = ii + 1) begin: gated_weight_reg_block
        always @(posedge gated_weight_clk[ii]) begin
            if (global_cnt == ii) weight_reg[ii] <= weight;
            else weight_reg[ii] <= weight_reg[ii]; 
        end
    end
endgenerate
always @(*) begin
	for (i = 0; i < 4; i = i + 1)begin
		sleep_weight[i] = cg_en && global_cnt != i;
	end
end
GATED_OR CG_WGT_0  (.CLOCK(clk), .SLEEP_CTRL(sleep_weight[0]),  .RST_N(rst_n), .CLOCK_GATED(gated_weight_clk[0]));
GATED_OR CG_WGT_1  (.CLOCK(clk), .SLEEP_CTRL(sleep_weight[1]),  .RST_N(rst_n), .CLOCK_GATED(gated_weight_clk[1]));
GATED_OR CG_WGT_2  (.CLOCK(clk), .SLEEP_CTRL(sleep_weight[2]),  .RST_N(rst_n), .CLOCK_GATED(gated_weight_clk[2]));
GATED_OR CG_WGT_3  (.CLOCK(clk), .SLEEP_CTRL(sleep_weight[3]),  .RST_N(rst_n), .CLOCK_GATED(gated_weight_clk[3]));


//==============================================//
//                calculation                   //
//==============================================//
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[0] = img_reg[0];
		7'd22: mult_in_a[0] = img_reg[1];
		7'd23: mult_in_a[0] = img_reg[2];
		7'd24: mult_in_a[0] = img_reg[3];
		7'd25: mult_in_a[0] = img_reg[6];
		7'd26: mult_in_a[0] = img_reg[7];
		7'd27: mult_in_a[0] = img_reg[8];
		7'd28: mult_in_a[0] = img_reg[9];
		7'd29: mult_in_a[0] = img_reg[12];
		7'd30: mult_in_a[0] = img_reg[13];
		7'd31: mult_in_a[0] = img_reg[14];
		7'd32: mult_in_a[0] = img_reg[15];
		7'd33: mult_in_a[0] = img_reg[18];
		7'd34: mult_in_a[0] = img_reg[19];
		7'd35: mult_in_a[0] = img_reg[20];
		7'd36: mult_in_a[0] = img_reg[21];
		7'd37: mult_in_a[0] = mp[0];
		7'd57: mult_in_a[0] = img_reg[0];
		7'd58: mult_in_a[0] = img_reg[1];
		7'd59: mult_in_a[0] = img_reg[2];
		7'd60: mult_in_a[0] = img_reg[3];
		7'd61: mult_in_a[0] = img_reg[6];
		7'd62: mult_in_a[0] = img_reg[7];
		7'd63: mult_in_a[0] = img_reg[8];
		7'd64: mult_in_a[0] = img_reg[9];
		7'd65: mult_in_a[0] = img_reg[12];
		7'd66: mult_in_a[0] = img_reg[13];
		7'd67: mult_in_a[0] = img_reg[14];
		7'd68: mult_in_a[0] = img_reg[15];
		7'd69: mult_in_a[0] = img_reg[18];
		7'd70: mult_in_a[0] = img_reg[19];
		7'd71: mult_in_a[0] = img_reg[20];
		7'd72: mult_in_a[0] = img_reg[21];
		7'd73: mult_in_a[0] = mp[0];
		default: mult_in_a[0] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[0] = ker_reg[0];
		7'd22: mult_in_b[0] = ker_reg[0];
		7'd23: mult_in_b[0] = ker_reg[0];
		7'd24: mult_in_b[0] = ker_reg[0];
		7'd25: mult_in_b[0] = ker_reg[0];
		7'd26: mult_in_b[0] = ker_reg[0];
		7'd27: mult_in_b[0] = ker_reg[0];
		7'd28: mult_in_b[0] = ker_reg[0];
		7'd29: mult_in_b[0] = ker_reg[0];
		7'd30: mult_in_b[0] = ker_reg[0];
		7'd31: mult_in_b[0] = ker_reg[0];
		7'd32: mult_in_b[0] = ker_reg[0];
		7'd33: mult_in_b[0] = ker_reg[0];
		7'd34: mult_in_b[0] = ker_reg[0];
		7'd35: mult_in_b[0] = ker_reg[0];
		7'd36: mult_in_b[0] = ker_reg[0];
		7'd37: mult_in_b[0] = weight_reg[0];
		7'd57: mult_in_b[0] = ker_reg[0];
		7'd58: mult_in_b[0] = ker_reg[0];
		7'd59: mult_in_b[0] = ker_reg[0];
		7'd60: mult_in_b[0] = ker_reg[0];
		7'd61: mult_in_b[0] = ker_reg[0];
		7'd62: mult_in_b[0] = ker_reg[0];
		7'd63: mult_in_b[0] = ker_reg[0];
		7'd64: mult_in_b[0] = ker_reg[0];
		7'd65: mult_in_b[0] = ker_reg[0];
		7'd66: mult_in_b[0] = ker_reg[0];
		7'd67: mult_in_b[0] = ker_reg[0];
		7'd68: mult_in_b[0] = ker_reg[0];
		7'd69: mult_in_b[0] = ker_reg[0];
		7'd70: mult_in_b[0] = ker_reg[0];
		7'd71: mult_in_b[0] = ker_reg[0];
		7'd72: mult_in_b[0] = ker_reg[0];
		7'd73: mult_in_b[0] = weight_reg[0];
		default: mult_in_b[0] = 0;
	endcase
end
always @(*) begin
	mult_out[0] = mult_in_a[0] * mult_in_b[0];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[1] = img_reg[1];
		7'd22: mult_in_a[1] = img_reg[2];
		7'd23: mult_in_a[1] = img_reg[3];
		7'd24: mult_in_a[1] = img_reg[4];
		7'd25: mult_in_a[1] = img_reg[7];
		7'd26: mult_in_a[1] = img_reg[8];
		7'd27: mult_in_a[1] = img_reg[9];
		7'd28: mult_in_a[1] = img_reg[10];
		7'd29: mult_in_a[1] = img_reg[13];
		7'd30: mult_in_a[1] = img_reg[14];
		7'd31: mult_in_a[1] = img_reg[15];
		7'd32: mult_in_a[1] = img_reg[16];
		7'd33: mult_in_a[1] = img_reg[19];
		7'd34: mult_in_a[1] = img_reg[20];
		7'd35: mult_in_a[1] = img_reg[21];
		7'd36: mult_in_a[1] = img_reg[22];
		7'd37: mult_in_a[1] = mp[1];
		7'd57: mult_in_a[1] = img_reg[1];
		7'd58: mult_in_a[1] = img_reg[2];
		7'd59: mult_in_a[1] = img_reg[3];
		7'd60: mult_in_a[1] = img_reg[4];
		7'd61: mult_in_a[1] = img_reg[7];
		7'd62: mult_in_a[1] = img_reg[8];
		7'd63: mult_in_a[1] = img_reg[9];
		7'd64: mult_in_a[1] = img_reg[10];
		7'd65: mult_in_a[1] = img_reg[13];
		7'd66: mult_in_a[1] = img_reg[14];
		7'd67: mult_in_a[1] = img_reg[15];
		7'd68: mult_in_a[1] = img_reg[16];
		7'd69: mult_in_a[1] = img_reg[19];
		7'd70: mult_in_a[1] = img_reg[20];
		7'd71: mult_in_a[1] = img_reg[21];
		7'd72: mult_in_a[1] = img_reg[22];
		7'd73: mult_in_a[1] = mp[1];
		default: mult_in_a[1] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[1] = ker_reg[1];
		7'd22: mult_in_b[1] = ker_reg[1];
		7'd23: mult_in_b[1] = ker_reg[1];
		7'd24: mult_in_b[1] = ker_reg[1];
		7'd25: mult_in_b[1] = ker_reg[1];
		7'd26: mult_in_b[1] = ker_reg[1];
		7'd27: mult_in_b[1] = ker_reg[1];
		7'd28: mult_in_b[1] = ker_reg[1];
		7'd29: mult_in_b[1] = ker_reg[1];
		7'd30: mult_in_b[1] = ker_reg[1];
		7'd31: mult_in_b[1] = ker_reg[1];
		7'd32: mult_in_b[1] = ker_reg[1];
		7'd33: mult_in_b[1] = ker_reg[1];
		7'd34: mult_in_b[1] = ker_reg[1];
		7'd35: mult_in_b[1] = ker_reg[1];
		7'd36: mult_in_b[1] = ker_reg[1];
		7'd37: mult_in_b[1] = weight_reg[2];
		7'd57: mult_in_b[1] = ker_reg[1];
		7'd58: mult_in_b[1] = ker_reg[1];
		7'd59: mult_in_b[1] = ker_reg[1];
		7'd60: mult_in_b[1] = ker_reg[1];
		7'd61: mult_in_b[1] = ker_reg[1];
		7'd62: mult_in_b[1] = ker_reg[1];
		7'd63: mult_in_b[1] = ker_reg[1];
		7'd64: mult_in_b[1] = ker_reg[1];
		7'd65: mult_in_b[1] = ker_reg[1];
		7'd66: mult_in_b[1] = ker_reg[1];
		7'd67: mult_in_b[1] = ker_reg[1];
		7'd68: mult_in_b[1] = ker_reg[1];
		7'd69: mult_in_b[1] = ker_reg[1];
		7'd70: mult_in_b[1] = ker_reg[1];
		7'd71: mult_in_b[1] = ker_reg[1];
		7'd72: mult_in_b[1] = ker_reg[1];
		7'd73: mult_in_b[1] = weight_reg[2];
		default: mult_in_b[1] = 0;
	endcase
end
always @(*) begin
	mult_out[1] = mult_in_a[1] * mult_in_b[1];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[2] = img_reg[2];
		7'd22: mult_in_a[2] = img_reg[3];
		7'd23: mult_in_a[2] = img_reg[4];
		7'd24: mult_in_a[2] = img_reg[5];
		7'd25: mult_in_a[2] = img_reg[8];
		7'd26: mult_in_a[2] = img_reg[9];
		7'd27: mult_in_a[2] = img_reg[10];
		7'd28: mult_in_a[2] = img_reg[11];
		7'd29: mult_in_a[2] = img_reg[14];
		7'd30: mult_in_a[2] = img_reg[15];
		7'd31: mult_in_a[2] = img_reg[16];
		7'd32: mult_in_a[2] = img_reg[17];
		7'd33: mult_in_a[2] = img_reg[20];
		7'd34: mult_in_a[2] = img_reg[21];
		7'd35: mult_in_a[2] = img_reg[22];
		7'd36: mult_in_a[2] = img_reg[23];
		7'd37: mult_in_a[2] = mp[0];
		7'd57: mult_in_a[2] = img_reg[2];
		7'd58: mult_in_a[2] = img_reg[3];
		7'd59: mult_in_a[2] = img_reg[4];
		7'd60: mult_in_a[2] = img_reg[5];
		7'd61: mult_in_a[2] = img_reg[8];
		7'd62: mult_in_a[2] = img_reg[9];
		7'd63: mult_in_a[2] = img_reg[10];
		7'd64: mult_in_a[2] = img_reg[11];
		7'd65: mult_in_a[2] = img_reg[14];
		7'd66: mult_in_a[2] = img_reg[15];
		7'd67: mult_in_a[2] = img_reg[16];
		7'd68: mult_in_a[2] = img_reg[17];
		7'd69: mult_in_a[2] = img_reg[20];
		7'd70: mult_in_a[2] = img_reg[21];
		7'd71: mult_in_a[2] = img_reg[22];
		7'd72: mult_in_a[2] = img_reg[23];
		7'd73: mult_in_a[2] = mp[0];
		default: mult_in_a[2] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[2] = ker_reg[2];
		7'd22: mult_in_b[2] = ker_reg[2];
		7'd23: mult_in_b[2] = ker_reg[2];
		7'd24: mult_in_b[2] = ker_reg[2];
		7'd25: mult_in_b[2] = ker_reg[2];
		7'd26: mult_in_b[2] = ker_reg[2];
		7'd27: mult_in_b[2] = ker_reg[2];
		7'd28: mult_in_b[2] = ker_reg[2];
		7'd29: mult_in_b[2] = ker_reg[2];
		7'd30: mult_in_b[2] = ker_reg[2];
		7'd31: mult_in_b[2] = ker_reg[2];
		7'd32: mult_in_b[2] = ker_reg[2];
		7'd33: mult_in_b[2] = ker_reg[2];
		7'd34: mult_in_b[2] = ker_reg[2];
		7'd35: mult_in_b[2] = ker_reg[2];
		7'd36: mult_in_b[2] = ker_reg[2];
		7'd37: mult_in_b[2] = weight_reg[1];
		7'd57: mult_in_b[2] = ker_reg[2];
		7'd58: mult_in_b[2] = ker_reg[2];
		7'd59: mult_in_b[2] = ker_reg[2];
		7'd60: mult_in_b[2] = ker_reg[2];
		7'd61: mult_in_b[2] = ker_reg[2];
		7'd62: mult_in_b[2] = ker_reg[2];
		7'd63: mult_in_b[2] = ker_reg[2];
		7'd64: mult_in_b[2] = ker_reg[2];
		7'd65: mult_in_b[2] = ker_reg[2];
		7'd66: mult_in_b[2] = ker_reg[2];
		7'd67: mult_in_b[2] = ker_reg[2];
		7'd68: mult_in_b[2] = ker_reg[2];
		7'd69: mult_in_b[2] = ker_reg[2];
		7'd70: mult_in_b[2] = ker_reg[2];
		7'd71: mult_in_b[2] = ker_reg[2];
		7'd72: mult_in_b[2] = ker_reg[2];
		7'd73: mult_in_b[2] = weight_reg[1];
		default: mult_in_b[2] = 0;
	endcase
end
always @(*) begin
	mult_out[2] = mult_in_a[2] * mult_in_b[2];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[3] = img_reg[6];
		7'd22: mult_in_a[3] = img_reg[7];
		7'd23: mult_in_a[3] = img_reg[8];
		7'd24: mult_in_a[3] = img_reg[9];
		7'd25: mult_in_a[3] = img_reg[12];
		7'd26: mult_in_a[3] = img_reg[13];
		7'd27: mult_in_a[3] = img_reg[14];
		7'd28: mult_in_a[3] = img_reg[15];
		7'd29: mult_in_a[3] = img_reg[18];
		7'd30: mult_in_a[3] = img_reg[19];
		7'd31: mult_in_a[3] = img_reg[20];
		7'd32: mult_in_a[3] = img_reg[21];
		7'd33: mult_in_a[3] = img_reg[24];
		7'd34: mult_in_a[3] = img_reg[25];
		7'd35: mult_in_a[3] = img_reg[26];
		7'd36: mult_in_a[3] = img_reg[27];
		7'd37: mult_in_a[3] = mp[1];
		7'd57: mult_in_a[3] = img_reg[6];
		7'd58: mult_in_a[3] = img_reg[7];
		7'd59: mult_in_a[3] = img_reg[8];
		7'd60: mult_in_a[3] = img_reg[9];
		7'd61: mult_in_a[3] = img_reg[12];
		7'd62: mult_in_a[3] = img_reg[13];
		7'd63: mult_in_a[3] = img_reg[14];
		7'd64: mult_in_a[3] = img_reg[15];
		7'd65: mult_in_a[3] = img_reg[18];
		7'd66: mult_in_a[3] = img_reg[19];
		7'd67: mult_in_a[3] = img_reg[20];
		7'd68: mult_in_a[3] = img_reg[21];
		7'd69: mult_in_a[3] = img_reg[24];
		7'd70: mult_in_a[3] = img_reg[25];
		7'd71: mult_in_a[3] = img_reg[26];
		7'd72: mult_in_a[3] = img_reg[27];
		7'd73: mult_in_a[3] = mp[1];
		default: mult_in_a[3] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[3] = ker_reg[3];
		7'd22: mult_in_b[3] = ker_reg[3];
		7'd23: mult_in_b[3] = ker_reg[3];
		7'd24: mult_in_b[3] = ker_reg[3];
		7'd25: mult_in_b[3] = ker_reg[3];
		7'd26: mult_in_b[3] = ker_reg[3];
		7'd27: mult_in_b[3] = ker_reg[3];
		7'd28: mult_in_b[3] = ker_reg[3];
		7'd29: mult_in_b[3] = ker_reg[3];
		7'd30: mult_in_b[3] = ker_reg[3];
		7'd31: mult_in_b[3] = ker_reg[3];
		7'd32: mult_in_b[3] = ker_reg[3];
		7'd33: mult_in_b[3] = ker_reg[3];
		7'd34: mult_in_b[3] = ker_reg[3];
		7'd35: mult_in_b[3] = ker_reg[3];
		7'd36: mult_in_b[3] = ker_reg[3];
		7'd37: mult_in_b[3] = weight_reg[3];
		7'd57: mult_in_b[3] = ker_reg[3];
		7'd58: mult_in_b[3] = ker_reg[3];
		7'd59: mult_in_b[3] = ker_reg[3];
		7'd60: mult_in_b[3] = ker_reg[3];
		7'd61: mult_in_b[3] = ker_reg[3];
		7'd62: mult_in_b[3] = ker_reg[3];
		7'd63: mult_in_b[3] = ker_reg[3];
		7'd64: mult_in_b[3] = ker_reg[3];
		7'd65: mult_in_b[3] = ker_reg[3];
		7'd66: mult_in_b[3] = ker_reg[3];
		7'd67: mult_in_b[3] = ker_reg[3];
		7'd68: mult_in_b[3] = ker_reg[3];
		7'd69: mult_in_b[3] = ker_reg[3];
		7'd70: mult_in_b[3] = ker_reg[3];
		7'd71: mult_in_b[3] = ker_reg[3];
		7'd72: mult_in_b[3] = ker_reg[3];
		7'd73: mult_in_b[3] = weight_reg[3];
		default: mult_in_b[3] = 0;
	endcase
end
always @(*) begin
	mult_out[3] = mult_in_a[3] * mult_in_b[3];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[4] = img_reg[7];
		7'd22: mult_in_a[4] = img_reg[8];
		7'd23: mult_in_a[4] = img_reg[9];
		7'd24: mult_in_a[4] = img_reg[10];
		7'd25: mult_in_a[4] = img_reg[13];
		7'd26: mult_in_a[4] = img_reg[14];
		7'd27: mult_in_a[4] = img_reg[15];
		7'd28: mult_in_a[4] = img_reg[16];
		7'd29: mult_in_a[4] = img_reg[19];
		7'd30: mult_in_a[4] = img_reg[20];
		7'd31: mult_in_a[4] = img_reg[21];
		7'd32: mult_in_a[4] = img_reg[22];
		7'd33: mult_in_a[4] = img_reg[25];
		7'd34: mult_in_a[4] = img_reg[26];
		7'd35: mult_in_a[4] = img_reg[27];
		7'd36: mult_in_a[4] = img_reg[28];
		7'd39: mult_in_a[4] = mp[2];
		7'd57: mult_in_a[4] = img_reg[7];
		7'd58: mult_in_a[4] = img_reg[8];
		7'd59: mult_in_a[4] = img_reg[9];
		7'd60: mult_in_a[4] = img_reg[10];
		7'd61: mult_in_a[4] = img_reg[13];
		7'd62: mult_in_a[4] = img_reg[14];
		7'd63: mult_in_a[4] = img_reg[15];
		7'd64: mult_in_a[4] = img_reg[16];
		7'd65: mult_in_a[4] = img_reg[19];
		7'd66: mult_in_a[4] = img_reg[20];
		7'd67: mult_in_a[4] = img_reg[21];
		7'd68: mult_in_a[4] = img_reg[22];
		7'd69: mult_in_a[4] = img_reg[25];
		7'd70: mult_in_a[4] = img_reg[26];
		7'd71: mult_in_a[4] = img_reg[27];
		7'd72: mult_in_a[4] = img_reg[28];
		7'd75: mult_in_a[4] = mp[2];
		default: mult_in_a[4] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[4] = ker_reg[4];
		7'd22: mult_in_b[4] = ker_reg[4];
		7'd23: mult_in_b[4] = ker_reg[4];
		7'd24: mult_in_b[4] = ker_reg[4];
		7'd25: mult_in_b[4] = ker_reg[4];
		7'd26: mult_in_b[4] = ker_reg[4];
		7'd27: mult_in_b[4] = ker_reg[4];
		7'd28: mult_in_b[4] = ker_reg[4];
		7'd29: mult_in_b[4] = ker_reg[4];
		7'd30: mult_in_b[4] = ker_reg[4];
		7'd31: mult_in_b[4] = ker_reg[4];
		7'd32: mult_in_b[4] = ker_reg[4];
		7'd33: mult_in_b[4] = ker_reg[4];
		7'd34: mult_in_b[4] = ker_reg[4];
		7'd35: mult_in_b[4] = ker_reg[4];
		7'd36: mult_in_b[4] = ker_reg[4];
		7'd39: mult_in_b[4] = weight_reg[0];
		7'd57: mult_in_b[4] = ker_reg[4];
		7'd58: mult_in_b[4] = ker_reg[4];
		7'd59: mult_in_b[4] = ker_reg[4];
		7'd60: mult_in_b[4] = ker_reg[4];
		7'd61: mult_in_b[4] = ker_reg[4];
		7'd62: mult_in_b[4] = ker_reg[4];
		7'd63: mult_in_b[4] = ker_reg[4];
		7'd64: mult_in_b[4] = ker_reg[4];
		7'd65: mult_in_b[4] = ker_reg[4];
		7'd66: mult_in_b[4] = ker_reg[4];
		7'd67: mult_in_b[4] = ker_reg[4];
		7'd68: mult_in_b[4] = ker_reg[4];
		7'd69: mult_in_b[4] = ker_reg[4];
		7'd70: mult_in_b[4] = ker_reg[4];
		7'd71: mult_in_b[4] = ker_reg[4];
		7'd72: mult_in_b[4] = ker_reg[4];
		7'd75: mult_in_b[4] = weight_reg[0];
		default: mult_in_b[4] = 0;
	endcase
end
always @(*) begin
	mult_out[4] = mult_in_a[4] * mult_in_b[4];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[5] = img_reg[8 ];
		7'd22: mult_in_a[5] = img_reg[9 ];
		7'd23: mult_in_a[5] = img_reg[10];
		7'd24: mult_in_a[5] = img_reg[11];
		7'd25: mult_in_a[5] = img_reg[14];
		7'd26: mult_in_a[5] = img_reg[15];
		7'd27: mult_in_a[5] = img_reg[16];
		7'd28: mult_in_a[5] = img_reg[17];
		7'd29: mult_in_a[5] = img_reg[20];
		7'd30: mult_in_a[5] = img_reg[21];
		7'd31: mult_in_a[5] = img_reg[22];
		7'd32: mult_in_a[5] = img_reg[23];
		7'd33: mult_in_a[5] = img_reg[26];
		7'd34: mult_in_a[5] = img_reg[27];
		7'd35: mult_in_a[5] = img_reg[28];
		7'd36: mult_in_a[5] = img_reg[29];
		7'd39: mult_in_a[5] = mp[3];
		7'd57: mult_in_a[5] = img_reg[8 ];
		7'd58: mult_in_a[5] = img_reg[9 ];
		7'd59: mult_in_a[5] = img_reg[10];
		7'd60: mult_in_a[5] = img_reg[11];
		7'd61: mult_in_a[5] = img_reg[14];
		7'd62: mult_in_a[5] = img_reg[15];
		7'd63: mult_in_a[5] = img_reg[16];
		7'd64: mult_in_a[5] = img_reg[17];
		7'd65: mult_in_a[5] = img_reg[20];
		7'd66: mult_in_a[5] = img_reg[21];
		7'd67: mult_in_a[5] = img_reg[22];
		7'd68: mult_in_a[5] = img_reg[23];
		7'd69: mult_in_a[5] = img_reg[26];
		7'd70: mult_in_a[5] = img_reg[27];
		7'd71: mult_in_a[5] = img_reg[28];
		7'd72: mult_in_a[5] = img_reg[29];
		7'd75: mult_in_a[5] = mp[3];
		default: mult_in_a[5] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[5] = ker_reg[5];
		7'd22: mult_in_b[5] = ker_reg[5];
		7'd23: mult_in_b[5] = ker_reg[5];
		7'd24: mult_in_b[5] = ker_reg[5];
		7'd25: mult_in_b[5] = ker_reg[5];
		7'd26: mult_in_b[5] = ker_reg[5];
		7'd27: mult_in_b[5] = ker_reg[5];
		7'd28: mult_in_b[5] = ker_reg[5];
		7'd29: mult_in_b[5] = ker_reg[5];
		7'd30: mult_in_b[5] = ker_reg[5];
		7'd31: mult_in_b[5] = ker_reg[5];
		7'd32: mult_in_b[5] = ker_reg[5];
		7'd33: mult_in_b[5] = ker_reg[5];
		7'd34: mult_in_b[5] = ker_reg[5];
		7'd35: mult_in_b[5] = ker_reg[5];
		7'd36: mult_in_b[5] = ker_reg[5];
		7'd39: mult_in_b[5] = weight_reg[2];
		7'd57: mult_in_b[5] = ker_reg[5];
		7'd58: mult_in_b[5] = ker_reg[5];
		7'd59: mult_in_b[5] = ker_reg[5];
		7'd60: mult_in_b[5] = ker_reg[5];
		7'd61: mult_in_b[5] = ker_reg[5];
		7'd62: mult_in_b[5] = ker_reg[5];
		7'd63: mult_in_b[5] = ker_reg[5];
		7'd64: mult_in_b[5] = ker_reg[5];
		7'd65: mult_in_b[5] = ker_reg[5];
		7'd66: mult_in_b[5] = ker_reg[5];
		7'd67: mult_in_b[5] = ker_reg[5];
		7'd68: mult_in_b[5] = ker_reg[5];
		7'd69: mult_in_b[5] = ker_reg[5];
		7'd70: mult_in_b[5] = ker_reg[5];
		7'd71: mult_in_b[5] = ker_reg[5];
		7'd72: mult_in_b[5] = ker_reg[5];
		7'd75: mult_in_b[5] = weight_reg[2];
		default: mult_in_b[5] = 0;
	endcase
end
always @(*) begin
	mult_out[5] = mult_in_a[5] * mult_in_b[5];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[6] = img_reg[12];
		7'd22: mult_in_a[6] = img_reg[13];
		7'd23: mult_in_a[6] = img_reg[14];
		7'd24: mult_in_a[6] = img_reg[15];
		7'd25: mult_in_a[6] = img_reg[18];
		7'd26: mult_in_a[6] = img_reg[19];
		7'd27: mult_in_a[6] = img_reg[20];
		7'd28: mult_in_a[6] = img_reg[21];
		7'd29: mult_in_a[6] = img_reg[24];
		7'd30: mult_in_a[6] = img_reg[25];
		7'd31: mult_in_a[6] = img_reg[26];
		7'd32: mult_in_a[6] = img_reg[27];
		7'd33: mult_in_a[6] = img_reg[30];
		7'd34: mult_in_a[6] = img_reg[31];
		7'd35: mult_in_a[6] = img_reg[32];
		7'd36: mult_in_a[6] = img_reg[33];
		7'd39: mult_in_a[6] = mp[2];
		7'd57: mult_in_a[6] = img_reg[12];
		7'd58: mult_in_a[6] = img_reg[13];
		7'd59: mult_in_a[6] = img_reg[14];
		7'd60: mult_in_a[6] = img_reg[15];
		7'd61: mult_in_a[6] = img_reg[18];
		7'd62: mult_in_a[6] = img_reg[19];
		7'd63: mult_in_a[6] = img_reg[20];
		7'd64: mult_in_a[6] = img_reg[21];
		7'd65: mult_in_a[6] = img_reg[24];
		7'd66: mult_in_a[6] = img_reg[25];
		7'd67: mult_in_a[6] = img_reg[26];
		7'd68: mult_in_a[6] = img_reg[27];
		7'd69: mult_in_a[6] = img_reg[30];
		7'd70: mult_in_a[6] = img_reg[31];
		7'd71: mult_in_a[6] = img_reg[32];
		7'd72: mult_in_a[6] = img_reg[33];
		7'd75: mult_in_a[6] = mp[2];
		default: mult_in_a[6] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[6] = ker_reg[6];
		7'd22: mult_in_b[6] = ker_reg[6];
		7'd23: mult_in_b[6] = ker_reg[6];
		7'd24: mult_in_b[6] = ker_reg[6];
		7'd25: mult_in_b[6] = ker_reg[6];
		7'd26: mult_in_b[6] = ker_reg[6];
		7'd27: mult_in_b[6] = ker_reg[6];
		7'd28: mult_in_b[6] = ker_reg[6];
		7'd29: mult_in_b[6] = ker_reg[6];
		7'd30: mult_in_b[6] = ker_reg[6];
		7'd31: mult_in_b[6] = ker_reg[6];
		7'd32: mult_in_b[6] = ker_reg[6];
		7'd33: mult_in_b[6] = ker_reg[6];
		7'd34: mult_in_b[6] = ker_reg[6];
		7'd35: mult_in_b[6] = ker_reg[6];
		7'd36: mult_in_b[6] = ker_reg[6];
		7'd39: mult_in_b[6] = weight_reg[1];
		7'd57: mult_in_b[6] = ker_reg[6];
		7'd58: mult_in_b[6] = ker_reg[6];
		7'd59: mult_in_b[6] = ker_reg[6];
		7'd60: mult_in_b[6] = ker_reg[6];
		7'd61: mult_in_b[6] = ker_reg[6];
		7'd62: mult_in_b[6] = ker_reg[6];
		7'd63: mult_in_b[6] = ker_reg[6];
		7'd64: mult_in_b[6] = ker_reg[6];
		7'd65: mult_in_b[6] = ker_reg[6];
		7'd66: mult_in_b[6] = ker_reg[6];
		7'd67: mult_in_b[6] = ker_reg[6];
		7'd68: mult_in_b[6] = ker_reg[6];
		7'd69: mult_in_b[6] = ker_reg[6];
		7'd70: mult_in_b[6] = ker_reg[6];
		7'd71: mult_in_b[6] = ker_reg[6];
		7'd72: mult_in_b[6] = ker_reg[6];
		7'd75: mult_in_b[6] = weight_reg[1];
		default: mult_in_b[6] = 0;
	endcase
end
always @(*) begin
	mult_out[6] = mult_in_a[6] * mult_in_b[6];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[7] = img_reg[13];
		7'd22: mult_in_a[7] = img_reg[14];
		7'd23: mult_in_a[7] = img_reg[15];
		7'd24: mult_in_a[7] = img_reg[16];
		7'd25: mult_in_a[7] = img_reg[19];
		7'd26: mult_in_a[7] = img_reg[20];
		7'd27: mult_in_a[7] = img_reg[21];
		7'd28: mult_in_a[7] = img_reg[22];
		7'd29: mult_in_a[7] = img_reg[25];
		7'd30: mult_in_a[7] = img_reg[26];
		7'd31: mult_in_a[7] = img_reg[27];
		7'd32: mult_in_a[7] = img_reg[28];
		7'd33: mult_in_a[7] = img_reg[31];
		7'd34: mult_in_a[7] = img_reg[32];
		7'd35: mult_in_a[7] = img_reg[33];
		7'd36: mult_in_a[7] = img_reg[34];
		7'd39: mult_in_a[7] = mp[3];
		7'd57: mult_in_a[7] = img_reg[13];
		7'd58: mult_in_a[7] = img_reg[14];
		7'd59: mult_in_a[7] = img_reg[15];
		7'd60: mult_in_a[7] = img_reg[16];
		7'd61: mult_in_a[7] = img_reg[19];
		7'd62: mult_in_a[7] = img_reg[20];
		7'd63: mult_in_a[7] = img_reg[21];
		7'd64: mult_in_a[7] = img_reg[22];
		7'd65: mult_in_a[7] = img_reg[25];
		7'd66: mult_in_a[7] = img_reg[26];
		7'd67: mult_in_a[7] = img_reg[27];
		7'd68: mult_in_a[7] = img_reg[28];
		7'd69: mult_in_a[7] = img_reg[31];
		7'd70: mult_in_a[7] = img_reg[32];
		7'd71: mult_in_a[7] = img_reg[33];
		7'd72: mult_in_a[7] = img_reg[34];
		7'd75: mult_in_a[7] = mp[3];
		default: mult_in_a[7] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[7] = ker_reg[7];
		7'd22: mult_in_b[7] = ker_reg[7];
		7'd23: mult_in_b[7] = ker_reg[7];
		7'd24: mult_in_b[7] = ker_reg[7];
		7'd25: mult_in_b[7] = ker_reg[7];
		7'd26: mult_in_b[7] = ker_reg[7];
		7'd27: mult_in_b[7] = ker_reg[7];
		7'd28: mult_in_b[7] = ker_reg[7];
		7'd29: mult_in_b[7] = ker_reg[7];
		7'd30: mult_in_b[7] = ker_reg[7];
		7'd31: mult_in_b[7] = ker_reg[7];
		7'd32: mult_in_b[7] = ker_reg[7];
		7'd33: mult_in_b[7] = ker_reg[7];
		7'd34: mult_in_b[7] = ker_reg[7];
		7'd35: mult_in_b[7] = ker_reg[7];
		7'd36: mult_in_b[7] = ker_reg[7];
		7'd39: mult_in_b[7] = weight_reg[3];
		7'd57: mult_in_b[7] = ker_reg[7];
		7'd58: mult_in_b[7] = ker_reg[7];
		7'd59: mult_in_b[7] = ker_reg[7];
		7'd60: mult_in_b[7] = ker_reg[7];
		7'd61: mult_in_b[7] = ker_reg[7];
		7'd62: mult_in_b[7] = ker_reg[7];
		7'd63: mult_in_b[7] = ker_reg[7];
		7'd64: mult_in_b[7] = ker_reg[7];
		7'd65: mult_in_b[7] = ker_reg[7];
		7'd66: mult_in_b[7] = ker_reg[7];
		7'd67: mult_in_b[7] = ker_reg[7];
		7'd68: mult_in_b[7] = ker_reg[7];
		7'd69: mult_in_b[7] = ker_reg[7];
		7'd70: mult_in_b[7] = ker_reg[7];
		7'd71: mult_in_b[7] = ker_reg[7];
		7'd72: mult_in_b[7] = ker_reg[7];
		7'd75: mult_in_b[7] = weight_reg[3];
		default: mult_in_b[7] = 0;
	endcase
end
always @(*) begin
	mult_out[7] = mult_in_a[7] * mult_in_b[7];
end

always @(*) begin
	case (global_cnt)
		7'd21: mult_in_a[8] = img_reg[14];
		7'd22: mult_in_a[8] = img_reg[15];
		7'd23: mult_in_a[8] = img_reg[16];
		7'd24: mult_in_a[8] = img_reg[17];
		7'd25: mult_in_a[8] = img_reg[20];
		7'd26: mult_in_a[8] = img_reg[21];
		7'd27: mult_in_a[8] = img_reg[22];
		7'd28: mult_in_a[8] = img_reg[23];
		7'd29: mult_in_a[8] = img_reg[26];
		7'd30: mult_in_a[8] = img_reg[27];
		7'd31: mult_in_a[8] = img_reg[28];
		7'd32: mult_in_a[8] = img_reg[29];
		7'd33: mult_in_a[8] = img_reg[32];
		7'd34: mult_in_a[8] = img_reg[33];
		7'd35: mult_in_a[8] = img_reg[34];
		7'd36: mult_in_a[8] = img_reg[35];
		7'd57: mult_in_a[8] = img_reg[14];
		7'd58: mult_in_a[8] = img_reg[15];
		7'd59: mult_in_a[8] = img_reg[16];
		7'd60: mult_in_a[8] = img_reg[17];
		7'd61: mult_in_a[8] = img_reg[20];
		7'd62: mult_in_a[8] = img_reg[21];
		7'd63: mult_in_a[8] = img_reg[22];
		7'd64: mult_in_a[8] = img_reg[23];
		7'd65: mult_in_a[8] = img_reg[26];
		7'd66: mult_in_a[8] = img_reg[27];
		7'd67: mult_in_a[8] = img_reg[28];
		7'd68: mult_in_a[8] = img_reg[29];
		7'd69: mult_in_a[8] = img_reg[32];
		7'd70: mult_in_a[8] = img_reg[33];
		7'd71: mult_in_a[8] = img_reg[34];
		7'd72: mult_in_a[8] = img_reg[35];
		default: mult_in_a[8] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd21: mult_in_b[8] = ker_reg[8];
		7'd22: mult_in_b[8] = ker_reg[8];
		7'd23: mult_in_b[8] = ker_reg[8];
		7'd24: mult_in_b[8] = ker_reg[8];
		7'd25: mult_in_b[8] = ker_reg[8];
		7'd26: mult_in_b[8] = ker_reg[8];
		7'd27: mult_in_b[8] = ker_reg[8];
		7'd28: mult_in_b[8] = ker_reg[8];
		7'd29: mult_in_b[8] = ker_reg[8];
		7'd30: mult_in_b[8] = ker_reg[8];
		7'd31: mult_in_b[8] = ker_reg[8];
		7'd32: mult_in_b[8] = ker_reg[8];
		7'd33: mult_in_b[8] = ker_reg[8];
		7'd34: mult_in_b[8] = ker_reg[8];
		7'd35: mult_in_b[8] = ker_reg[8];
		7'd36: mult_in_b[8] = ker_reg[8];
		7'd57: mult_in_b[8] = ker_reg[8];
		7'd58: mult_in_b[8] = ker_reg[8];
		7'd59: mult_in_b[8] = ker_reg[8];
		7'd60: mult_in_b[8] = ker_reg[8];
		7'd61: mult_in_b[8] = ker_reg[8];
		7'd62: mult_in_b[8] = ker_reg[8];
		7'd63: mult_in_b[8] = ker_reg[8];
		7'd64: mult_in_b[8] = ker_reg[8];
		7'd65: mult_in_b[8] = ker_reg[8];
		7'd66: mult_in_b[8] = ker_reg[8];
		7'd67: mult_in_b[8] = ker_reg[8];
		7'd68: mult_in_b[8] = ker_reg[8];
		7'd69: mult_in_b[8] = ker_reg[8];
		7'd70: mult_in_b[8] = ker_reg[8];
		7'd71: mult_in_b[8] = ker_reg[8];
		7'd72: mult_in_b[8] = ker_reg[8];
		default: mult_in_b[8] = 0;
	endcase
end
always @(*) begin
	mult_out[8] = mult_in_a[8] * mult_in_b[8];
end

always @(posedge gated_fm_clk) begin
	fm_factor <= next_fm_factor;
end
always @(*) begin
	next_fm_factor = mult_out[0] + mult_out[1] + mult_out[2] + mult_out[3] + mult_out[4] + mult_out[5] + mult_out[6] + mult_out[7] + mult_out[8];
end
always @(*) begin
	sleep_fm = cg_en && ((global_cnt > 0 && global_cnt < 21) || (global_cnt > 37 && global_cnt < 57) || (global_cnt > 73));
end
GATED_OR CG_FM (.CLOCK(clk), .SLEEP_CTRL(sleep_fm),  .RST_N(rst_n), .CLOCK_GATED(gated_fm_clk));
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(*) begin
	case (global_cnt)
		7'd22: div_in_a = fm_factor;
		7'd23: div_in_a = fm_factor;
		7'd24: div_in_a = fm_factor;
		7'd25: div_in_a = fm_factor;
		7'd26: div_in_a = fm_factor;
		7'd27: div_in_a = fm_factor;
		7'd28: div_in_a = fm_factor;
		7'd29: div_in_a = fm_factor;
		7'd30: div_in_a = fm_factor;
		7'd31: div_in_a = fm_factor;
		7'd32: div_in_a = fm_factor;
		7'd33: div_in_a = fm_factor;
		7'd34: div_in_a = fm_factor;
		7'd35: div_in_a = fm_factor;
		7'd36: div_in_a = fm_factor;
		7'd37: div_in_a = fm_factor;
		7'd38: div_in_a = fc[0];
		7'd39: div_in_a = fc[1];
		7'd40: div_in_a = fc[2];
		7'd41: div_in_a = fc[3];
		7'd58: div_in_a = fm_factor;
		7'd59: div_in_a = fm_factor;
		7'd60: div_in_a = fm_factor;
		7'd61: div_in_a = fm_factor;
		7'd62: div_in_a = fm_factor;
		7'd63: div_in_a = fm_factor;
		7'd64: div_in_a = fm_factor;
		7'd65: div_in_a = fm_factor;
		7'd66: div_in_a = fm_factor;
		7'd67: div_in_a = fm_factor;
		7'd68: div_in_a = fm_factor;
		7'd69: div_in_a = fm_factor;
		7'd70: div_in_a = fm_factor;
		7'd71: div_in_a = fm_factor;
		7'd72: div_in_a = fm_factor;
		7'd73: div_in_a = fm_factor;
		7'd74: div_in_a = fc[0];
		7'd75: div_in_a = fc[1];
		7'd76: div_in_a = fc[2];
		7'd77: div_in_a = fc[3];
		default: div_in_a = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd22: div_in_b = 'd2295;
		7'd23: div_in_b = 'd2295;
		7'd24: div_in_b = 'd2295;
		7'd25: div_in_b = 'd2295;
		7'd26: div_in_b = 'd2295;
		7'd27: div_in_b = 'd2295;
		7'd28: div_in_b = 'd2295;
		7'd29: div_in_b = 'd2295;
		7'd30: div_in_b = 'd2295;
		7'd31: div_in_b = 'd2295;
		7'd32: div_in_b = 'd2295;
		7'd33: div_in_b = 'd2295;
		7'd34: div_in_b = 'd2295;
		7'd35: div_in_b = 'd2295;
		7'd36: div_in_b = 'd2295;
		7'd37: div_in_b = 'd2295;
		7'd38: div_in_b = 'd510;
		7'd39: div_in_b = 'd510;
		7'd40: div_in_b = 'd510;
		7'd41: div_in_b = 'd510;
		7'd58: div_in_b = 'd2295;
		7'd59: div_in_b = 'd2295;
		7'd60: div_in_b = 'd2295;
		7'd61: div_in_b = 'd2295;
		7'd62: div_in_b = 'd2295;
		7'd63: div_in_b = 'd2295;
		7'd64: div_in_b = 'd2295;
		7'd65: div_in_b = 'd2295;
		7'd66: div_in_b = 'd2295;
		7'd67: div_in_b = 'd2295;
		7'd68: div_in_b = 'd2295;
		7'd69: div_in_b = 'd2295;
		7'd70: div_in_b = 'd2295;
		7'd71: div_in_b = 'd2295;
		7'd72: div_in_b = 'd2295;
		7'd73: div_in_b = 'd2295;
		7'd74: div_in_b = 'd510;
		7'd75: div_in_b = 'd510;
		7'd76: div_in_b = 'd510;
		7'd77: div_in_b = 'd510;
		default: div_in_b = 0;
	endcase
end
always @(*) begin
	div_out = div_in_a / div_in_b;
end

generate
    for (ii = 0; ii < 16; ii = ii + 1) begin: gated_fm8_reg_block
        always @(posedge gated_fm8_clk[ii]) begin
            if (global_cnt == ii + 'd22 || global_cnt == ii + 'd58) fm8[ii] <= div_out;
            else fm8[ii] <= fm8[ii]; 
        end
    end
endgenerate
always @(*) begin
	for (i = 0; i < 16; i = i + 1)begin
		sleep_fm8[i] = (cg_en && (global_cnt != i + 'd22 && global_cnt != i + 'd58));
	end
end
GATED_OR CG_FM8_0  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[0]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[0]));
GATED_OR CG_FM8_1  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[1]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[1]));
GATED_OR CG_FM8_2  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[2]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[2]));
GATED_OR CG_FM8_3  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[3]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[3]));
GATED_OR CG_FM8_4  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[4]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[4]));
GATED_OR CG_FM8_5  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[5]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[5]));
GATED_OR CG_FM8_6  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[6]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[6]));
GATED_OR CG_FM8_7  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[7]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[7]));
GATED_OR CG_FM8_8  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[8]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[8]));
GATED_OR CG_FM8_9  (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[9]),  .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[9]));
GATED_OR CG_FM8_10 (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[10]), .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[10]));
GATED_OR CG_FM8_11 (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[11]), .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[11]));
GATED_OR CG_FM8_12 (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[12]), .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[12]));
GATED_OR CG_FM8_13 (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[13]), .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[13]));
GATED_OR CG_FM8_14 (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[14]), .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[14]));
GATED_OR CG_FM8_15 (.CLOCK(clk), .SLEEP_CTRL(sleep_fm8[15]), .RST_N(rst_n), .CLOCK_GATED(gated_fm8_clk[15]));
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(*) begin
	case (global_cnt)
		7'd28: compare[0] = fm8[0];
		7'd30: compare[0] = fm8[2];
		7'd36: compare[0] = fm8[8];
		7'd38: compare[0] = fm8[10];
		7'd64: compare[0] = fm8[0];
		7'd66: compare[0] = fm8[2];
		7'd72: compare[0] = fm8[8];
		7'd74: compare[0] = fm8[10];
		default: compare[0] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd28: compare[1] = fm8[1];
		7'd30: compare[1] = fm8[3];
		7'd36: compare[1] = fm8[9];
		7'd38: compare[1] = fm8[11];
		7'd64: compare[1] = fm8[1];
		7'd66: compare[1] = fm8[3];
		7'd72: compare[1] = fm8[9];
		7'd74: compare[1] = fm8[11];
		default: compare[1] = 0;
	endcase
end
always @(*) begin
	if(compare[0] > compare[1]) bigger[0] = compare[0];
	else bigger[0] = compare[1];
end

always @(*) begin
	case (global_cnt)
		7'd28: compare[2] = fm8[4];
		7'd30: compare[2] = fm8[6];
		7'd36: compare[2] = fm8[12];
		7'd38: compare[2] = fm8[14];
		7'd64: compare[2] = fm8[4];
		7'd66: compare[2] = fm8[6];
		7'd72: compare[2] = fm8[12];
		7'd74: compare[2] = fm8[14];
		default: compare[2] = 0;
	endcase
end
always @(*) begin
	case (global_cnt)
		7'd28: compare[3] = fm8[5];
		7'd30: compare[3] = fm8[7];
		7'd36: compare[3] = fm8[13];
		7'd38: compare[3] = fm8[15];
		7'd64: compare[3] = fm8[5];
		7'd66: compare[3] = fm8[7];
		7'd72: compare[3] = fm8[13];
		7'd74: compare[3] = fm8[15];
		default: compare[3] = 0;
	endcase
end
always @(*) begin
	if(compare[2] > compare[3]) bigger[1] = compare[2];
	else bigger[1] = compare[3];
end

always @(*) begin
	if(bigger[0] > bigger[1]) much_bigger = bigger[0];
	else much_bigger = bigger[1];
end

generate
    for(ii = 0; ii < 4; ii = ii + 1) begin
        always @(posedge gated_mp_clk[ii]) begin
            mp[ii] <= next_mp[ii];
        end
    end
endgenerate
always @(*) begin
	sleep_mp[0] = cg_en && (global_cnt != 'd28 && global_cnt != 'd64);
	sleep_mp[1] = cg_en && (global_cnt != 'd30 && global_cnt != 'd66);
	sleep_mp[2] = cg_en && (global_cnt != 'd36 && global_cnt != 'd72);
	sleep_mp[3] = cg_en && (global_cnt != 'd38 && global_cnt != 'd74);
end
GATED_OR GATED_MP_0 (.CLOCK(clk), .SLEEP_CTRL(sleep_mp[0]), .RST_N(rst_n), .CLOCK_GATED(gated_mp_clk[0]));
GATED_OR GATED_MP_1 (.CLOCK(clk), .SLEEP_CTRL(sleep_mp[1]), .RST_N(rst_n), .CLOCK_GATED(gated_mp_clk[1]));
GATED_OR GATED_MP_2 (.CLOCK(clk), .SLEEP_CTRL(sleep_mp[2]), .RST_N(rst_n), .CLOCK_GATED(gated_mp_clk[2]));
GATED_OR GATED_MP_3 (.CLOCK(clk), .SLEEP_CTRL(sleep_mp[3]), .RST_N(rst_n), .CLOCK_GATED(gated_mp_clk[3]));

always @(*) begin
	case (global_cnt)
		7'd28: begin
			next_mp[0] = much_bigger;
			next_mp[1] = mp[1];
			next_mp[2] = mp[2];
			next_mp[3] = mp[3];
		end
		7'd30: begin
			next_mp[0] = mp[0];
			next_mp[1] = much_bigger;
			next_mp[2] = mp[2];
			next_mp[3] = mp[3];
		end
		7'd36: begin
			next_mp[0] = mp[0];
			next_mp[1] = mp[1];
			next_mp[2] = much_bigger;
			next_mp[3] = mp[3];
		end
		7'd38: begin
			next_mp[0] = mp[0];
			next_mp[1] = mp[1];
			next_mp[2] = mp[2];
			next_mp[3] = much_bigger;
		end
		7'd64: begin
			next_mp[0] = much_bigger;
			next_mp[1] = mp[1];
			next_mp[2] = mp[2];
			next_mp[3] = mp[3];
		end
		7'd66: begin
			next_mp[0] = mp[0];
			next_mp[1] = much_bigger;
			next_mp[2] = mp[2];
			next_mp[3] = mp[3];
		end
		7'd72: begin
			next_mp[0] = mp[0];
			next_mp[1] = mp[1];
			next_mp[2] = much_bigger;
			next_mp[3] = mp[3];
		end
		7'd74: begin
			next_mp[0] = mp[0];
			next_mp[1] = mp[1];
			next_mp[2] = mp[2];
			next_mp[3] = much_bigger;
		end
		default: begin
			next_mp[0] = mp[0];
			next_mp[1] = mp[1];
			next_mp[2] = mp[2];
			next_mp[3] = mp[3];
		end
	endcase
end
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
generate
    for (ii = 0; ii < 4; ii = ii + 1) begin: gated_fc_reg_block
        always @(posedge gated_fc_clk[ii]) begin
            fc[ii] <= next_fc[ii];
        end
    end
endgenerate
always @(*) begin
	sleep_fc[0] = cg_en && (global_cnt != 'd37 && global_cnt != 'd73);
	sleep_fc[1] = cg_en && (global_cnt != 'd37 && global_cnt != 'd73);
	sleep_fc[2] = cg_en && (global_cnt != 'd39 && global_cnt != 'd75);
	sleep_fc[3] = cg_en && (global_cnt != 'd39 && global_cnt != 'd75);
end
GATED_OR GATED_FC_0 (.CLOCK(clk), .SLEEP_CTRL(sleep_fc[0]), .RST_N(rst_n), .CLOCK_GATED(gated_fc_clk[0]));
GATED_OR GATED_FC_1 (.CLOCK(clk), .SLEEP_CTRL(sleep_fc[1]), .RST_N(rst_n), .CLOCK_GATED(gated_fc_clk[1]));
GATED_OR GATED_FC_2 (.CLOCK(clk), .SLEEP_CTRL(sleep_fc[2]), .RST_N(rst_n), .CLOCK_GATED(gated_fc_clk[2]));
GATED_OR GATED_FC_3 (.CLOCK(clk), .SLEEP_CTRL(sleep_fc[3]), .RST_N(rst_n), .CLOCK_GATED(gated_fc_clk[3]));

always @(*) begin
	case (global_cnt)
		7'd37: begin
			next_fc[0] = mult_out[0] + mult_out[1];
			next_fc[1] = mult_out[2] + mult_out[3];
			next_fc[2] = fc[2];
			next_fc[3] = fc[3];
		end
		7'd39: begin
			next_fc[0] = fc[0];
			next_fc[1] = fc[1];
			next_fc[2] = mult_out[4] + mult_out[5];
			next_fc[3] = mult_out[6] + mult_out[7];
		end
		7'd73: begin
			next_fc[0] = mult_out[0] + mult_out[1];
			next_fc[1] = mult_out[2] + mult_out[3];
			next_fc[2] = fc[2];
			next_fc[3] = fc[3];
		end
		7'd75: begin
			next_fc[0] = fc[0];
			next_fc[1] = fc[1];
			next_fc[2] = mult_out[4] + mult_out[5];
			next_fc[3] = mult_out[6] + mult_out[7];
		end
		default: begin
			next_fc[0] = fc[0];
			next_fc[1] = fc[1];
			next_fc[2] = fc[2];
			next_fc[3] = fc[3];
		end
	endcase
end

generate
    for (ii = 0; ii < 4; ii = ii + 1) begin: gated_enc1_block
        always @(posedge gated_enc1_clk[ii] or negedge rst_n) begin
            if (!rst_n) enc1[ii] <= 0;
            else if (global_cnt == 7'd38 + ii) enc1[ii] <= div_out;
            else enc1[ii] <= enc1[ii];
        end
    end
endgenerate
always @(*) begin
	for(i=0; i<4; i=i+1)begin
		sleep_enc1[i] = cg_en && (global_cnt != i + 'd38);
	end
end
GATED_OR GATED_ENC1_0 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc1[0]), .RST_N(rst_n), .CLOCK_GATED(gated_enc1_clk[0]));
GATED_OR GATED_ENC1_1 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc1[1]), .RST_N(rst_n), .CLOCK_GATED(gated_enc1_clk[1]));
GATED_OR GATED_ENC1_2 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc1[2]), .RST_N(rst_n), .CLOCK_GATED(gated_enc1_clk[2]));
GATED_OR GATED_ENC1_3 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc1[3]), .RST_N(rst_n), .CLOCK_GATED(gated_enc1_clk[3]));

generate
    for (ii = 0; ii < 4; ii = ii + 1) begin: gated_enc2_block
        always @(posedge gated_enc2_clk[ii] or negedge rst_n) begin
            if (!rst_n) enc2[ii] <= 0;
            else if (global_cnt == 7'd74 + ii) enc2[ii] <= div_out;
            else enc2[ii] <= enc2[ii];
        end
    end
endgenerate
always @(*) begin
	for(i=0; i<4; i=i+1)begin
		sleep_enc2[i] = cg_en && (global_cnt != i + 'd74);
	end
end
GATED_OR GATED_ENC2_0 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc2[0]), .RST_N(rst_n), .CLOCK_GATED(gated_enc2_clk[0]));
GATED_OR GATED_ENC2_1 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc2[1]), .RST_N(rst_n), .CLOCK_GATED(gated_enc2_clk[1]));
GATED_OR GATED_ENC2_2 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc2[2]), .RST_N(rst_n), .CLOCK_GATED(gated_enc2_clk[2]));
GATED_OR GATED_ENC2_3 (.CLOCK(clk), .SLEEP_CTRL(sleep_enc2[3]), .RST_N(rst_n), .CLOCK_GATED(gated_enc2_clk[3]));

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(*) begin
	sub_out[0] = sub_in_a[0] - sub_in_b[0];
	sub_out[1] = sub_in_a[1] - sub_in_b[1];
	sub_out[2] = sub_in_a[2] - sub_in_b[2];
	sub_out[3] = sub_in_a[3] - sub_in_b[3];
end
always @(*) begin
	if(enc1[0] > enc2[0]) begin
		sub_in_a[0] = enc1[0];
		sub_in_b[0] = enc2[0];
	end 
	else begin
		sub_in_a[0] = enc2[0];
		sub_in_b[0] = enc1[0];
	end
end
always @(*) begin
	if(enc1[1] > enc2[1]) begin
		sub_in_a[1] = enc1[1];
		sub_in_b[1] = enc2[1];
	end 
	else begin
		sub_in_a[1] = enc2[1];
		sub_in_b[1] = enc1[1];
	end
end
always @(*) begin
	if(enc1[2] > enc2[2]) begin
		sub_in_a[2] = enc1[2];
		sub_in_b[2] = enc2[2];
	end 
	else begin
		sub_in_a[2] = enc2[2];
		sub_in_b[2] = enc1[2];
	end
end
always @(*) begin
	if(enc1[3] > enc2[3]) begin
		sub_in_a[3] = enc1[3];
		sub_in_b[3] = enc2[3];
	end 
	else begin
		sub_in_a[3] = enc2[3];
		sub_in_b[3] = enc1[3];
	end
end
always @(*) begin
	if(global_cnt == 7'd78) L1 = sub_out[0] + sub_out[1] + sub_out[2] + sub_out[3];
	else L1 = 0;
end

//==============================================//
//                  output                      //
//==============================================//
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) out_valid <= 0;
	else begin
		if(global_cnt == 7'd78) out_valid <= 1;
		else out_valid <= 0;
	end
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) out_data <= 0;
	else begin
		if(global_cnt == 7'd78) begin
			if(L1 >= 16) out_data <= L1;
			else out_data <= 0;
		end
		else out_data <= 0;
	end
end

endmodule