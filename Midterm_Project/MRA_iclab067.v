//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//   (C) Copyright Si2 LAB @NYCU ED430
//   All Right Reserved
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   ICLAB 2023 Fall
//   Midterm Proejct            : MRA  
//   Author                     : Lin-Hung, Lai
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//   File Name   : MRA.v
//   Module Name : MRA
//   Release version : V2.0 (Release Date: 2023-10)
//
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
module MRA(
	// CHIP IO
	clk            	,	
	rst_n          	,	
	in_valid       	,	
	frame_id        ,	
	net_id         	,	  
	loc_x          	,	  
    loc_y         	,
	cost	 		,		
	busy         	,

    // AXI4 IO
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
		rready_m_inf,
	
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
		bready_m_inf 
);

// ===============================================================
//  					Input / Output 
// ===============================================================

// << CHIP io port with system >>
input 			  	clk,rst_n;
input 			   	in_valid;
input  [4:0] 		frame_id;
input  [3:0]       	net_id;     
input  [5:0]       	loc_x; 
input  [5:0]       	loc_y; 
output reg [13:0] 	cost;
output reg          busy;       

// AXI Interface wire connecttion for pseudo DRAM read/write
/* Hint:
		Your AXI-4 interface could be designed as a bridge in submodule,
		therefore I declared output of AXI as wire.  
		Ex: AXI4_interface AXI4_INF(...);
*/
parameter ID_WIDTH = 4, ADDR_WIDTH = 32, DATA_WIDTH = 128; 
// ------------------------
// <<<<< AXI READ >>>>>
// ------------------------
// (1)	axi read address channel 
output wire [ID_WIDTH-1:0]      arid_m_inf;
output wire [1:0]            arburst_m_inf;
output wire [2:0]             arsize_m_inf;
output wire [7:0]              arlen_m_inf;
output wire                  arvalid_m_inf;
input  wire                  arready_m_inf;
output wire [ADDR_WIDTH-1:0]  araddr_m_inf;
// ------------------------
// (2)	axi read data channel 
input  wire [ID_WIDTH-1:0]       rid_m_inf;
input  wire                   rvalid_m_inf;
output wire                   rready_m_inf;
input  wire [DATA_WIDTH-1:0]   rdata_m_inf;
input  wire                    rlast_m_inf;
input  wire [1:0]              rresp_m_inf;
// ------------------------
// <<<<< AXI WRITE >>>>>
// ------------------------
// (1) 	axi write address channel 
output wire [ID_WIDTH-1:0]      awid_m_inf;
output wire [1:0]            awburst_m_inf;
output wire [2:0]             awsize_m_inf;
output wire [7:0]              awlen_m_inf;
output wire                  awvalid_m_inf;
input  wire                  awready_m_inf;
output wire [ADDR_WIDTH-1:0]  awaddr_m_inf;
// -------------------------
// (2)	axi write data channel 
output wire                   wvalid_m_inf;
input  wire                   wready_m_inf;
output wire [DATA_WIDTH-1:0]   wdata_m_inf;
output wire                    wlast_m_inf;
// -------------------------
// (3)	axi write response channel 
input  wire  [ID_WIDTH-1:0]      bid_m_inf;
input  wire                   bvalid_m_inf;
output wire                   bready_m_inf;
input  wire  [1:0]             bresp_m_inf;
// -----------------------------

//==========================================
//         AXI HOLD
//==========================================
//WRITE
assign awid_m_inf = 4'b0000;	//MASTER
assign awburst_m_inf = 2'b01;	//INCR
assign awsize_m_inf = 3'b100;	//for 16 Bytes
assign awlen_m_inf = 8'd127;	//exact number of transfer
//READ
assign arid_m_inf = 4'b0000; 	//MASTER
assign arburst_m_inf = 2'b01;	//INCR
assign arsize_m_inf = 3'b100;	//for 16 Bytes
assign arlen_m_inf = 8'd127; 	//exact number of transfer
assign rready_m_inf = 1'b1; 	//master always ready to receive
//RESPONSE
assign bready_m_inf = 1'b1;

//==========================================
//         REG & WIRE
//==========================================
parameter IDLE = 3'd0;
parameter READ_LOC = 3'd1;
parameter READ_WGT = 3'd2;
parameter FLOOD = 3'd3;
parameter RETRACE_R = 3'd4;
parameter RETRACE_W = 3'd5;
parameter CLEAN_MAP = 3'd6;
parameter WRITE_DRAM = 3'd7;
reg [2:0] current_state, next_state;
reg wgt_WEB, loc_WEB;
reg [6:0] wgt_addr, loc_addr;
reg [127:0] wgt_DataIn, wgt_DataOut, loc_DataIn, loc_DataOut;
reg [127:0] loc_DO;
reg find_sink, retrace_done, write_start;
reg [4:0] input_cnt;
reg [3:0] net_id_reg[0:14];
reg [4:0] frame_id_reg;
reg [5:0] loc_x_reg[0:29];
reg [5:0] loc_y_reg[0:29];
reg [6:0] dram_cnt, dram_cnt_delay;
reg [1:0] mode;
reg arvalid_reg, awvalid_reg, wvalid_reg;
reg map_MSB[63:0][63:0]; 	//1 for whether the point is visited 
reg map_LSB[63:0][63:0]; 	//1 for macros, other net paths, obstacle-like pixels
reg temp_map_LSB[0:31];
reg [1:0] step_cnt;
// reg bi_step;
reg [6:0] x_add, x_sub, y_add, y_sub; 	//coordinate of previous pixel
reg [5:0] now_pre_x, now_pre_y, next_pre_x, next_pre_y;	//next pixel to retrace
// reg  y_add_m, y_add_l, y_sub_m, y_sub_l, x_add_m, x_add_l, x_sub_m, x_sub_l; 	//for determine whether the direct is feasible
reg [3:0] now_weight;
wire is_source;
reg [3:0] cost_reg, cost_screen;
reg [127:0] dram_hold;
reg rvalid_buf, rlast_buf;
integer i, j;


//==========================================
//         Finite State Machine
//==========================================
// typedef enum logic [3:0] {IDLE, READ_LOC, READ_WGT, FLOOD, RETRACE_R, RETRACE_W, CLEAN_MAP, WRITE_DRAM} state_s;
// state_s next_state, current_state;

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) current_state <= IDLE;
	else current_state <= next_state;
