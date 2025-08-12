module HF(
    // Input signals
    input [24:0] symbol_freq,
    // Output signals
    output reg [19:0] out_encoded
);

//================================================================
//    Wire & Registers 
//================================================================
// Declare the wire/reg you would use in your circuit
// remember 
// wire for port connection and cont. assignment
// reg for proc. assignment
parameter A = 5'b00001; 
parameter B = 5'b00010; 
parameter C = 5'b00100; 
parameter D = 5'b01000; 
parameter E = 5'b10000; 
wire [9:0] id_freq[4:0]; //4 for E and 0 for A
reg [9:0] network0[0:4][4:0]; // [layer][element]  
reg [10:0] network1[0:1][3:0]; // [layer][element] 
reg [11:0] network2[0:1][2:0]; // [layer][element] 
reg [12:0] network3[0:1][1:0]; // [layer][element] 
reg [3:0] code[1:4][4:0]; // [coding phase][element] 4 for E and 0 for A
reg [1:0] code_en[0:3][0:4]; //enable [phase][element]
//reg [1:0] code_tr[0:3][0:4]; //truncate [phase][element]
wire [5:0] node6;
wire [6:0] node7;
wire [7:0] node8;
wire [4:0] id6, id7, id8;
wire [10:0] id_node6;
wire [11:0] id_node7;
wire [12:0] id_node8;
wire [3:0] code_init_A, code_init_B, code_init_C, code_init_D, code_init_E;
//wire [1:0] coden_init_A, coden_init_B, coden_init_C, coden_init_D, coden_init_E;
//wire [1:0] codet_init_A, codet_init_B, codet_init_C, codet_init_D, codet_init_E;
//================================================================
//    DESIGN
//================================================================

//=================ID Concat==================
assign id_freq[0] = {symbol_freq[24:20], A};
assign id_freq[1] = {symbol_freq[19:15], B};
assign id_freq[2] = {symbol_freq[14:10], C};
assign id_freq[3] = {symbol_freq[9:5], D};
assign id_freq[4] = {symbol_freq[4:0], E};

//=================sorting phase0==================    
//layer 0
always @(*) begin
    network0[0][1] = id_freq[1];
end
always @(*) begin
    network0[0][2] = id_freq[2];
end
always @(*) begin
    network0[0][3] = id_freq[3];
end
comparator comp0_1(.a(id_freq[0]), .b(id_freq[4]), .out_small(network0[0][0]), .out_big(network0[0][4]));
//layer 1
always @(*) begin
    network0[1][4] = network0[0][4];
end
comparator comp0_2(.a(network0[0][0]), .b(network0[0][2]), .out_small(network0[1][0]), .out_big(network0[1][2]));
comparator comp0_3(.a(network0[0][1]), .b(network0[0][3]), .out_small(network0[1][1]), .out_big(network0[1][3]));
//layer 2
always @(*) begin
    network0[2][3] = network0[1][3];
end
comparator comp0_4(.a(network0[1][0]), .b(network0[1][1]), .out_small(network0[2][0]), .out_big(network0[2][1]));
comparator comp0_5(.a(network0[1][2]), .b(network0[1][4]), .out_small(network0[2][2]), .out_big(network0[2][4]));
//layer 3
comparator comp0_6(.a(network0[2][1]), .b(network0[2][4]), .out_small(network0[3][1]), .out_big(network0[3][4]));
comparator comp0_7(.a(network0[2][2]), .b(network0[2][3]), .out_small(network0[3][2]), .out_big(network0[3][3]));
always @(*) begin
    network0[4][0] = network0[2][0];
end
//layer 4
comparator comp0_8(.a(network0[3][1]), .b(network0[3][2]), .out_small(network0[4][1]), .out_big(network0[4][2]));
comparator comp0_9(.a(network0[3][3]), .b(network0[3][4]), .out_small(network0[4][3]), .out_big(network0[4][4]));

