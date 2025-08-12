module FIFO_syn #(parameter WIDTH=32, parameter WORDS=64) (
    wclk,
    rclk,
    rst_n,
    winc,
    wdata,
    wfull,
    rinc,
    rdata,
    rempty,

    clk2_fifo_flag1,
    clk2_fifo_flag2,
    clk2_fifo_flag3,
    clk2_fifo_flag4,

    fifo_clk3_flag1,
    fifo_clk3_flag2,
    fifo_clk3_flag3,
    fifo_clk3_flag4
);

input wclk, rclk;
input rst_n;
input winc;
input [WIDTH-1:0] wdata;
output reg wfull;
input rinc;
output reg [WIDTH-1:0] rdata;
output reg rempty;

// You can change the input / output of the custom flag ports
input clk2_fifo_flag1;
input clk2_fifo_flag2;
input clk2_fifo_flag3;
output clk2_fifo_flag4;

input fifo_clk3_flag1;
input fifo_clk3_flag2;
output reg fifo_clk3_flag3;
output fifo_clk3_flag4;

wire [WIDTH-1:0] rdata_q;

// Remember: 
//   wptr and rptr should be gray coded
//   Don't modify the signal name
reg [$clog2(WORDS):0] wptr;
reg [$clog2(WORDS):0] rptr;
//============================
//        reg & wire
//============================
reg [6:0] next_w_gray, next_r_gray;
reg [6:0] next_w_bin, next_r_bin;
reg [6:0] w_bin, r_bin;
reg [5:0] waddr, raddr;
reg [6:0] wptr_rclk, rptr_wclk;
reg w_enable;
reg wfull_val, rempty_val;

//============================
//           write
//============================
//wdata
always @(*) begin
    if(!wfull & winc) w_enable = 0;
    else w_enable = 1;
end
//wptr
always @(posedge wclk or negedge rst_n) begin
    if(!rst_n)begin
        w_bin <= 0;
        wptr <= 0;
    end
    else begin
        w_bin <= next_w_bin;
        wptr <= next_w_gray;
    end
end
always @(*) next_w_bin = w_bin + (winc & !wfull);
always @(*) next_w_gray = (next_w_bin >> 1) ^ next_w_bin;
//waddr
always @(*) waddr = w_bin[5:0];

//wfull
always @(*) begin   //fake full
    if(next_w_gray == {~rptr_wclk[6:5], rptr_wclk[4:0]}) wfull_val = 1;
    else wfull_val = 0;
end
always @(posedge wclk or negedge rst_n) begin
    if(!rst_n) wfull <= 0;
    else wfull <= wfull_val;
end

//============================
//           read
//============================
//rdata
//  Add one more register stage to rdata
always @(posedge rclk) begin
    if (rinc) rdata <= rdata_q;
end
//rptr
always @(posedge rclk or negedge rst_n) begin
    if(!rst_n)begin
        r_bin <= 0;
        rptr <= 0;
    end
    else begin
        r_bin <= next_r_bin;
        rptr <= next_r_gray;
    end
end
always @(*) next_r_bin = r_bin + (rinc & !rempty);
always @(*) next_r_gray = (next_r_bin >> 1) ^ next_r_bin;
//raddr
always @(*) raddr = r_bin[5:0];

//rempty
always @(*) begin   //fake empty
    if(next_r_gray == wptr_rclk) rempty_val = 1;
    else rempty_val = 0;
end
always @(posedge rclk or negedge rst_n) begin
    if(!rst_n) rempty <= 1;
    else rempty <= rempty_val;
end

//============================
//   FIFO MEM & Synchronizer
//============================
NDFF_BUS_syn #(7) write2read(.D(wptr), .Q(wptr_rclk), .clk(rclk), .rst_n(rst_n));
NDFF_BUS_syn #(7) read2write(.D(rptr), .Q(rptr_wclk), .clk(wclk), .rst_n(rst_n));