end
always @(*) begin
	case (current_state)
		IDLE: begin
			if(in_valid) next_state = READ_LOC;
			else next_state = IDLE;
		end
		READ_LOC: begin //read location map
			if(rlast_buf) next_state = READ_WGT;
			else next_state = READ_LOC;
		end
		READ_WGT: begin //read weight map
			if(rlast_buf) next_state = FLOOD;
			else next_state = READ_WGT;
		end
		FLOOD: begin // fill up map and propagate
			if(map_MSB[loc_y_reg[1]][loc_x_reg[1]]==1) next_state = RETRACE_R;
			else next_state = FLOOD;
		end
		RETRACE_R: next_state = RETRACE_W;
		RETRACE_W: begin //retrace and update map and cost calculate
			// if(retrace_done) begin
			// 	if(write_start) next_state = WRITE_DRAM;
			// 	else next_state = CLEAN_MAP;
			// end
			// else begin
			// 	next_state = RETRACE;
			// end
			if(retrace_done)begin
				if(write_start) next_state = WRITE_DRAM;
				else next_state = CLEAN_MAP;
			end
			else begin
				next_state = RETRACE_R;
			end
		end
		CLEAN_MAP: next_state = FLOOD;
		WRITE_DRAM: begin
			if(bvalid_m_inf) next_state = IDLE;
			else next_state = WRITE_DRAM;
		end
		default: next_state = current_state;
	endcase
end
//==========================================
//         INPUT
//==========================================
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) input_cnt <= 0;
	else begin
		if (in_valid) input_cnt <= input_cnt + 1;
		else if (current_state==FLOOD && next_state==RETRACE_R) input_cnt <= input_cnt - 2;
	end
end
always @(posedge clk) begin
	// if(!rst_n) begin
	// 	for(i=0; i<15; i=i+1)begin
	// 		net_id_reg[i] <= 0;
	// 	end
	// end
	// else begin
		if(next_state == IDLE) begin
			for(i=0; i<15; i=i+1)begin
				net_id_reg[i] <= 0;
			end
		end
		else if(in_valid) begin
			net_id_reg[input_cnt[4:1]] <= net_id;	//input_cnt==0, input_cnt[4:1]==0; input_cnt==2, input_cnt[4:1]==1;...
		end
		else if (next_state == CLEAN_MAP) begin
			for(i=0; i<14; i=i+1)begin
				net_id_reg[i] <= net_id_reg[i+1];
			end
			net_id_reg[14] <= 0;
		end
	end
// end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) frame_id_reg <= 0;
	else begin
		if(in_valid) frame_id_reg <= frame_id;
		else frame_id_reg <= frame_id_reg;
	end
end
always @(posedge clk) begin
	// if(!rst_n) begin
	// 	for(i=0; i<30; i=i+1)begin
	// 		loc_x_reg[i] <= 0;
	// 		loc_y_reg[i] <= 0;
	// 	end
	// end
	// else begin
		if(next_state == IDLE) begin
			for(i=0; i<30; i=i+1)begin
				loc_x_reg[i] <= 0;
				loc_y_reg[i] <= 0;
			end
		end
		else if(in_valid)begin
			loc_x_reg[input_cnt] <= loc_x;
			loc_y_reg[input_cnt] <= loc_y;
		end
		else if (next_state == CLEAN_MAP) begin
			for (i=0;i<28;i=i+1) begin
				loc_x_reg[i] <= loc_x_reg[i+2];
				loc_y_reg[i] <= loc_y_reg[i+2];
			end
			loc_x_reg[28] <= 0;
			loc_y_reg[28] <= 0;
			loc_x_reg[29] <= 0;
			loc_y_reg[29] <= 0;
		end
	end
// end
always @(*) begin
	case (current_state)
		READ_LOC: mode = 2'b01;		//0x000"1"_XXXX
		READ_WGT: mode = 2'b10; 	//0x000"2"_XXXX
		default: mode = 2'b00;
	endcase
end

assign araddr_m_inf = {14'b0, mode, frame_id_reg, 11'b0};
assign arvalid_m_inf = arvalid_reg;

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) arvalid_reg <= 0;
	else begin
		if(next_state==READ_LOC || next_state==READ_WGT)begin
			if((current_state==IDLE && next_state==READ_LOC) || (current_state==READ_LOC && next_state==READ_WGT)) arvalid_reg <= 1;
			else if (arready_m_inf) arvalid_reg <= 0;
			else arvalid_reg <= 0;
		end
		else begin
			arvalid_reg <= 0;
		end
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) dram_cnt <= 0;
	else begin
		if(wready_m_inf || rvalid_m_inf) dram_cnt <= dram_cnt + 1;
	end
end
//delay to fit next cycle behavior
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) dram_cnt_delay <= 0;
	else dram_cnt_delay <= dram_cnt;
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) loc_DO <= 0;
	else begin
		if(awready_m_inf || wready_m_inf)begin
			loc_DO <= loc_DataOut;
		end
	end
end
// always @(posedge clk) begin
// 	if(current_state==RETRACE)begin
// 		wgt_DO <= wgt_DataOut;
// 	end
// end

// always @(*) begin
// 	now_weight = wgt_DO[now_pre_x[4:0]*4 +: 4];
// end

//==========================================
//         PROPAGATE & RETRACE
//==========================================
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		for (i=0; i<32; i=i+1) begin
			temp_map_LSB[i] <= 0; 	
		end
	end
	else begin
		if(current_state == READ_LOC)begin
			for (i=0; i<32; i=i+1) begin
				temp_map_LSB[i] <= |(rdata_m_inf[(4*i) +:4]); 	//bitwise OR = 1 means macro 
			end
		end
	end
end