//===============coding phase 0 (initialize)======================\
assign code_init_A = 4'b0000;
assign code_init_B = 4'b0000;
assign code_init_C = 4'b0000;
assign code_init_D = 4'b0000;
assign code_init_E = 4'b0000;
//assign coden_init_A = 2'b00;
//assign coden_init_B = 2'b00;
//assign coden_init_C = 2'b00;
//assign coden_init_D = 2'b00;
//assign coden_init_E = 2'b00;
//assign codet_init_A = 2'b11;
//assign codet_init_B = 2'b11;
//assign codet_init_C = 2'b11;
//assign codet_init_D = 2'b11;
//assign codet_init_E = 2'b11;
always @(*) begin
    code_en[0][0] = code_init_A; //A
end
always @(*) begin
    code_en[0][1] = code_init_B; //B
end
always @(*) begin
    code_en[0][2] = code_init_C; //C
end
always @(*) begin
    code_en[0][3] = code_init_D; //D
end
always @(*) begin
    code_en[0][4] = code_init_E; //E
end
//===============coding phase 1======================
always @(*) begin//A
    code[1][0] = code_init_A;
    if(network0[4][0][0]==1) begin
        code[1][0][code_en[0][0]] = 1'b0;
    end
    else if(network0[4][1][0]==1) begin
        code[1][0][code_en[0][0]] = 1'b1;
    end
    else begin
        code[1][0][code_en[0][0]] = 1'b0;
    end
end
always @(*) begin//A
    if(network0[4][0][0]==1) begin
        code_en[1][0] = code_en[0][0] + 1'b1;
    end
    else if(network0[4][1][0]==1) begin
        code_en[1][0] = code_en[0][0] + 1'b1;
    end
    else begin
        code_en[1][0] = code_en[0][0];
    end
end
//always @(*) begin//A
//    if(network0[4][0][0]==1) begin
//        code_tr[1][0] = code_tr[0][0];
//    end
//    else if(network0[4][1][0]==1) begin
//        code_tr[1][0] = code_tr[0][0];
//    end
//    else begin
//        code_tr[1][0] = code_tr[0][0] - 1'b1;
//    end
//end
always @(*) begin//B
    code[1][1] = code_init_B;
    if(network0[4][0][1]==1) begin
        code[1][1][code_en[0][1]] = 1'b0;
    end
    else if(network0[4][1][1]==1) begin
        code[1][1][code_en[0][1]] = 1'b1;
    end
    else begin
        code[1][1][code_en[0][1]] = 1'b0;
    end
end
always @(*) begin//B
    if(network0[4][0][1]==1) begin
        code_en[1][1] = code_en[0][1] + 1'b1;
    end
    else if(network0[4][1][1]==1) begin
        code_en[1][1] = code_en[0][1] + 1'b1;
    end
    else begin
        code_en[1][1] = code_en[0][1];
    end
end
//always @(*) begin//B
//    if(network0[4][0][1]==1) begin
//        code_tr[1][1] = code_tr[0][1];
//    end
//    else if(network0[4][1][1]==1) begin
//        code_tr[1][1] = code_tr[0][1];
//    end
//    else begin
//        code_tr[1][1] = code_tr[0][1] - 1'b1;
//    end
//end
always @(*) begin//C
    code[1][2] = code_init_C;
    if(network0[4][0][2]==1) begin
        code[1][2][code_en[0][2]] = 1'b0;
    end
    else if(network0[4][1][2]==1) begin
        code[1][2][code_en[0][2]] = 1'b1;
    end
    else begin
        code[1][2][code_en[0][2]] = 1'b0;
    end
end
always @(*) begin//C
    if(network0[4][0][2]==1) begin
        code_en[1][2] = code_en[0][2] + 1'b1;
    end
    else if(network0[4][1][2]==1) begin
        code_en[1][2] = code_en[0][2] + 1'b1;
    end
    else begin
        code_en[1][2] = code_en[0][2];
    end
end
//always @(*) begin//C
//    if(network0[4][0][2]==1) begin
//        code_tr[1][2] = code_tr[0][2];
//    end
//    else if(network0[4][1][2]==1) begin
//        code_tr[1][2] = code_tr[0][2];
//    end
//    else begin
//        code_tr[1][2] = code_tr[0][2] - 1'b1;
//    end
//end
always @(*) begin//D
    code[1][3] = code_init_D;
    if(network0[4][0][3]==1) begin
        code[1][3][code_en[0][3]] = 1'b0;
    end
    else if(network0[4][1][3]==1) begin
        code[1][3][code_en[0][3]] = 1'b1;
    end
    else begin
        code[1][3][code_en[0][3]] = 1'b0;
    end
