module Handshake_syn #(parameter WIDTH=32) (
    sclk,
    dclk,
    rst_n,
    sready,
    din,
    dbusy,
    sidle,
    dvalid,
    dout,

    clk1_handshake_flag1,
    clk1_handshake_flag2,
    clk1_handshake_flag3,
    clk1_handshake_flag4,

    handshake_clk2_flag1,
    handshake_clk2_flag2,
    handshake_clk2_flag3,
    handshake_clk2_flag4
);

input sclk, dclk;
input rst_n;
input sready;
input [WIDTH-1:0] din;
input dbusy;
output reg sidle;
output reg dvalid;
output reg [WIDTH-1:0] dout;

// You can change the input / output of the custom flag ports
input clk1_handshake_flag1;
input clk1_handshake_flag2;
output clk1_handshake_flag3;
output clk1_handshake_flag4;

input handshake_clk2_flag1;
input handshake_clk2_flag2;
output handshake_clk2_flag3;
output handshake_clk2_flag4;

//==================================
//            reg & wire
//==================================
// Remember:
//   Don't modify the signal name
reg sreq;
wire dreq;
reg dack;
wire sack;

reg [WIDTH-1:0] data, datasyn;
reg delay_out_valid, delay_dreq;
reg delay1_dreq, delay2_dreq;
reg delay1_dbusy, delay2_dbusy;
//==================================
//              Design
//==================================
always @(posedge sclk or negedge rst_n) begin
    if(!rst_n) sreq <= 0;
    else begin
        if(sready) sreq <= 1;
        else sreq <= 0; 
    end
end
always @(posedge sclk or negedge rst_n) begin
    if(!rst_n) delay_out_valid <= 0;
    else begin
        if(sready) delay_out_valid <= 1;
        else delay_out_valid <= 0;
    end
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) delay_dreq <= 0;
    else begin
        if(dreq) delay_dreq <= 1;
        else delay_dreq <= 0;
    end
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) delay1_dreq <= 0;
    else delay1_dreq <= delay_dreq;
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) delay2_dreq <= 0;
    else delay2_dreq <= delay1_dreq;
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) delay1_dbusy <= 0;
    else delay1_dbusy <= dbusy;
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) delay2_dbusy <= 0;
    else delay2_dbusy <= delay1_dbusy;
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) dack <= 0;
    else begin
        if(dbusy | delay1_dbusy | delay2_dbusy) dack <= 1;
        else if (!dreq) dack <= 0;
    end
end

always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) dvalid <= 0;
    else begin
        if(dbusy || dack) dvalid <= 0;
        else if (delay2_dreq) dvalid <= 1;
    end
end
always @(*) begin
    if(!sack & !sreq) sidle = 1;
    else sidle = 0;
end
//==================================
//          Data Storage 
//==================================
always @(posedge sclk or negedge rst_n) begin
    if(!rst_n) data <= 0;
    else begin
        if(delay_out_valid) data <= din;
        else data <= data;
    end
end
always @(posedge dclk or negedge rst_n) begin
    if(!rst_n) dout <= 0;
    else begin
        if(delay2_dreq) dout <= datasyn;
        else dout <= dout; 
    end
end
//==================================
//        NDFF Instantiate 
//==================================
NDFF_syn inst_req(.D(sreq), .Q(dreq), .clk(dclk), .rst_n(rst_n));
NDFF_syn inst_ack(.D(dack), .Q(sack), .clk(sclk), .rst_n(rst_n));
NDFF_BUS_syn #(WIDTH) data_syn(.D(data),.Q(datasyn),.clk(dclk),.rst_n(rst_n));
endmodule