//map[row][col], dram_cnt_delay[6:1] = row and dram_cnt_delay[0] decide which half to control
always @(posedge clk 	) begin
	// if(!rst_n) begin
	// 	for (i=0; i<64; i=i+1) begin
	// 		for (j=0; j<64; j=j+1) begin
	// 			map_LSB[i][j] <= 0;	
	// 			map_MSB[i][j] <= 0;
	// 		end
	// 	end
	// end
	// else begin
		case (current_state)
			READ_LOC: begin
				for (i=0; i<32; i=i+1) begin
					map_LSB[63][i+32] <= 1'b0;
					map_MSB[63][i+32] <= 1'b0;
				end
				if(dram_cnt_delay[0]==0)begin 	//means left half of map 0~31
					for (i=0; i<32; i=i+1) begin
						map_LSB[dram_cnt_delay[6:1]][i] <= temp_map_LSB[i];
						map_MSB[dram_cnt_delay[6:1]][i] <= 1'b0;
					end
				end
				else begin 	//means right half of map 32~63
					for (i=0; i<32; i=i+1) begin
						map_LSB[dram_cnt_delay[6:1]][i+32] <= temp_map_LSB[i];
						map_MSB[dram_cnt_delay[6:1]][i+32] <= 1'b0;
					end
				end
			end
			READ_WGT: begin
				for (i=0; i<64; i=i+1) begin
					for (j=0; j<64; j=j+1) begin
						map_LSB[i][j] <= (map_MSB[i][j]==1) ? 1'b0 : map_LSB[i][j]; 	// if visit(2 or 3), clean
						map_MSB[i][j] <= 1'b0;  //reset visit or not
					end
				end
				map_LSB[loc_y_reg[0]][loc_x_reg[0]] <= 1'b1; //
				map_MSB[loc_y_reg[0]][loc_x_reg[0]] <= 1'b1; // set source = 3, {MSB, LSB} = 11
				map_LSB[loc_y_reg[1]][loc_x_reg[1]] <= 1'b0; //
				map_MSB[loc_y_reg[1]][loc_x_reg[1]] <= 1'b0; // set sink = 0, {MSB, LSB} = 00
			end
			FLOOD: begin 	//2233 Algorithm, for one pixel who its adjacent pixels are visited being marked
				for (i=0; i<64; i=i+1) begin	//upper bondary
					if(i == 0)begin  //left-up corner
						if(map_LSB[0][i]==0 && map_MSB[0][i]==0 && (map_MSB[1][i]==1 || map_MSB[0][i+1]==1)) begin //down & right
							map_LSB[0][i] <= step_cnt[1];
							map_MSB[0][i] <= 1;
						end
					end
					else if (i == 63) begin //right-up corner
						if(map_LSB[0][i]==0 && map_MSB[0][i]==0 && (map_MSB[1][i]==1 || map_MSB[0][i-1]==1)) begin //down & left
							map_LSB[0][i] <= step_cnt[1];
							map_MSB[0][i] <= 1;
						end
					end
					else begin
						if(map_LSB[0][i]==0 && map_MSB[0][i]==0 && (map_MSB[1][i]==1 || map_MSB[0][i-1]==1 || map_MSB[0][i+1]==1)) begin //down & left & right
							map_LSB[0][i] <= step_cnt[1];
							map_MSB[0][i] <= 1;
						end
					end
				end
				for (i=0; i<64; i=i+1) begin	//lower bondary
					if(i == 0)begin  //left-down corner
						if(map_LSB[63][i]==0 && map_MSB[63][i]==0 && (map_MSB[62][i]==1 || map_MSB[63][i+1]==1)) begin //up & right
							map_LSB[63][i] <= step_cnt[1];
							map_MSB[63][i] <= 1;
						end
					end
					else if (i == 63) begin //right-down corner
						if(map_LSB[63][i]==0 && map_MSB[63][i]==0 && (map_MSB[62][i]==1 || map_MSB[63][i-1]==1)) begin //up & left
							map_LSB[63][i] <= step_cnt[1];
							map_MSB[63][i] <= 1;
						end
					end
					else begin
						if(map_LSB[63][i]==0 && map_MSB[63][i]==0 && (map_MSB[62][i]==1 || map_MSB[63][i-1]==1 || map_MSB[63][i+1]==1)) begin //up & left & right
							map_LSB[63][i] <= step_cnt[1];
							map_MSB[63][i] <= 1;
						end
					end
				end
				for (i=1; i<63; i=i+1) begin	//left bondary
					if(map_LSB[i][0]==0 && map_MSB[i][0]==0 && (map_MSB[i-1][0]==1 || map_MSB[i+1][0]==1 || map_MSB[i][1]==1))begin  //up & down & right
						map_LSB[i][0] <= step_cnt[1];
						map_MSB[i][0] <= 1;
					end
				end
				for (i=1; i<63; i=i+1) begin	//right bondary
					if(map_LSB[i][63]==0 && map_MSB[i][63]==0 && (map_MSB[i-1][63]==1 || map_MSB[i+1][63]==1 || map_MSB[i][62]==1))begin  //up & down & left
						map_LSB[i][63] <= step_cnt[1];
						map_MSB[i][63] <= 1;
					end
				end
				for (i=1; i<63; i=i+1) begin	//other enclosed
					for (j=1; j<63; j=j+1) begin  
						if (map_LSB[i][j]==0 && map_MSB[i][j]==0 && (map_MSB[i-1][j]==1 || map_MSB[i+1][j]==1 ||map_MSB[i][j-1]==1 || map_MSB[i][j+1]==1)) begin
							map_LSB[i][j] <= step_cnt[1];
							map_MSB[i][j] <= 1;
						end
					end
				end
			end
			RETRACE_W:begin
				for (i=0; i<64; i=i+1) begin
					for (j=0; j<64; j=j+1) begin
						map_LSB[i][j] <= map_LSB[i][j]; 
						map_MSB[i][j] <= map_MSB[i][j]; 
					end
				end
				map_LSB[now_pre_y][now_pre_x] <= 1;
				map_MSB[now_pre_y][now_pre_x] <= 0;
			end
			CLEAN_MAP: begin
				for (i=0; i<64; i=i+1) begin
					for (j=0; j<64; j=j+1) begin
						map_LSB[i][j] <= (map_MSB[i][j]==1) ? 1'b0 : map_LSB[i][j]; 	// if visit(2 or 3), clean
						map_MSB[i][j] <= 1'b0;  //reset visit or not
					end
				end
				map_LSB[loc_y_reg[0]][loc_x_reg[0]] <= 1'b1; //
				map_MSB[loc_y_reg[0]][loc_x_reg[0]] <= 1'b1; // set source = 3, {MSB, LSB} = 11
				map_LSB[loc_y_reg[1]][loc_x_reg[1]] <= 1'b0; //
				map_MSB[loc_y_reg[1]][loc_x_reg[1]] <= 1'b0; // set sink = 0, {MSB, LSB} = 00
			end
		endcase
	end
// end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) step_cnt <= 0;
	else begin
		case (current_state)
			FLOOD: 
				if(next_state == RETRACE_R)begin
					step_cnt <= step_cnt - 2;
				end
				else begin
					step_cnt <= step_cnt + 1; //00 > 01 > 10 > 11, {MSB,step_cnt[1]}: 10 > 10 > 11 > 11 (2233) 
				end 
			RETRACE_R: step_cnt <= step_cnt;
			// begin
			// 	if(bi_step)begin
			// 		step_cnt <= step_cnt - 1; 
			// 	end
			// 	else begin
			// 		step_cnt <= step_cnt;
			// 	end
			// end
			RETRACE_W: step_cnt <= step_cnt - 1;
			default: step_cnt <= 0;
		endcase
	end
		
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) find_sink <= 0;
	else begin
		if(map_MSB[loc_y_reg[1]][loc_x_reg[1]]==1) find_sink <= 1;
		else find_sink <= 0;
	end