end
always @(*) begin//D
    if(network0[4][0][3]==1) begin
        code_en[1][3] = code_en[0][3] + 1'b1;
    end
    else if(network0[4][1][3]==1) begin
        code_en[1][3] = code_en[0][3] + 1'b1;
    end
    else begin
        code_en[1][3] = code_en[0][3];
    end
end
//always @(*) begin//D
//    if(network0[4][0][3]==1) begin
//        code_tr[1][3] = code_tr[0][3];
//    end
//    else if(network0[4][1][3]==1) begin
//        code_tr[1][3] = code_tr[0][3];
//    end
//    else begin
//        code_tr[1][3] = code_tr[0][3] - 1'b1;
//    end
//end
always @(*) begin//E
    code[1][4] = code_init_E;
    if(network0[4][0][4]==1) begin
        code[1][4][code_en[0][4]] = 1'b0;
    end
    else if(network0[4][1][4]==1) begin
        code[1][4][code_en[0][4]] = 1'b1;
    end
    else begin
        code[1][4][code_en[0][4]] = 1'b0;
    end
end
always @(*) begin//E
    if(network0[4][0][4]==1) begin
        code_en[1][4] = code_en[0][4] + 1'b1;
    end
    else if(network0[4][1][4]==1) begin
        code_en[1][4] = code_en[0][4] + 1'b1;
    end
    else begin
        code_en[1][4] = code_en[0][4];
    end
end
//always @(*) begin//E
//    if(network0[4][0][4]==1) begin
//        code_tr[1][4] = code_tr[0][4];
//    end
//    else if(network0[4][1][4]==1) begin
//        code_tr[1][4] = code_tr[0][4];
//    end
//    else begin
//        code_tr[1][4] = code_tr[0][4] - 1'b1;
//    end
//end
//=================sorting phase1================== 
assign node6 = network0[4][0][9:5] + network0[4][1][9:5];
assign id6 =  network0[4][0][4:0] | network0[4][1][4:0];
assign id_node6 = {node6, id6};
always @(*) begin
    network1[0][0] = id_node6;
end
always @(*) begin
    network1[0][1] = network0[4][2];
end
always @(*) begin
    network1[0][2] = network0[4][3];
end
always @(*) begin
    network1[0][3] = network0[4][4];
end
always @(*) begin
    if (network1[0][0][10:5]>network1[0][3][10:5]) begin
        network1[1][0] = network1[0][1];
    end
    else if(network1[0][0][10:5]<=network1[0][3][10:5] && network1[0][0][10:5]>network1[0][2][10:5])begin
        network1[1][0] = network1[0][1];
    end
    else if(network1[0][0][10:5]<=network1[0][2][10:5] && network1[0][0][10:5]>network1[0][1][10:5])begin
        network1[1][0] = network1[0][1];
    end
    else begin
        network1[1][0] = network1[0][0];
    end
end
always @(*) begin
    if (network1[0][0][10:5]>network1[0][3][10:5]) begin
        network1[1][1] = network1[0][2];
    end
    else if(network1[0][0][10:5]<=network1[0][3][10:5] && network1[0][0][10:5]>network1[0][2][10:5])begin
        network1[1][1] = network1[0][2];
    end
    else if(network1[0][0][10:5]<=network1[0][2][10:5] && network1[0][0][10:5]>network1[0][1][10:5])begin
        network1[1][1] = network1[0][0];
    end
    else begin
        network1[1][1] = network1[0][1];
    end
end
always @(*) begin
    if (network1[0][0][10:5]>network1[0][3][10:5]) begin
        network1[1][2] = network1[0][3];
    end
    else if(network1[0][0][10:5]<=network1[0][3][10:5] && network1[0][0][10:5]>network1[0][2][10:5])begin
        network1[1][2] = network1[0][0];
    end
    else if(network1[0][0][10:5]<=network1[0][2][10:5] && network1[0][0][10:5]>network1[0][1][10:5])begin
        network1[1][2] = network1[0][2];
    end
    else begin
        network1[1][2] = network1[0][2];
    end
