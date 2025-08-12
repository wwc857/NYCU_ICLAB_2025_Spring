module SNN(
	// Input signals
	clk,
	rst_n,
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
input [7:0] img;
input [7:0] ker;
input [7:0] weight;

output reg out_valid;
output reg [9:0] out_data;

//==============================================//
//       parameter & integer declaration        //
//==============================================//
integer i;
genvar idx;
//==============================================//
//           reg & wire declaration             //
//==============================================//
reg [7:0] img_reg[0:35];
// reg [7:0] next_img_reg[0:35];
reg [7:0] ker_reg[0:8];
// reg [7:0] next_ker_reg[0:8];
reg [7:0] weight_reg[0:3];
// reg [7:0] next_weight_reg[0:3];
reg [6:0] main_cnt;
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
//==============================================//
//                  input                      //
//==============================================//
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) main_cnt <= 0;
	else begin
		if(!in_valid && main_cnt==0) main_cnt <= 0;
		else if (main_cnt == 'd78) main_cnt <= 0;
		else main_cnt <= main_cnt + 1; 
	end
end

// always @(posedge clk) begin
// 	for (i=0; i<36; i=i+1) begin
// 		img_reg[i] <= next_img_reg[i];
// 	end
// end

// generate
// 	for (idx=0; idx<36; idx=idx+1) begin
// 		always @(*) begin
// 			if(main_cnt == idx || main_cnt == idx + 'd36) next_img_reg[idx] = img;
// 			else next_img_reg[idx] = img_reg[idx];
// 		end
// 	end
// endgenerate
always @(posedge clk) begin
    for (i = 0; i < 36; i = i + 1) begin
        if (main_cnt == i || main_cnt == i + 36) img_reg[i] <= img;
        else img_reg[i] <= img_reg[i];
    end
end

// always @(posedge clk) begin
// 	for (i=0; i<9; i=i+1) begin
// 		ker_reg[i] <= next_ker_reg[i];
// 	end
// end

// generate
// 	for (idx=0; idx<9; idx=idx+1) begin
// 		always @(*) begin
// 			if(main_cnt == idx) next_ker_reg[idx] = ker;
// 			else next_ker_reg[idx] = ker_reg[idx];
// 		end
// 	end
// endgenerate

always @(posedge clk) begin
    for (i = 0; i < 9; i = i + 1) begin
        if (main_cnt == i) ker_reg[i] <= ker;
        else ker_reg[i] <= ker_reg[i];
    end
end

always @(posedge clk) begin
    for (i = 0; i < 4; i = i + 1) begin
        if (main_cnt == i) weight_reg[i] <= weight;
        else weight_reg[i] <= weight_reg[i];
    end
end
// always @(posedge clk) begin
// 	for (i=0; i<4; i=i+1) begin
// 		weight_reg[i] <= next_weight_reg[i];
// 	end
// end

// generate
// 	for (idx=0; idx<4; idx=idx+1) begin
// 		always @(*) begin
// 			if(main_cnt == idx) next_weight_reg[idx] = weight;
// 			else next_weight_reg[idx] = weight_reg[idx];
// 		end
// 	end
// endgenerate
//==============================================//
//                calculation                   //
//==============================================//
always @(*) begin
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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

always @(posedge clk) begin
	fm_factor <= next_fm_factor;
end
always @(*) begin
	next_fm_factor = mult_out[0] + mult_out[1] + mult_out[2] + mult_out[3] + mult_out[4] + mult_out[5] + mult_out[6] + mult_out[7] + mult_out[8];
end

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(*) begin
	case (main_cnt)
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
	case (main_cnt)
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

always @(posedge clk) begin
    for (i = 0; i < 16; i = i + 1) begin
        if (main_cnt == i + 22 || main_cnt == i + 58)
            fm8[i] <= div_out;
        else
            fm8[i] <= fm8[i];
    end
end

// always @(posedge clk) begin
// 	for (i=0; i<16; i=i+1) begin
// 		fm8[i] <= next_fm8[i];
// 	end
// end

// generate
// 	for (idx=0; idx<16; idx=idx+1) begin
// 		always @(*) begin
// 			if((main_cnt == idx + 'd22) || (main_cnt == idx + 'd58)) next_fm8[idx] = div_out;
// 			else next_fm8[idx] = fm8[idx];
// 		end
// 	end
// endgenerate
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
always @(*) begin
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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
	case (main_cnt)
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

always @(posedge clk) begin
	for (i=0; i<4; i=i+1) begin
		mp[i] <= next_mp[i];
	end
end
always @(*) begin
	case (main_cnt)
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
always @(posedge clk) begin
	for (i=0; i<4; i=i+1) begin
		fc[i] <= next_fc[i];
	end
end

always @(*) begin
	case (main_cnt)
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
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		for (i=0; i<4; i=i+1) begin
			enc1[i] <= 0;
		end
	end
	else begin
		case (main_cnt)
			7'd38: enc1[0] <= div_out;
			7'd39: enc1[1] <= div_out;
			7'd40: enc1[2] <= div_out;
			7'd41: enc1[3] <= div_out;
		endcase
	end
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		for (i=0; i<4; i=i+1) begin
			enc2[i] <= 0;
		end
	end
	else begin
		case (main_cnt)
			7'd74: enc2[0] <= div_out;
			7'd75: enc2[1] <= div_out;
			7'd76: enc2[2] <= div_out;
			7'd77: enc2[3] <= div_out;
		endcase
	end
end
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
	if(main_cnt == 7'd78) L1 = sub_out[0] + sub_out[1] + sub_out[2] + sub_out[3];
	else L1 = 0;
end

//==============================================//
//                  output                      //
//==============================================//
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) out_valid <= 0;
	else begin
		if(main_cnt == 7'd78) out_valid <= 1;
		else out_valid <= 0;
	end
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) out_data <= 0;
	else begin
		if(main_cnt == 7'd78) begin
			if(L1 >= 16) out_data <= L1;
			else out_data <= 0;
		end
		else out_data <= 0;
	end
end
endmodule