end

// always @(posedge clk or negedge rst_n) begin
// 	if(!rst_n) bi_step <= 0;
// 	else begin
// 		if(current_state==RETRACE)begin 	
// 			if(!bi_step)begin
// 				bi_step <= 1;
// 			end
// 			else begin
// 				bi_step <= 0;
// 			end
// 		end
// 		else begin
// 			bi_step <= 0;
// 		end
// 	end
// end

always @(*) begin  //register for cut critical path
	y_add = now_pre_y + 1;
	y_sub = now_pre_y - 1;
	x_add = now_pre_x + 1;
	x_sub = now_pre_x - 1;
end

always @(posedge clk ) begin
	// if(!rst_n) begin
	// 	now_pre_x <= 0;
	// 	now_pre_y <= 0;
	// end
	// else begin
		case (current_state)
			FLOOD: begin
				now_pre_x <= loc_x_reg[1];
				now_pre_y <= loc_y_reg[1];
			end
			RETRACE_W:begin
				// if(bi_step)begin
				// 	now_pre_x <= next_pre_x;
				// 	now_pre_y <= next_pre_y;
				// end
				now_pre_x <= next_pre_x;
				now_pre_y <= next_pre_y;
			end
			RETRACE_R: begin
				now_pre_x <= now_pre_x;
				now_pre_y <= now_pre_y;
			end	 
		endcase
	end
// end

always @(*) begin 	//priority : down/up/right/left
	next_pre_x = now_pre_x;
	next_pre_y = now_pre_y;
	if(map_MSB[y_add[5:0]][now_pre_x]==1 && map_LSB[y_add[5:0]][now_pre_x]==step_cnt[1] && y_add[6]==0)begin
		next_pre_y = y_add;
		next_pre_x = now_pre_x;
	end
	else if(map_MSB[y_sub[5:0]][now_pre_x]==1 && map_LSB[y_sub[5:0]][now_pre_x]==step_cnt[1] && y_sub[6]==0)begin
		next_pre_y = y_sub;
		next_pre_x = now_pre_x;
	end
	else if(map_MSB[now_pre_y][x_add[5:0]]==1 && map_LSB[now_pre_y][x_add[5:0]]==step_cnt[1] && x_add[6]==0)begin
		next_pre_y = now_pre_y;
		next_pre_x = x_add;
	end
	else if(map_MSB[now_pre_y][x_sub[5:0]]==1 && map_LSB[now_pre_y][x_sub[5:0]]==step_cnt[1] && x_sub[6]==0) begin
		next_pre_y = now_pre_y;
		next_pre_x = x_sub;
	end
end

// always @(posedge clk) begin
// 	y_add_l <= map_LSB[y_add[5:0]][now_pre_x];
// end
// always @(posedge clk) begin
// 	y_add_m <= map_MSB[y_add[5:0]][now_pre_x];
// end
// always @(posedge clk) begin
// 	y_sub_l <= map_LSB[y_sub[5:0]][now_pre_x];
// end
// always @(posedge clk) begin
// 	y_sub_m <= map_MSB[y_sub[5:0]][now_pre_x];
// end
// always @(posedge clk) begin
// 	x_add_l <= map_LSB[now_pre_y][x_add[5:0]];
// end
// always @(posedge clk) begin
// 	x_add_m <= map_MSB[now_pre_y][x_add[5:0]];
// end
// always @(posedge clk) begin
// 	x_sub_l <= map_LSB[now_pre_y][x_sub[5:0]];
// end
// always @(posedge clk) begin
// 	x_sub_m <= map_MSB[now_pre_y][x_sub[5:0]];
// end
//==========================================
//         WRITE BACK to DRAM
//==========================================
assign awaddr_m_inf = {14'b0, 2'b01, frame_id_reg, 11'b0};
assign awvalid_m_inf = awvalid_reg;
assign wvalid_m_inf = wvalid_reg;
assign wdata_m_inf = loc_DO;
assign wlast_m_inf = &dram_cnt;
assign bready_m_inf = 1'b1;

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) awvalid_reg <= 0;
	else begin
		if(next_state == WRITE_DRAM)begin
			if(current_state == RETRACE_W)begin
				awvalid_reg <= 1;
			end
			else if (awready_m_inf) begin
				awvalid_reg <= 0;
			end
		end
		else begin
			awvalid_reg <= 0;
		end
	end
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) wvalid_reg <= 0;
	else begin
		if(current_state == WRITE_DRAM) begin
			if(awready_m_inf) begin
				wvalid_reg <= 1;
			end
			else if (wlast_m_inf) begin
				wvalid_reg <= 0;
			end
		end
		else begin
			wvalid_reg <= 0;
		end
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) write_start <= 0;
	else begin
		if(input_cnt==0) write_start <= 1;
		else write_start <= 0;
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) retrace_done <= 0;
	else begin
		if(is_source) begin
			retrace_done <= 1;
		end
		else begin
			retrace_done <= 0;
		end
	end
end
//==========================================
//         SRAM
//==========================================
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) rvalid_buf <= 0;
	else rvalid_buf <= rvalid_m_inf;
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) rlast_buf <= 0;
	else rlast_buf <= rlast_m_inf;
end

always @(*) begin
	case(current_state)
		READ_LOC:begin
			if(rvalid_buf) loc_WEB = 0;
			else loc_WEB = 1;
		end
		RETRACE_W: begin
			if(is_source || find_sink) loc_WEB = 1;
			else loc_WEB = 0;
		end
		default: loc_WEB = 1; 
	endcase
end
always @(*) begin
	case (current_state)
		READ_LOC: loc_addr = dram_cnt_delay;
		RETRACE_R, RETRACE_W: loc_addr = {now_pre_y, now_pre_x[5]};
		WRITE_DRAM: begin
			if(awvalid_m_inf) loc_addr = dram_cnt;
			else if (wready_m_inf) loc_addr = dram_cnt + 2;
			else loc_addr = dram_cnt + 1;
		end
		default: loc_addr = dram_cnt_delay;
	endcase
end


always @(*) begin
	loc_DataIn = loc_DataOut;
	case (current_state)
		READ_LOC: loc_DataIn = dram_hold;
		RETRACE_W: loc_DataIn[now_pre_x[4:0]*4 +: 4] = net_id_reg[0];
		RETRACE_R: loc_DataIn = loc_DataOut;
	endcase
end
always @(*) begin
	if(current_state==READ_WGT && rvalid_buf) wgt_WEB = 0;
	else wgt_WEB = 1;