end
always @(*) begin
    if (network1[0][0][10:5]>network1[0][3][10:5]) begin
        network1[1][3] = network1[0][0];
    end
    else if(network1[0][0][10:5]<=network1[0][3][10:5] && network1[0][0][10:5]>network1[0][2][10:5])begin
        network1[1][3] = network1[0][3];
    end
    else if(network1[0][0][10:5]<=network1[0][2][10:5] && network1[0][0][10:5]>network1[0][1][10:5])begin
        network1[1][3] = network1[0][3];
    end
    else begin
        network1[1][3] = network1[0][3];
    end
end
//===============coding phase 2======================
always @(*) begin//A
    code[2][0] = code[1][0];
    if(network1[1][0][0]==1) begin
        code[2][0][code_en[1][0]] = 1'b0;
    end
    else if(network1[1][1][0]==1) begin
        code[2][0][code_en[1][0]] = 1'b1;
    end
    else begin
        code[2][0][code_en[1][0]] = 1'b0;
    end
end
always @(*) begin//A
    if(network1[1][0][0]==1) begin
        code_en[2][0] = code_en[1][0] + 1'b1;
    end
    else if(network1[1][1][0]==1) begin
        code_en[2][0] = code_en[1][0] + 1'b1;
    end
    else begin
        code_en[2][0] = code_en[1][0];
    end
end
//always @(*) begin//A
//    if(network1[1][0][0]==1) begin
//        code_tr[2][0] = code_tr[1][0];
//    end
//    else if(network1[1][1][0]==1) begin
//        code_tr[2][0] = code_tr[1][0];
//    end
//    else begin
//        code_tr[2][0] = code_tr[1][0] - 1'b1;
//    end
//end
always @(*) begin//B
    code[2][1] = code[1][1];
    if(network1[1][0][1]==1) begin
        code[2][1][code_en[1][1]] = 1'b0;
    end
    else if(network1[1][1][1]==1) begin
        code[2][1][code_en[1][1]] = 1'b1;
    end
    else begin
        code[2][1][code_en[1][1]] = 1'b0;
    end
end
always @(*) begin//B
    if(network1[1][0][1]==1) begin
        code_en[2][1] = code_en[1][1] + 1'b1;
    end
    else if(network1[1][1][1]==1) begin
        code_en[2][1] = code_en[1][1] + 1'b1;
    end
    else begin
        code_en[2][1] = code_en[1][1];
    end
end
//always @(*) begin//B
//    if(network1[1][0][1]==1) begin
//        code_tr[2][1] = code_tr[1][1];
//    end
//    else if(network1[1][1][1]==1) begin
//        code_tr[2][1] = code_tr[1][1];
//    end
//    else begin
//        code_tr[2][1] = code_tr[1][1] - 1'b1;
//    end
//end
always @(*) begin//C
    code[2][2] = code[1][2];
    if(network1[1][0][2]==1) begin
        code[2][2][code_en[1][2]] = 1'b0;
    end
    else if(network1[1][1][2]==1) begin
        code[2][2][code_en[1][2]] = 1'b1;
    end
    else begin
        code[2][2][code_en[1][2]] = 1'b0;
    end
end
always @(*) begin//C
    if(network1[1][0][2]==1) begin
        code_en[2][2] = code_en[1][2] + 1'b1;
    end
    else if(network1[1][1][2]==1) begin
        code_en[2][2] = code_en[1][2] + 1'b1;
    end
    else begin
        code_en[2][2] = code_en[1][2];
    end
end
//always @(*) begin//C
//    if(network1[1][0][2]==1) begin
//        code_tr[2][2] = code_tr[1][2];
//    end
//    else if(network1[1][1][2]==1) begin
//        code_tr[2][2] = code_tr[1][2];
//    end
//    else begin
//        code_tr[2][2] = code_tr[1][2] - 1'b1;
//    end
//end
always @(*) begin//D
    code[2][3] = code[1][3];
    if(network1[1][0][3]==1) begin
        code[2][3][code_en[1][3]] = 1'b0;
    end
    else if(network1[1][1][3]==1) begin
        code[2][3][code_en[1][3]] = 1'b1;
    end
    else begin
        code[2][3][code_en[1][3]] = 1'b0;
    end