DUAL_64X32X1BM1 u_dual_sram (
    .CKA(wclk),
    .CKB(rclk),
    .WEAN(w_enable),    // 0 for write
    .WEBN(1'b1),  //always read 
    .CSA(1'b1),
    .CSB(1'b1),
    .OEA(1'b1),
    .OEB(1'b1),
    .A0(waddr[0]),  //write
    .A1(waddr[1]),  //write
    .A2(waddr[2]),  //write
    .A3(waddr[3]),  //write
    .A4(waddr[4]),  //write
    .A5(waddr[5]),  //write
    .B0(raddr[0]),  //read
    .B1(raddr[1]),  //read
    .B2(raddr[2]),  //read
    .B3(raddr[3]),  //read
    .B4(raddr[4]),  //read
    .B5(raddr[5]),  //read
    .DIA0(wdata[0]),
    .DIA1(wdata[1]),
    .DIA2(wdata[2]),
    .DIA3(wdata[3]),
    .DIA4(wdata[4]),
    .DIA5(wdata[5]),
    .DIA6(wdata[6]),
    .DIA7(wdata[7]),
    .DIA8(wdata[8]),
    .DIA9(wdata[9]),
    .DIA10(wdata[10]),
    .DIA11(wdata[11]),
    .DIA12(wdata[12]),
    .DIA13(wdata[13]),
    .DIA14(wdata[14]),
    .DIA15(wdata[15]),
    .DIA16(wdata[16]),
    .DIA17(wdata[17]),
    .DIA18(wdata[18]),
    .DIA19(wdata[19]),
    .DIA20(wdata[20]),
    .DIA21(wdata[21]),
    .DIA22(wdata[22]),
    .DIA23(wdata[23]),
    .DIA24(wdata[24]),
    .DIA25(wdata[25]),
    .DIA26(wdata[26]),
    .DIA27(wdata[27]),
    .DIA28(wdata[28]),
    .DIA29(wdata[29]),
    .DIA30(wdata[30]),
    .DIA31(wdata[31]),
    .DIB0(1'b0),    //floating
    .DIB1(1'b0),    //floating
    .DIB2(1'b0),    //floating
    .DIB3(1'b0),    //floating
    .DIB4(1'b0),    //floating
    .DIB5(1'b0),    //floating
    .DIB6(1'b0),    //floating
    .DIB7(1'b0),    //floating
    .DIB8(1'b0),    //floating
    .DIB9(1'b0),    //floating
    .DIB10(1'b0),   //floating
    .DIB11(1'b0),   //floating
    .DIB12(1'b0),   //floating
    .DIB13(1'b0),   //floating
    .DIB14(1'b0),   //floating
    .DIB15(1'b0),   //floating
    .DIB16(1'b0),   //floating
    .DIB17(1'b0),   //floating
    .DIB18(1'b0),   //floating
    .DIB19(1'b0),   //floating
    .DIB20(1'b0),   //floating
    .DIB21(1'b0),   //floating
    .DIB22(1'b0),   //floating
    .DIB23(1'b0),   //floating
    .DIB24(1'b0),   //floating
    .DIB25(1'b0),   //floating
    .DIB26(1'b0),   //floating
    .DIB27(1'b0),   //floating
    .DIB28(1'b0),   //floating
    .DIB29(1'b0),   //floating
    .DIB30(1'b0),   //floating
    .DIB31(1'b0),   //floating
    .DOB0(rdata_q[0]),
    .DOB1(rdata_q[1]),
    .DOB2(rdata_q[2]),
    .DOB3(rdata_q[3]),
    .DOB4(rdata_q[4]),
    .DOB5(rdata_q[5]),
    .DOB6(rdata_q[6]),
    .DOB7(rdata_q[7]),
    .DOB8(rdata_q[8]),
    .DOB9(rdata_q[9]),
    .DOB10(rdata_q[10]),
    .DOB11(rdata_q[11]),
    .DOB12(rdata_q[12]),
    .DOB13(rdata_q[13]),
    .DOB14(rdata_q[14]),
    .DOB15(rdata_q[15]),
    .DOB16(rdata_q[16]),
    .DOB17(rdata_q[17]),
    .DOB18(rdata_q[18]),
    .DOB19(rdata_q[19]),
    .DOB20(rdata_q[20]),
    .DOB21(rdata_q[21]),
    .DOB22(rdata_q[22]),
    .DOB23(rdata_q[23]),
    .DOB24(rdata_q[24]),
    .DOB25(rdata_q[25]),
    .DOB26(rdata_q[26]),
    .DOB27(rdata_q[27]),
    .DOB28(rdata_q[28]),
    .DOB29(rdata_q[29]),
    .DOB30(rdata_q[30]),
    .DOB31(rdata_q[31])
); // port A for write and port B for read
endmodule
