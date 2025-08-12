module CLK_1_MODULE (
    clk,
    rst_n,
    in_valid,
    seed_in,
    out_idle,
    out_valid,
    seed_out,

    clk1_handshake_flag1,
    clk1_handshake_flag2,
    clk1_handshake_flag3,
    clk1_handshake_flag4
);

input clk;
input rst_n;
input in_valid;
input [31:0] seed_in;
input out_idle;
output reg out_valid;
output reg [31:0] seed_out;

// You can change the input / output of the custom flag ports
input clk1_handshake_flag1;
input clk1_handshake_flag2;
output clk1_handshake_flag3;
output clk1_handshake_flag4;
// reg [31:0] seed_reg[0:255];
// reg [7:0] ptr;
// reg [7:0] input_cnt;
// integer i;

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         for (i=0; i<256; i=i+1) begin
//             seed_reg[i] <= 0;
//         end
//     end
//     else begin
//         if(in_valid) seed_reg[ptr] <= seed_in;
//         else if(out_valid) begin
//             seed_reg[255] <= 0;
//             for (i=0; i<255; i=i+1) begin
//                 seed_reg[i] <= seed_reg[i+1];
//             end
//         end
//         else if (&input_cnt) begin
//             for (i=0; i<256; i=i+1) begin
//                 seed_reg[i] <= 0;
//             end
//         end
//         else seed_reg <= seed_reg;
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         ptr <= 0;
//     end
//     else begin
//         if(in_valid) ptr <= ptr + 1;
//         else if (out_valid) ptr <= ptr - 1;
//         else if (&input_cnt) ptr <= 0;
//         else ptr <= ptr;
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)  input_cnt <= 0;
//     else begin
//         if(in_valid) input_cnt <= input_cnt + 1;
//         else if (&input_cnt) input_cnt <= 0;
//         else input_cnt <= input_cnt;
//     end
// end
// reg postpone;
// reg [31:0] seed_reg;
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) begin
//         seed_reg <= 0;
//     end
//     else begin
//         if(in_valid) seed_reg <= seed_in;
//     end
// end
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) postpone <= 0;
//     else postpone <= in_valid;
// end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_valid <= 0;
    else begin
        if(in_valid) out_valid <= 1;
        else out_valid <= 0;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) seed_out <= 0;
    else begin
        if(in_valid) seed_out <= seed_in;
        else seed_out <= seed_out;
    end
end
endmodule

module CLK_2_MODULE (
    clk,
    rst_n,
    in_valid,
    fifo_full,
    seed,
    out_valid,
    rand_num,
    busy,

    handshake_clk2_flag1,
    handshake_clk2_flag2,
    handshake_clk2_flag3,
    handshake_clk2_flag4,

    clk2_fifo_flag1,
    clk2_fifo_flag2,
    clk2_fifo_flag3,
    clk2_fifo_flag4
);

input clk;
input rst_n;
input in_valid;
input fifo_full;
input [31:0] seed;
output out_valid;
output [31:0] rand_num;
output busy;

// reg [3:0] ptr_high; 
// reg [3:0] ptr_low;

// You can change the input / output of the custom flag ports
input handshake_clk2_flag1;
input handshake_clk2_flag2;
output handshake_clk2_flag3;
output handshake_clk2_flag4;

input clk2_fifo_flag1;
input clk2_fifo_flag2;
output clk2_fifo_flag3;
output clk2_fifo_flag4;
parameter IDLE = 2'd0;
parameter CAL = 2'd1;
parameter OUT = 2'd2;

integer i;
reg [1:0] cs, ns;
reg [31:0] stage0, stage1, stage2, stage3;
reg delay_in_valid;
// reg [7:0] ptr;
reg [7:0] cal_cnt;
// reg [31:0] cushion[0:255];
// reg cal_flag;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cs <= IDLE;
    else cs <= ns;
end