end
always @(*) begin
	case (current_state)
		READ_WGT: wgt_addr = dram_cnt_delay;
		RETRACE_R, RETRACE_W: wgt_addr = {now_pre_y, now_pre_x[5]};
		default: wgt_addr = dram_cnt_delay;
	endcase
end


always @(posedge clk or negedge rst_n) begin
	if(!rst_n) dram_hold <= 0;
	else begin
		dram_hold <= rdata_m_inf;
	end
end

always @(*) begin
	case (current_state)
		READ_WGT: wgt_DataIn = dram_hold;
		default: wgt_DataIn = rdata_m_inf;
	endcase
end

//==========================================
//         OUTPUT PHASE
//==========================================
assign is_source = (now_pre_x==loc_x_reg[0] && now_pre_y==loc_y_reg[0]);

always @(*) begin
	cost_screen = 0;
	case (now_pre_x[4:0])
		0:  cost_screen = wgt_DataOut[3:0];
		1:  cost_screen = wgt_DataOut[7:4];
		2:  cost_screen = wgt_DataOut[11:8];
		3:  cost_screen = wgt_DataOut[15:12];
		4:  cost_screen = wgt_DataOut[19:16];
		5:  cost_screen = wgt_DataOut[23:20];
		6:  cost_screen = wgt_DataOut[27:24];
		7:  cost_screen = wgt_DataOut[31:28];
		8:  cost_screen = wgt_DataOut[35:32];
		9:  cost_screen = wgt_DataOut[39:36];
		10: cost_screen = wgt_DataOut[43:40];
		11: cost_screen = wgt_DataOut[47:44];
		12: cost_screen = wgt_DataOut[51:48];
		13: cost_screen = wgt_DataOut[55:52];
		14: cost_screen = wgt_DataOut[59:56];
		15: cost_screen = wgt_DataOut[63:60];
		16: cost_screen = wgt_DataOut[67:64];
		17: cost_screen = wgt_DataOut[71:68];
		18: cost_screen = wgt_DataOut[75:72];
		19: cost_screen = wgt_DataOut[79:76];
		20: cost_screen = wgt_DataOut[83:80];
		21: cost_screen = wgt_DataOut[87:84];
		22: cost_screen = wgt_DataOut[91:88];
		23: cost_screen = wgt_DataOut[95:92];
		24: cost_screen = wgt_DataOut[99:96];
		25: cost_screen = wgt_DataOut[103:100];
		26: cost_screen = wgt_DataOut[107:104];
		27: cost_screen = wgt_DataOut[111:108];
		28: cost_screen = wgt_DataOut[115:112];
		29: cost_screen = wgt_DataOut[119:116];
		30: cost_screen = wgt_DataOut[123:120];
		31: cost_screen = wgt_DataOut[127:124]; 
	endcase
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) cost_reg <= 0; 
	else begin
		case (current_state)
			IDLE, CLEAN_MAP : cost_reg <= 0;
			RETRACE_R, RETRACE_W: begin
				if (now_pre_x!=loc_x_reg[1] || now_pre_y!=loc_y_reg[1]) cost_reg <= cost_screen;
				else cost_reg <= 0;
			end 
		endcase
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n) busy <= 1'b0;
	else begin
		if(current_state==IDLE || in_valid || bvalid_m_inf) busy <= 0;
		else busy <= 1;
	end
end
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) cost <= 14'd0;
	else begin
		if(current_state == IDLE) cost <= 0;
		else if (current_state == RETRACE_R) cost <= cost + cost_reg;
	end
end