end
always @(*) begin//D
    if(network1[1][0][3]==1) begin
        code_en[2][3] = code_en[1][3] + 1'b1;
    end
    else if(network1[1][1][3]==1) begin
        code_en[2][3] = code_en[1][3] + 1'b1;
    end
    else begin
        code_en[2][3] = code_en[1][3];
    end
end
//always @(*) begin//D
//    if(network1[1][0][3]==1) begin
//        code_tr[2][3] = code_tr[1][3];
//    end
//    else if(network1[1][1][3]==1) begin
//        code_tr[2][3] = code_tr[1][3];
//    end
//    else begin
//        code_tr[2][3] = code_tr[1][3] - 1'b1;
//    end
//end
always @(*) begin//E
    code[2][4] = code[1][4];
    if(network1[1][0][4]==1) begin
        code[2][4][code_en[1][4]] = 1'b0;
    end
    else if(network1[1][1][4]==1) begin
        code[2][4][code_en[1][4]] = 1'b1;
    end
    else begin
        code[2][4][code_en[1][4]] = 1'b0;
    end
end
always @(*) begin//E
    if(network1[1][0][4]==1) begin
        code_en[2][4] = code_en[1][4] + 1'b1;
    end
    else if(network1[1][1][4]==1) begin
        code_en[2][4] = code_en[1][4] + 1'b1;
    end
    else begin
        code_en[2][4] = code_en[1][4];
    end
end
//always @(*) begin//E
//    if(network1[1][0][4]==1) begin
//        code_tr[2][4] = code_tr[1][4];
//    end
//    else if(network1[1][1][4]==1) begin
//        code_tr[2][4] = code_tr[1][4];
//    end
//    else begin
//        code_tr[2][4] = code_tr[1][4] - 1'b1;
//    end
//end
//=================sorting phase2==================
assign id7 = network1[1][0][4:0] | network1[1][1][4:0];
assign node7 = network1[1][0][10:5] + network1[1][1][10:5];
assign id_node7 = {node7, id7};
always @(*) begin
    network2[0][0] = id_node7;
end
always @(*) begin
    network2[0][1] = network1[1][2];
end
always @(*) begin
    network2[0][2] = network1[1][3];
end
always @(*) begin
    if (network2[0][0][11:5]>network2[0][2][11:5]) begin
        network2[1][0] = network2[0][1];
    end
    else if(network2[0][0][11:5]<=network2[0][2][11:5] && network2[0][0][11:5]>network2[0][1][11:5])begin
        network2[1][0] = network2[0][1];
    end
    else begin
        network2[1][0] = network2[0][0];
    end
end
always @(*) begin
    if (network2[0][0][11:5]>network2[0][2][11:5]) begin
        network2[1][1] = network2[0][2];
    end
    else if(network2[0][0][11:5]<=network2[0][2][11:5] && network2[0][0][11:5]>network2[0][1][11:5])begin
        network2[1][1] = network2[0][0];
    end
    else begin
        network2[1][1] = network2[0][1];
    end
end
always @(*) begin
    if (network2[0][0][11:5]>network2[0][2][11:5]) begin
        network2[1][2] = network2[0][0];
    end
    else if(network2[0][0][11:5]<=network2[0][2][11:5] && network2[0][0][11:5]>network2[0][1][11:5])begin
        network2[1][2] = network2[0][2];
    end
    else begin
        network2[1][2] = network2[0][2];
    end
end
//===============coding phase 3======================
always @(*) begin//A
    code[3][0] = code[2][0];
    if(network2[1][0][0]==1) begin
        code[3][0][code_en[2][0]] = 1'b0;
    end
    else if(network2[1][1][0]==1) begin
        code[3][0][code_en[2][0]] = 1'b1;
    end
    else begin
        code[3][0][code_en[2][0]] = 1'b0;
    end