always @(*) begin
    case (cs)
        IDLE: begin
            if(in_valid) ns = CAL;
            else ns = IDLE;
        end
        CAL: begin
            if(!fifo_full) ns = OUT;
            else ns = CAL;
        end
        OUT: begin
            if(&cal_cnt) ns = IDLE;
            else ns = CAL;
        end
        default : ns = cs;
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cal_cnt <= 0;
    else begin
        if (cs == OUT) cal_cnt <= cal_cnt + 1;
        else cal_cnt <= cal_cnt;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) delay_in_valid <= 0;
    else delay_in_valid <= in_valid;
end
// reg [31:0] cushion_0 [0:15];
// reg [31:0] cushion_1 [0:15];
// reg [31:0] cushion_2 [0:15];
// reg [31:0] cushion_3 [0:15];
// reg [31:0] cushion_4 [0:15];
// reg [31:0] cushion_5 [0:15];
// reg [31:0] cushion_6 [0:15];
// reg [31:0] cushion_7 [0:15];
// reg [31:0] cushion_8 [0:15];
// reg [31:0] cushion_9 [0:15];
// reg [31:0] cushion_10 [0:15];
// reg [31:0] cushion_11 [0:15];
// reg [31:0] cushion_12 [0:15];
// reg [31:0] cushion_13 [0:15];
// reg [31:0] cushion_14 [0:15];
// reg [31:0] cushion_15 [0:15];
// // reg [31:0] rand_num_int;
// reg [31:0] rand_num_0, rand_num_1, rand_num_2, rand_num_3;
// reg [31:0] rand_num_4, rand_num_5, rand_num_6, rand_num_7;
// reg [31:0] rand_num_8, rand_num_9, rand_num_10, rand_num_11;
// reg [31:0] rand_num_12, rand_num_13, rand_num_14, rand_num_15;