Location the_loc (.A0(loc_addr[0]), .A1(loc_addr[1]), .A2(loc_addr[2]), .A3(loc_addr[3]), .A4(loc_addr[4]), .A5(loc_addr[5]), .A6(loc_addr[6]),
	.DI0  (loc_DataIn[0]), .DI1  (loc_DataIn[1]), .DI2  (loc_DataIn[2]), .DI3  (loc_DataIn[3]), .DI4  (loc_DataIn[4]), .DI5  (loc_DataIn[5]), .DI6  (loc_DataIn[6]), .DI7  (loc_DataIn[7]),
	.DI8  (loc_DataIn[8]), .DI9  (loc_DataIn[9]), .DI10 (loc_DataIn[10]), .DI11 (loc_DataIn[11]), .DI12 (loc_DataIn[12]), .DI13 (loc_DataIn[13]), .DI14 (loc_DataIn[14]), .DI15 (loc_DataIn[15]),
	.DI16 (loc_DataIn[16]), .DI17 (loc_DataIn[17]), .DI18 (loc_DataIn[18]), .DI19 (loc_DataIn[19]), .DI20 (loc_DataIn[20]), .DI21 (loc_DataIn[21]), .DI22 (loc_DataIn[22]), .DI23 (loc_DataIn[23]),
	.DI24 (loc_DataIn[24]), .DI25 (loc_DataIn[25]), .DI26 (loc_DataIn[26]), .DI27 (loc_DataIn[27]), .DI28 (loc_DataIn[28]), .DI29 (loc_DataIn[29]), .DI30 (loc_DataIn[30]), .DI31 (loc_DataIn[31]),
	.DI32 (loc_DataIn[32]), .DI33 (loc_DataIn[33]), .DI34 (loc_DataIn[34]), .DI35 (loc_DataIn[35]), .DI36 (loc_DataIn[36]), .DI37 (loc_DataIn[37]), .DI38 (loc_DataIn[38]), .DI39 (loc_DataIn[39]),
	.DI40 (loc_DataIn[40]), .DI41 (loc_DataIn[41]), .DI42 (loc_DataIn[42]), .DI43 (loc_DataIn[43]), .DI44 (loc_DataIn[44]), .DI45 (loc_DataIn[45]), .DI46 (loc_DataIn[46]), .DI47 (loc_DataIn[47]),
	.DI48 (loc_DataIn[48]), .DI49 (loc_DataIn[49]), .DI50 (loc_DataIn[50]), .DI51 (loc_DataIn[51]), .DI52 (loc_DataIn[52]), .DI53 (loc_DataIn[53]), .DI54 (loc_DataIn[54]), .DI55 (loc_DataIn[55]),
	.DI56 (loc_DataIn[56]), .DI57 (loc_DataIn[57]), .DI58 (loc_DataIn[58]), .DI59 (loc_DataIn[59]), .DI60 (loc_DataIn[60]), .DI61 (loc_DataIn[61]), .DI62 (loc_DataIn[62]), .DI63 (loc_DataIn[63]),
	.DI64 (loc_DataIn[64]), .DI65 (loc_DataIn[65]), .DI66 (loc_DataIn[66]), .DI67 (loc_DataIn[67]), .DI68 (loc_DataIn[68]), .DI69 (loc_DataIn[69]), .DI70 (loc_DataIn[70]), .DI71 (loc_DataIn[71]),
	.DI72 (loc_DataIn[72]), .DI73 (loc_DataIn[73]), .DI74 (loc_DataIn[74]), .DI75 (loc_DataIn[75]), .DI76 (loc_DataIn[76]), .DI77 (loc_DataIn[77]), .DI78 (loc_DataIn[78]), .DI79 (loc_DataIn[79]),
	.DI80 (loc_DataIn[80]), .DI81 (loc_DataIn[81]), .DI82 (loc_DataIn[82]), .DI83 (loc_DataIn[83]), .DI84 (loc_DataIn[84]), .DI85 (loc_DataIn[85]), .DI86 (loc_DataIn[86]), .DI87 (loc_DataIn[87]),
	.DI88 (loc_DataIn[88]), .DI89 (loc_DataIn[89]), .DI90 (loc_DataIn[90]), .DI91 (loc_DataIn[91]), .DI92 (loc_DataIn[92]), .DI93 (loc_DataIn[93]), .DI94 (loc_DataIn[94]), .DI95 (loc_DataIn[95]),
	.DI96 (loc_DataIn[96]), .DI97 (loc_DataIn[97]), .DI98 (loc_DataIn[98]), .DI99 (loc_DataIn[99]), .DI100(loc_DataIn[100]), .DI101(loc_DataIn[101]), .DI102(loc_DataIn[102]), .DI103(loc_DataIn[103]),
	.DI104(loc_DataIn[104]), .DI105(loc_DataIn[105]), .DI106(loc_DataIn[106]), .DI107(loc_DataIn[107]), .DI108(loc_DataIn[108]), .DI109(loc_DataIn[109]), .DI110(loc_DataIn[110]), .DI111(loc_DataIn[111]),
	.DI112(loc_DataIn[112]), .DI113(loc_DataIn[113]), .DI114(loc_DataIn[114]), .DI115(loc_DataIn[115]), .DI116(loc_DataIn[116]), .DI117(loc_DataIn[117]), .DI118(loc_DataIn[118]), .DI119(loc_DataIn[119]),
	.DI120(loc_DataIn[120]), .DI121(loc_DataIn[121]), .DI122(loc_DataIn[122]), .DI123(loc_DataIn[123]), .DI124(loc_DataIn[124]), .DI125(loc_DataIn[125]), .DI126(loc_DataIn[126]), .DI127(loc_DataIn[127]),

	.DO0  (loc_DataOut[0]), .DO1  (loc_DataOut[1]), .DO2  (loc_DataOut[2]), .DO3  (loc_DataOut[3]), .DO4  (loc_DataOut[4]), .DO5  (loc_DataOut[5]), .DO6  (loc_DataOut[6]), .DO7  (loc_DataOut[7]),
	.DO8  (loc_DataOut[8]), .DO9  (loc_DataOut[9]), .DO10 (loc_DataOut[10]), .DO11 (loc_DataOut[11]), .DO12 (loc_DataOut[12]), .DO13 (loc_DataOut[13]), .DO14 (loc_DataOut[14]), .DO15 (loc_DataOut[15]),
	.DO16 (loc_DataOut[16]), .DO17 (loc_DataOut[17]), .DO18 (loc_DataOut[18]), .DO19 (loc_DataOut[19]), .DO20 (loc_DataOut[20]), .DO21 (loc_DataOut[21]), .DO22 (loc_DataOut[22]), .DO23 (loc_DataOut[23]),
	.DO24 (loc_DataOut[24]), .DO25 (loc_DataOut[25]), .DO26 (loc_DataOut[26]), .DO27 (loc_DataOut[27]), .DO28 (loc_DataOut[28]), .DO29 (loc_DataOut[29]), .DO30 (loc_DataOut[30]), .DO31 (loc_DataOut[31]),
	.DO32 (loc_DataOut[32]), .DO33 (loc_DataOut[33]), .DO34 (loc_DataOut[34]), .DO35 (loc_DataOut[35]), .DO36 (loc_DataOut[36]), .DO37 (loc_DataOut[37]), .DO38 (loc_DataOut[38]), .DO39 (loc_DataOut[39]),
	.DO40 (loc_DataOut[40]), .DO41 (loc_DataOut[41]), .DO42 (loc_DataOut[42]), .DO43 (loc_DataOut[43]), .DO44 (loc_DataOut[44]), .DO45 (loc_DataOut[45]), .DO46 (loc_DataOut[46]), .DO47 (loc_DataOut[47]),
	.DO48 (loc_DataOut[48]), .DO49 (loc_DataOut[49]), .DO50 (loc_DataOut[50]), .DO51 (loc_DataOut[51]), .DO52 (loc_DataOut[52]), .DO53 (loc_DataOut[53]), .DO54 (loc_DataOut[54]), .DO55 (loc_DataOut[55]),
	.DO56 (loc_DataOut[56]), .DO57 (loc_DataOut[57]), .DO58 (loc_DataOut[58]), .DO59 (loc_DataOut[59]), .DO60 (loc_DataOut[60]), .DO61 (loc_DataOut[61]), .DO62 (loc_DataOut[62]), .DO63 (loc_DataOut[63]),
	.DO64 (loc_DataOut[64]), .DO65 (loc_DataOut[65]), .DO66 (loc_DataOut[66]), .DO67 (loc_DataOut[67]), .DO68 (loc_DataOut[68]), .DO69 (loc_DataOut[69]), .DO70 (loc_DataOut[70]), .DO71 (loc_DataOut[71]),
	.DO72 (loc_DataOut[72]), .DO73 (loc_DataOut[73]), .DO74 (loc_DataOut[74]), .DO75 (loc_DataOut[75]), .DO76 (loc_DataOut[76]), .DO77 (loc_DataOut[77]), .DO78 (loc_DataOut[78]), .DO79 (loc_DataOut[79]),
	.DO80 (loc_DataOut[80]), .DO81 (loc_DataOut[81]), .DO82 (loc_DataOut[82]), .DO83 (loc_DataOut[83]), .DO84 (loc_DataOut[84]), .DO85 (loc_DataOut[85]), .DO86 (loc_DataOut[86]), .DO87 (loc_DataOut[87]),
	.DO88 (loc_DataOut[88]), .DO89 (loc_DataOut[89]), .DO90 (loc_DataOut[90]), .DO91 (loc_DataOut[91]), .DO92 (loc_DataOut[92]), .DO93 (loc_DataOut[93]), .DO94 (loc_DataOut[94]), .DO95 (loc_DataOut[95]),
	.DO96 (loc_DataOut[96]), .DO97 (loc_DataOut[97]), .DO98 (loc_DataOut[98]), .DO99 (loc_DataOut[99]), .DO100(loc_DataOut[100]), .DO101(loc_DataOut[101]), .DO102(loc_DataOut[102]), .DO103(loc_DataOut[103]),
	.DO104(loc_DataOut[104]), .DO105(loc_DataOut[105]), .DO106(loc_DataOut[106]), .DO107(loc_DataOut[107]), .DO108(loc_DataOut[108]), .DO109(loc_DataOut[109]), .DO110(loc_DataOut[110]), .DO111(loc_DataOut[111]),
	.DO112(loc_DataOut[112]), .DO113(loc_DataOut[113]), .DO114(loc_DataOut[114]), .DO115(loc_DataOut[115]), .DO116(loc_DataOut[116]), .DO117(loc_DataOut[117]), .DO118(loc_DataOut[118]), .DO119(loc_DataOut[119]),
	.DO120(loc_DataOut[120]), .DO121(loc_DataOut[121]), .DO122(loc_DataOut[122]), .DO123(loc_DataOut[123]), .DO124(loc_DataOut[124]), .DO125(loc_DataOut[125]), .DO126(loc_DataOut[126]), .DO127(loc_DataOut[127]),
	.CK(clk), .WEB(loc_WEB), .OE(1'b1), .CS(1'b1));