end
always @(*) begin//A
    if(network2[1][0][0]==1) begin
        code_en[3][0] = code_en[2][0] + 1'b1;
    end
    else if(network2[1][1][0]==1) begin
        code_en[3][0] = code_en[2][0] + 1'b1;
    end
    else begin
        code_en[3][0] = code_en[2][0];
    end
end
//always @(*) begin//A
//    if(network2[1][0][0]==1) begin
//        code_tr[3][0] = code_tr[2][0];
//    end
//    else if(network2[1][1][0]==1) begin
//        code_tr[3][0] = code_tr[2][0];
//    end
//    else begin
//        code_tr[3][0] = code_tr[2][0] - 1'b1;
//    end
//end
always @(*) begin//B
    code[3][1] = code[2][1];
    if(network2[1][0][1]==1) begin
        code[3][1][code_en[2][1]] = 1'b0;
    end
    else if(network2[1][1][1]==1) begin
        code[3][1][code_en[2][1]] = 1'b1;
    end
    else begin
        code[3][1][code_en[2][1]] = 1'b0;
    end
end
always @(*) begin//B
    if(network2[1][0][1]==1) begin
        code_en[3][1] = code_en[2][1] + 1'b1;
    end
    else if(network2[1][1][1]==1) begin
        code_en[3][1] = code_en[2][1] + 1'b1;
    end
    else begin
        code_en[3][1] = code_en[2][1];
    end
end
//always @(*) begin//B
//    if(network2[1][0][1]==1) begin
//        code_tr[3][1] = code_tr[2][1];
//    end
//    else if(network2[1][1][1]==1) begin
//        code_tr[3][1] = code_tr[2][1];
//    end
//    else begin
//        code_tr[3][1] = code_tr[2][1] - 1'b1;
//    end
//end
always @(*) begin//C
    code[3][2] = code[2][2];
    if(network2[1][0][2]==1) begin
        code[3][2][code_en[2][2]] = 1'b0;
    end
    else if(network2[1][1][2]==1) begin
        code[3][2][code_en[2][2]] = 1'b1;
    end
    else begin
        code[3][2][code_en[2][2]] = 1'b0;
    end
end
always @(*) begin//C
    if(network2[1][0][2]==1) begin
        code_en[3][2] = code_en[2][2] + 1'b1;
    end
    else if(network2[1][1][2]==1) begin
        code_en[3][2] = code_en[2][2] + 1'b1;
    end
    else begin
        code_en[3][2] = code_en[2][2];
    end
end
//always @(*) begin//C
//    if(network2[1][0][2]==1) begin
//        code_tr[3][2] = code_tr[2][2];
//    end
//    else if(network2[1][1][2]==1) begin
//        code_tr[3][2] = code_tr[2][2];
//    end
//    else begin
//        code_tr[3][2] = code_tr[2][2] - 1'b1;
//    end
//end
always @(*) begin//D
    code[3][3] = code[2][3];
    if(network2[1][0][3]==1) begin
        code[3][3][code_en[2][3]] = 1'b0;
    end
    else if(network2[1][1][3]==1) begin
        code[3][3][code_en[2][3]] = 1'b1;
    end
    else begin
        code[3][3][code_en[2][3]] = 1'b0;
    end
end
always @(*) begin//D
    if(network2[1][0][3]==1) begin
        code_en[3][3] = code_en[2][3] + 1'b1;
    end
    else if(network2[1][1][3]==1) begin
        code_en[3][3] = code_en[2][3] + 1'b1;
    end
    else begin
        code_en[3][3] = code_en[2][3];
    end
end
//always @(*) begin//D
//    if(network2[1][0][3]==1) begin
//        code_tr[3][3] = code_tr[2][3];
//    end
//    else if(network2[1][1][3]==1) begin
//        code_tr[3][3] = code_tr[2][3];
//    end
//    else begin
//        code_tr[3][3] = code_tr[2][3] - 1'b1;
//    end
//end
always @(*) begin//E
    code[3][4] = code[2][4];
    if(network2[1][0][4]==1) begin
        code[3][4][code_en[2][4]] = 1'b0;
    end
    else if(network2[1][1][4]==1) begin
        code[3][4][code_en[2][4]] = 1'b1;
    end
    else begin
        code[3][4][code_en[2][4]] = 1'b0;
    end