// always @(posedge clk or negedge rst_n) begin
//     if (!rst_n) begin
//         for (i = 0; i < 16; i = i + 1) begin
//             cushion_0[i] <= 0; cushion_1[i] <= 0; cushion_2[i] <= 0; cushion_3[i] <= 0;
//             cushion_4[i] <= 0; cushion_5[i] <= 0; cushion_6[i] <= 0; cushion_7[i] <= 0;
//             cushion_8[i] <= 0; cushion_9[i] <= 0; cushion_10[i] <= 0; cushion_11[i] <= 0;
//             cushion_12[i] <= 0; cushion_13[i] <= 0; cushion_14[i] <= 0; cushion_15[i] <= 0;
//         end
//     end else begin
//         if (cs == IDLE) begin
//             for (i = 0; i < 16; i = i + 1) begin
//                 cushion_0[i] <= 0; cushion_1[i] <= 0; cushion_2[i] <= 0; cushion_3[i] <= 0;
//                 cushion_4[i] <= 0; cushion_5[i] <= 0; cushion_6[i] <= 0; cushion_7[i] <= 0;
//                 cushion_8[i] <= 0; cushion_9[i] <= 0; cushion_10[i] <= 0; cushion_11[i] <= 0;
//                 cushion_12[i] <= 0; cushion_13[i] <= 0; cushion_14[i] <= 0; cushion_15[i] <= 0;
//             end
//         end else if (cs == CAL) begin
//             case (cal_cnt[7:4])
//                 4'd0: cushion_0[cal_cnt[3:0]] <= stage3;
//                 4'd1: cushion_1[cal_cnt[3:0]] <= stage3;
//                 4'd2: cushion_2[cal_cnt[3:0]] <= stage3;
//                 4'd3: cushion_3[cal_cnt[3:0]] <= stage3;
//                 4'd4: cushion_4[cal_cnt[3:0]] <= stage3;
//                 4'd5: cushion_5[cal_cnt[3:0]] <= stage3;
//                 4'd6: cushion_6[cal_cnt[3:0]] <= stage3;
//                 4'd7: cushion_7[cal_cnt[3:0]] <= stage3;
//                 4'd8: cushion_8[cal_cnt[3:0]] <= stage3;
//                 4'd9: cushion_9[cal_cnt[3:0]] <= stage3;
//                 4'd10: cushion_10[cal_cnt[3:0]] <= stage3;
//                 4'd11: cushion_11[cal_cnt[3:0]] <= stage3;
//                 4'd12: cushion_12[cal_cnt[3:0]] <= stage3;
//                 4'd13: cushion_13[cal_cnt[3:0]] <= stage3;
//                 4'd14: cushion_14[cal_cnt[3:0]] <= stage3;
//                 4'd15: cushion_15[cal_cnt[3:0]] <= stage3;
//             endcase
//         end
//     end
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd0)
//         rand_num_0 = cushion_0[ptr_low];
//     else
//         rand_num_0 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd1)
//         rand_num_1 = cushion_1[ptr_low];
//     else
//         rand_num_1 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd2)
//         rand_num_2 = cushion_2[ptr_low];
//     else
//         rand_num_2 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd3)
//         rand_num_3 = cushion_3[ptr_low];
//     else
//         rand_num_3 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd4)
//         rand_num_4 = cushion_4[ptr_low];
//     else
//         rand_num_4 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd5)
//         rand_num_5 = cushion_5[ptr_low];
//     else
//         rand_num_5 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd6)
//         rand_num_6 = cushion_6[ptr_low];
//     else
//         rand_num_6 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd7)
//         rand_num_7 = cushion_7[ptr_low];
//     else
//         rand_num_7 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd8)
//         rand_num_8 = cushion_8[ptr_low];
//     else
//         rand_num_8 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd9)
//         rand_num_9 = cushion_9[ptr_low];
//     else
//         rand_num_9 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd10)
//         rand_num_10 = cushion_10[ptr_low];
//     else
//         rand_num_10 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd11)
//         rand_num_11 = cushion_11[ptr_low];
//     else
//         rand_num_11 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd12)
//         rand_num_12 = cushion_12[ptr_low];
//     else
//         rand_num_12 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd13)
//         rand_num_13 = cushion_13[ptr_low];
//     else
//         rand_num_13 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd14)
//         rand_num_14 = cushion_14[ptr_low];
//     else
//         rand_num_14 = 0;
// end
// always @(*) begin
//     if (cs == OUT && !fifo_full && ptr_high == 4'd15)
//         rand_num_15 = cushion_15[ptr_low];
//     else
//         rand_num_15 = 0;
// end
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         for(i=0; i<256; i=i+1)begin
//             cushion[i] <= 0;
//         end
//     end
//     else begin
//         if(cs == IDLE) begin
//             for(i=0; i<256; i=i+1)begin
//                 cushion[i] <= 0;
//             end
//         end
//         else if(cs == CAL) cushion[cal_cnt] <= stage3;
//         else cushion <= cushion;
//     end
// end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) stage0 <= 0;
    else begin
        if(delay_in_valid) stage0 <= seed;
        else if(cs == OUT) stage0 <= stage3;
    end
end
always @(*) begin
    stage1 = stage0 ^ (stage0 << 13);
end
always @(*) begin
    stage2 = stage1 ^ (stage1 >> 17);
end
always @(*) begin    
    stage3 = stage2 ^ (stage2 << 5);
end