Weight the_wgt(.A0(wgt_addr[0]), .A1(wgt_addr[1]), .A2(wgt_addr[2]), .A3(wgt_addr[3]), .A4(wgt_addr[4]), .A5(wgt_addr[5]), .A6(wgt_addr[6]),
	.DI0  (wgt_DataIn[0]), .DI1  (wgt_DataIn[1]), .DI2  (wgt_DataIn[2]), .DI3  (wgt_DataIn[3]), .DI4  (wgt_DataIn[4]), .DI5  (wgt_DataIn[5]), .DI6  (wgt_DataIn[6]), .DI7  (wgt_DataIn[7]),
	.DI8  (wgt_DataIn[8]), .DI9  (wgt_DataIn[9]), .DI10 (wgt_DataIn[10]), .DI11 (wgt_DataIn[11]), .DI12 (wgt_DataIn[12]), .DI13 (wgt_DataIn[13]), .DI14 (wgt_DataIn[14]), .DI15 (wgt_DataIn[15]),
	.DI16 (wgt_DataIn[16]), .DI17 (wgt_DataIn[17]), .DI18 (wgt_DataIn[18]), .DI19 (wgt_DataIn[19]), .DI20 (wgt_DataIn[20]), .DI21 (wgt_DataIn[21]), .DI22 (wgt_DataIn[22]), .DI23 (wgt_DataIn[23]),
	.DI24 (wgt_DataIn[24]), .DI25 (wgt_DataIn[25]), .DI26 (wgt_DataIn[26]), .DI27 (wgt_DataIn[27]), .DI28 (wgt_DataIn[28]), .DI29 (wgt_DataIn[29]), .DI30 (wgt_DataIn[30]), .DI31 (wgt_DataIn[31]),
	.DI32 (wgt_DataIn[32]), .DI33 (wgt_DataIn[33]), .DI34 (wgt_DataIn[34]), .DI35 (wgt_DataIn[35]), .DI36 (wgt_DataIn[36]), .DI37 (wgt_DataIn[37]), .DI38 (wgt_DataIn[38]), .DI39 (wgt_DataIn[39]),
	.DI40 (wgt_DataIn[40]), .DI41 (wgt_DataIn[41]), .DI42 (wgt_DataIn[42]), .DI43 (wgt_DataIn[43]), .DI44 (wgt_DataIn[44]), .DI45 (wgt_DataIn[45]), .DI46 (wgt_DataIn[46]), .DI47 (wgt_DataIn[47]),
	.DI48 (wgt_DataIn[48]), .DI49 (wgt_DataIn[49]), .DI50 (wgt_DataIn[50]), .DI51 (wgt_DataIn[51]), .DI52 (wgt_DataIn[52]), .DI53 (wgt_DataIn[53]), .DI54 (wgt_DataIn[54]), .DI55 (wgt_DataIn[55]),
	.DI56 (wgt_DataIn[56]), .DI57 (wgt_DataIn[57]), .DI58 (wgt_DataIn[58]), .DI59 (wgt_DataIn[59]), .DI60 (wgt_DataIn[60]), .DI61 (wgt_DataIn[61]), .DI62 (wgt_DataIn[62]), .DI63 (wgt_DataIn[63]),
	.DI64 (wgt_DataIn[64]), .DI65 (wgt_DataIn[65]), .DI66 (wgt_DataIn[66]), .DI67 (wgt_DataIn[67]), .DI68 (wgt_DataIn[68]), .DI69 (wgt_DataIn[69]), .DI70 (wgt_DataIn[70]), .DI71 (wgt_DataIn[71]),
	.DI72 (wgt_DataIn[72]), .DI73 (wgt_DataIn[73]), .DI74 (wgt_DataIn[74]), .DI75 (wgt_DataIn[75]), .DI76 (wgt_DataIn[76]), .DI77 (wgt_DataIn[77]), .DI78 (wgt_DataIn[78]), .DI79 (wgt_DataIn[79]),
	.DI80 (wgt_DataIn[80]), .DI81 (wgt_DataIn[81]), .DI82 (wgt_DataIn[82]), .DI83 (wgt_DataIn[83]), .DI84 (wgt_DataIn[84]), .DI85 (wgt_DataIn[85]), .DI86 (wgt_DataIn[86]), .DI87 (wgt_DataIn[87]),
	.DI88 (wgt_DataIn[88]), .DI89 (wgt_DataIn[89]), .DI90 (wgt_DataIn[90]), .DI91 (wgt_DataIn[91]), .DI92 (wgt_DataIn[92]), .DI93 (wgt_DataIn[93]), .DI94 (wgt_DataIn[94]), .DI95 (wgt_DataIn[95]),
	.DI96 (wgt_DataIn[96]), .DI97 (wgt_DataIn[97]), .DI98 (wgt_DataIn[98]), .DI99 (wgt_DataIn[99]), .DI100(wgt_DataIn[100]), .DI101(wgt_DataIn[101]), .DI102(wgt_DataIn[102]), .DI103(wgt_DataIn[103]),
	.DI104(wgt_DataIn[104]), .DI105(wgt_DataIn[105]), .DI106(wgt_DataIn[106]), .DI107(wgt_DataIn[107]), .DI108(wgt_DataIn[108]), .DI109(wgt_DataIn[109]), .DI110(wgt_DataIn[110]), .DI111(wgt_DataIn[111]),
	.DI112(wgt_DataIn[112]), .DI113(wgt_DataIn[113]), .DI114(wgt_DataIn[114]), .DI115(wgt_DataIn[115]), .DI116(wgt_DataIn[116]), .DI117(wgt_DataIn[117]), .DI118(wgt_DataIn[118]), .DI119(wgt_DataIn[119]),
	.DI120(wgt_DataIn[120]), .DI121(wgt_DataIn[121]), .DI122(wgt_DataIn[122]), .DI123(wgt_DataIn[123]), .DI124(wgt_DataIn[124]), .DI125(wgt_DataIn[125]), .DI126(wgt_DataIn[126]), .DI127(wgt_DataIn[127]),

	.DO0  (wgt_DataOut[0]), .DO1  (wgt_DataOut[1]), .DO2  (wgt_DataOut[2]), .DO3  (wgt_DataOut[3]), .DO4  (wgt_DataOut[4]), .DO5  (wgt_DataOut[5]), .DO6  (wgt_DataOut[6]), .DO7  (wgt_DataOut[7]),
	.DO8  (wgt_DataOut[8]), .DO9  (wgt_DataOut[9]), .DO10 (wgt_DataOut[10]), .DO11 (wgt_DataOut[11]), .DO12 (wgt_DataOut[12]), .DO13 (wgt_DataOut[13]), .DO14 (wgt_DataOut[14]), .DO15 (wgt_DataOut[15]),
	.DO16 (wgt_DataOut[16]), .DO17 (wgt_DataOut[17]), .DO18 (wgt_DataOut[18]), .DO19 (wgt_DataOut[19]), .DO20 (wgt_DataOut[20]), .DO21 (wgt_DataOut[21]), .DO22 (wgt_DataOut[22]), .DO23 (wgt_DataOut[23]),
	.DO24 (wgt_DataOut[24]), .DO25 (wgt_DataOut[25]), .DO26 (wgt_DataOut[26]), .DO27 (wgt_DataOut[27]), .DO28 (wgt_DataOut[28]), .DO29 (wgt_DataOut[29]), .DO30 (wgt_DataOut[30]), .DO31 (wgt_DataOut[31]),
	.DO32 (wgt_DataOut[32]), .DO33 (wgt_DataOut[33]), .DO34 (wgt_DataOut[34]), .DO35 (wgt_DataOut[35]), .DO36 (wgt_DataOut[36]), .DO37 (wgt_DataOut[37]), .DO38 (wgt_DataOut[38]), .DO39 (wgt_DataOut[39]),
	.DO40 (wgt_DataOut[40]), .DO41 (wgt_DataOut[41]), .DO42 (wgt_DataOut[42]), .DO43 (wgt_DataOut[43]), .DO44 (wgt_DataOut[44]), .DO45 (wgt_DataOut[45]), .DO46 (wgt_DataOut[46]), .DO47 (wgt_DataOut[47]),
	.DO48 (wgt_DataOut[48]), .DO49 (wgt_DataOut[49]), .DO50 (wgt_DataOut[50]), .DO51 (wgt_DataOut[51]), .DO52 (wgt_DataOut[52]), .DO53 (wgt_DataOut[53]), .DO54 (wgt_DataOut[54]), .DO55 (wgt_DataOut[55]),
	.DO56 (wgt_DataOut[56]), .DO57 (wgt_DataOut[57]), .DO58 (wgt_DataOut[58]), .DO59 (wgt_DataOut[59]), .DO60 (wgt_DataOut[60]), .DO61 (wgt_DataOut[61]), .DO62 (wgt_DataOut[62]), .DO63 (wgt_DataOut[63]),
	.DO64 (wgt_DataOut[64]), .DO65 (wgt_DataOut[65]), .DO66 (wgt_DataOut[66]), .DO67 (wgt_DataOut[67]), .DO68 (wgt_DataOut[68]), .DO69 (wgt_DataOut[69]), .DO70 (wgt_DataOut[70]), .DO71 (wgt_DataOut[71]),
	.DO72 (wgt_DataOut[72]), .DO73 (wgt_DataOut[73]), .DO74 (wgt_DataOut[74]), .DO75 (wgt_DataOut[75]), .DO76 (wgt_DataOut[76]), .DO77 (wgt_DataOut[77]), .DO78 (wgt_DataOut[78]), .DO79 (wgt_DataOut[79]),
	.DO80 (wgt_DataOut[80]), .DO81 (wgt_DataOut[81]), .DO82 (wgt_DataOut[82]), .DO83 (wgt_DataOut[83]), .DO84 (wgt_DataOut[84]), .DO85 (wgt_DataOut[85]), .DO86 (wgt_DataOut[86]), .DO87 (wgt_DataOut[87]),
	.DO88 (wgt_DataOut[88]), .DO89 (wgt_DataOut[89]), .DO90 (wgt_DataOut[90]), .DO91 (wgt_DataOut[91]), .DO92 (wgt_DataOut[92]), .DO93 (wgt_DataOut[93]), .DO94 (wgt_DataOut[94]), .DO95 (wgt_DataOut[95]),
	.DO96 (wgt_DataOut[96]), .DO97 (wgt_DataOut[97]), .DO98 (wgt_DataOut[98]), .DO99 (wgt_DataOut[99]), .DO100(wgt_DataOut[100]), .DO101(wgt_DataOut[101]), .DO102(wgt_DataOut[102]), .DO103(wgt_DataOut[103]),
	.DO104(wgt_DataOut[104]), .DO105(wgt_DataOut[105]), .DO106(wgt_DataOut[106]), .DO107(wgt_DataOut[107]), .DO108(wgt_DataOut[108]), .DO109(wgt_DataOut[109]), .DO110(wgt_DataOut[110]), .DO111(wgt_DataOut[111]),
	.DO112(wgt_DataOut[112]), .DO113(wgt_DataOut[113]), .DO114(wgt_DataOut[114]), .DO115(wgt_DataOut[115]), .DO116(wgt_DataOut[116]), .DO117(wgt_DataOut[117]), .DO118(wgt_DataOut[118]), .DO119(wgt_DataOut[119]),
	.DO120(wgt_DataOut[120]), .DO121(wgt_DataOut[121]), .DO122(wgt_DataOut[122]), .DO123(wgt_DataOut[123]), .DO124(wgt_DataOut[124]), .DO125(wgt_DataOut[125]), .DO126(wgt_DataOut[126]), .DO127(wgt_DataOut[127]),
	.CK(clk), .WEB(wgt_WEB), .OE(1'b1), .CS(1'b1));
endmodule