end
always @(*) begin//E
    if(network2[1][0][4]==1) begin
        code_en[3][4] = code_en[2][4] + 1'b1;
    end
    else if(network2[1][1][4]==1) begin
        code_en[3][4] = code_en[2][4] + 1'b1;
    end
    else begin
        code_en[3][4] = code_en[2][4];
    end
end
//always @(*) begin//E
//    if(network2[1][0][4]==1) begin
//        code_tr[3][4] = code_tr[2][4];
//    end
//    else if(network2[1][1][4]==1) begin
//        code_tr[3][4] = code_tr[2][4];
//    end
//    else begin
//        code_tr[3][4] = code_tr[2][4] - 1'b1;
//    end
//end
//=================sorting phase3==================
assign id8 = network2[1][0][4:0] | network2[1][1][4:0];
assign node8 = network2[1][0][11:5] + network2[1][1][11:5];
assign id_node8 = {node8, id8};
always @(*) begin
    network3[0][0] = id_node8;
end
always @(*) begin
    network3[0][1] = network2[1][2];
end
always @(*) begin
    if (network3[0][0][12:5]>network3[0][1][12:5]) begin
        network3[1][0] = network3[0][1];
    end
    else begin
        network3[1][0] = network3[0][0];
    end
end
always @(*) begin
    if (network3[0][0][12:5]>network3[0][1][12:5]) begin
        network3[1][1] = network3[0][0];
    end
    else begin
        network3[1][1] = network3[0][1];
    end
end

//===============coding phase 4======================
always @(*) begin//A
    code[4][0] = code[3][0];
    if(network3[1][0][0]==1) begin
        code[4][0][code_en[3][0]] = 1'b0; 
    end
    else if(network3[1][1][0]==1) begin
        code[4][0][code_en[3][0]] = 1'b1;
    end
    else begin
        code[4][0] = code[3][0];
    end
end
always @(*) begin//B
    code[4][1] = code[3][1];
    if(network3[1][0][1]==1) begin
        code[4][1][code_en[3][1]] = 1'b0;
    end
    else if(network3[1][1][1]==1) begin
        code[4][1][code_en[3][1]] = 1'b1;
    end
    else begin
        code[4][1] = code[3][1];
    end
end
always @(*) begin//C
    code[4][2] = code[3][2];
    if(network3[1][0][2]==1) begin
        code[4][2][code_en[3][2]] = 1'b0;
    end
    else if(network3[1][1][2]==1) begin
        code[4][2][code_en[3][2]] = 1'b1;
    end
    else begin
        code[4][2] = code[3][2];
    end
end
always @(*) begin//D
    code[4][3] = code[3][3];
    if(network3[1][0][3]==1) begin
        code[4][3][code_en[3][3]] = 1'b0;
    end
    else if(network3[1][1][3]==1) begin
        code[4][3][code_en[3][3]] = 1'b1;
    end
    else begin
        code[4][3] = code[3][3];
    end
end
always @(*) begin//E
    code[4][4] = code[3][4];
    if(network3[1][0][4]==1) begin
        code[4][4][code_en[3][4]] = 1'b0;
    end
    else if(network3[1][1][4]==1) begin
        code[4][4][code_en[3][4]] = 1'b1;
    end
    else begin
        code[4][4] = code[3][4];
    end
end

//===============output phase======================
always @(*) begin
    out_encoded = {code[4][0], code[4][1], code[4][2], code[4][3], code[4][4]};
end

endmodule

module comparator(
    input [9:0] a,
    input [9:0] b,
    output reg [9:0] out_small, out_big
);

    always @(*) begin
        if(a[9:5]>b[9:5]) begin
            out_small = b;
            out_big = a;
        end
        else if (a[9:5]==b[9:5]) begin
            if(a[4:0]>b[4:0]) begin
                out_small = b;
                out_big = a;
            end
            else begin
                out_small = a;
                out_big = b;
            end
        end
        else begin
            out_small = a;
            out_big = b;
        end
    end
endmodule