// wire ptr_low_full = &ptr_low;

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) begin
//         ptr_high <= 0;
//         ptr_low <= 0;
//     end
//     else begin
//         if(cs == IDLE) begin
//             ptr_high <= 0;
//             ptr_low <= 0;
//         end
//         else if(cal_flag) begin
//             ptr_high <= 0;
//             ptr_low <= 1;
//         end
//         else if(out_valid) begin
//             if(ptr_low_full) begin
//                 ptr_high <= ptr_high + 1;
//                 ptr_low <= ptr_low + 1;
//             end
//             else begin
//                 ptr_high <= ptr_high;
//                 ptr_low <= ptr_low + 1;
//             end
//         end 
//     end
// end
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) ptr <= 0;
//     else begin
//         if(cs == IDLE) ptr <= 0;
//         else if(cal_flag) ptr <= 1;
//         else if(out_valid) ptr <= ptr + 1;
//         else ptr <= ptr; 
//     end
// end
// always @(posedge clk) begin
//     if(&cal_cnt) cal_flag <= 1;
//     else cal_flag <= 0;
// end
assign busy = (in_valid & !delay_in_valid);
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) busy <= 1;
//     else begin
//         if(!fifo_full) busy <= 0; 
//         else busy <= 1;
//     end
// end

assign out_valid = (cs == OUT && !fifo_full);
// wire [31:0] inter_0, inter_1, inter_2, inter_3; 
// assign inter_0 = rand_num_0 | rand_num_1 | rand_num_2 | rand_num_3;
// assign inter_1 = rand_num_4 | rand_num_5 | rand_num_6 | rand_num_7;
// assign inter_2 = rand_num_8 | rand_num_9 | rand_num_10 | rand_num_11;
// assign inter_3 = rand_num_12 | rand_num_13 | rand_num_14 | rand_num_15;

assign rand_num = stage3;
// assign clk2_fifo_flag3 = (cs == OUT);

endmodule


module CLK_3_MODULE (
    clk,
    rst_n,
    fifo_empty,
    fifo_rdata,
    fifo_rinc,
    out_valid,
    rand_num,

    fifo_clk3_flag1,
    fifo_clk3_flag2,
    fifo_clk3_flag3,
    fifo_clk3_flag4
);

input clk;
input rst_n;
input fifo_empty;
input [31:0] fifo_rdata;
output  fifo_rinc;
output reg out_valid;
output reg [31:0] rand_num;

// You can change the input / output of the custom flag ports
input fifo_clk3_flag1;
input fifo_clk3_flag2;
output fifo_clk3_flag3;
input fifo_clk3_flag4;

parameter IDLE = 2'd0;
parameter CATCH = 2'd1;
parameter OUT = 2'd2;
reg [1:0]cs, ns;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cs <= IDLE;
    else cs <= ns;
end
always @(*) begin
    case (cs)
        IDLE: begin
            if(!fifo_empty) ns = CATCH;
            else ns = IDLE;
        end
        CATCH: ns = OUT;
        OUT: begin
            if(fifo_empty) ns = IDLE;
            else ns = CATCH;
        end
        default: ns = IDLE;
    endcase
end

assign fifo_rinc = (cs == CATCH) && !fifo_empty;
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) fifo_rinc <= 0;
//     else if(!fifo_empty) fifo_rinc <= 1;
//     else fifo_rinc <= 0; 
// end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) catch_cnt <= 0;
//     else begin
//         if(cs == IDLE) catch_cnt <= 0;
//         else if (cs == CATCH) catch_cnt <= catch_cnt + 1;
//         else catch_cnt <= catch_cnt; 
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) out_ptr <= 0;
//     else begin
//         if(cs == IDLE) out_ptr <= 0;
//         else if(cs == OUT) out_ptr <= out_ptr + 1;
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n) begin
//         for (i=0; i<256; i=i+1)begin
//             data_reg[i] <= 0;
//         end
//     end
//     else begin
//         case (cs)
//             IDLE: begin
//                 for (i=0; i<256; i=i+1)begin
//                     data_reg[i] <= 0;
//                 end
//             end
//             CATCH: data_reg[catch_cnt] <= fifo_rdata;
//             default: data_reg <= data_reg;
//         endcase
//     end
// end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_valid <= 0;
    else if (cs == OUT) out_valid <= 1;
    else out_valid <= 0;
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) rand_num <= 0;
    else if (cs == OUT) rand_num <= fifo_rdata;
    else rand_num <= 0;
end
endmodule