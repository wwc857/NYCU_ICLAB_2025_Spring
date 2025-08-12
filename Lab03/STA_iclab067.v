/**************************************************************************/
// Copyright (c) 2025, OASIS Lab
// MODULE: STA
// FILE NAME: STA.v
// VERSRION: 1.0
// DATE: 2025/02/26
// AUTHOR: Yu-Hao Cheng, NYCU IEE
// DESCRIPTION: ICLAB 2025 Spring / LAB3 / STA
// MODIFICATION HISTORY:
// Date                 Description
// 
/**************************************************************************/
module STA(
	//INPUT
	rst_n,
	clk,
	in_valid,
	delay,
	source,
	destination,
	//OUTPUT
	out_valid,
	worst_delay,
	path
);

//---------------------------------------------------------------------
//   PORT DECLARATION          
//---------------------------------------------------------------------
input				rst_n, clk, in_valid;
input		[3:0]	delay;
input		[3:0]	source;
input		[3:0]	destination;

output reg			out_valid;
output reg	[7:0]	worst_delay;
output reg	[3:0]	path;

//---------------------------------------------------------------------
//   PARAMETER & INTEGER DECLARATION
//---------------------------------------------------------------------
parameter IDLE = 3'd0;
parameter RECEIVE = 3'd1;
parameter SORT = 3'd2;
parameter CALCULATE = 3'd3;
parameter GEN_PATH = 3'd4;
parameter SEND = 3'd5;
integer i, j;
//---------------------------------------------------------------------
//   REG & WIRE DECLARATION
//---------------------------------------------------------------------
reg [2:0]CurState, NextState;
// reg [3:0] source_reg[0:15];
// reg [3:0] destination_reg[0:15];
reg [3:0] delay_reg[0:15];
// reg [3:0] adj_mtx[0:255];
reg [3:0] graph[0:15][0:14];
reg [3:0] in_degree[0:15];
reg [3:0] graph_cnt[0:15];
reg [4:0] input_cnt;
// reg [3:0] out_cnt;
reg out_done;
// wire [7:0]position;
reg [3:0] topo_order[0:15];
reg [3:0] topo_index, pointer;
reg processed[0:15];
reg [7:0] distance[0:15];
// reg [5:0] sort_cnt;
reg still_process;
reg [3:0] current_node;
reg [3:0] next_node;
reg [3:0] parent[0:15];
wire change;
reg  path_done;
wire [4:0]ptr1;
reg [3:0] critical_path[0:15];
reg [4:0] send_cnt;
wire [3:0] quick_order, quick_order2;
//---------------------------------------------------------------------
//   DESIGN
//---------------------------------------------------------------------
// state transition
/////////////////////////////////////////////////////////////////////////////////////
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) CurState <= IDLE;
	else CurState <= NextState;
end
always @(*) begin
	case (CurState)
		IDLE: begin
			if(in_valid) NextState = RECEIVE;
			else NextState = IDLE;
		end
		RECEIVE:begin
			if(!in_valid) NextState = SORT;
			else NextState = RECEIVE;
		end 
		SORT: begin
			if(topo_index==14) NextState = CALCULATE;
			else NextState = SORT;
		end
		CALCULATE:begin
			if(current_node==1) NextState = GEN_PATH;
			else NextState = CALCULATE;
		end
		GEN_PATH:begin
			if(parent[critical_path[input_cnt-1]]==0) NextState = SEND;
			else NextState = GEN_PATH;
		end
		SEND:begin
			if(out_done) NextState = IDLE;
			else NextState = SEND;
		end
		default: NextState = CurState;
	endcase
end
/////////////////////////////////////////////////////////////////////////////////////
// input phase
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) input_cnt <= 0;
	else begin
		if (in_valid) begin
			input_cnt <= input_cnt + 1'b1;
		end
		else if (CurState==IDLE) begin
			input_cnt <= 0;
		end
		else if (CurState==GEN_PATH) begin
			input_cnt <= input_cnt + 1'b1;
		end
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16; i=i+1) begin
			delay_reg[i] <= 0;
		end
	end
	else begin
		if (in_valid) begin
			if(input_cnt<16) delay_reg[input_cnt] <= delay;
			else delay_reg <= delay_reg;
		end
		else if (CurState==IDLE) begin
			for (i=0; i<16; i=i+1) begin
				delay_reg[i] <= 0;
			end
		end
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16; i=i+1) begin
			distance[i] <= 0;
		end
	end
	else begin
		if (in_valid) begin
			if(input_cnt<16) distance[input_cnt] <= delay;
			else distance <= distance;
		end
		else if (CurState==IDLE) begin
			for (i=0; i<16; i=i+1) begin
				distance[i] <= 0;
			end
		end
		else if(CurState==CALCULATE)begin
			if(change) begin
				distance[next_node] <= distance[current_node] + delay_reg[next_node];
			end
			
			else begin
				distance <= distance;
			end
		end
	end
end

assign change = (distance[next_node] <= (distance[current_node] + delay_reg[next_node]));
// assign position = source << 1 + destination;

// always @(posedge clk or negedge rst_n) begin
// 	if(!rst_n)begin
// 		for (j=0; j<256; j=j+1) begin
// 			adj_mtx[j] <= 0;
// 		end
// 	end
// 	else begin
// 		case (CurState)
// 			IDLE: begin
// 				for (j=0; j<256; j=j+1) begin
// 					adj_mtx[j] <= 0;
// 				end
// 			end
// 			RECEIVE: adj_mtx[position] <= 1'b1;
// 			default: adj_mtx <= adj_mtx; 
// 		endcase	
// 	end
// end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16; i=i+1) begin
			for (j=0; j<32; j=j+1) begin
				graph[i][j] <= 0;
			end
		end
	end
	else begin
		if (in_valid) begin
			graph[source][graph_cnt[source]] <= destination;
		end	
		else if (CurState==IDLE) begin
			for (i=0; i<16; i=i+1) begin
				for (j=0; j<32; j=j+1) begin
					graph[i][j] <= 0;
				end
			end
		end
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16; i=i+1) begin
			in_degree[i] <= 0;
		end
	end
	else begin
		if (in_valid) begin
		in_degree[destination] <= in_degree[destination] + 1;
		end
		else if (CurState==SORT) begin
			if (topo_index==0 && pointer==0) begin
				for (i=0; i<graph_cnt[quick_order]; i=i+1) begin
					in_degree[graph[quick_order][i]] <= in_degree[graph[quick_order][i]] - 1; 
				end
			end
			else if (!still_process) begin
				for (i=0; i<graph_cnt[quick_order2]; i=i+1) begin
					in_degree[graph[quick_order2][i]] <= in_degree[graph[quick_order2][i]] - 1; 
				end
			end
		end
		else if (CurState==IDLE) begin
			for (i=0; i<16; i=i+1) begin
				in_degree[i] <= 0;
			end
		end
	end
end
assign quick_order = topo_order[topo_index];
assign quick_order2 = topo_order[topo_index+1];

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16; i=i+1) begin
			graph_cnt[i] <= 0;
		end
	end
	else begin
		if (in_valid) begin
			graph_cnt[source] <= graph_cnt[source] + 1'b1;
		end
		else if (CurState==IDLE) begin
			for (i=0; i<16; i=i+1) begin
				graph_cnt[i] <= 0;
			end
		end
	end
end
/////////////////////////////////////////////////////////////////////////////////////
// sort phase
always@(*)begin
	still_process = (
					((processed[0]==0)&&(in_degree[0]==0)) || ((processed[1]==0)&&(in_degree[1]==0)) || 
					((processed[2]==0)&&(in_degree[2]==0)) || ((processed[3]==0)&&(in_degree[3]==0)) ||
					((processed[4]==0)&&(in_degree[4]==0)) || ((processed[5]==0)&&(in_degree[5]==0)) ||
					((processed[6]==0)&&(in_degree[6]==0)) || ((processed[7]==0)&&(in_degree[7]==0)) ||
					((processed[8]==0)&&(in_degree[8]==0)) || ((processed[9]==0)&&(in_degree[9]==0)) ||
					((processed[10]==0)&&(in_degree[10]==0)) || ((processed[11]==0)&&(in_degree[11]==0)) ||
					((processed[12]==0)&&(in_degree[12]==0)) || ((processed[13]==0)&&(in_degree[13]==0)) ||
					((processed[14]==0)&&(in_degree[14]==0)) || ((processed[15]==0)&&(in_degree[15]==0))
	);
end
// always @(posedge clk or rst_n) begin
// 	if(!rst_n)begin
// 		sort_cnt <= 0;
// 	end
// 	else begin
// 		case (CurState)
// 			IDLE: sort_cnt <= 0; 
// 			SORT: sort_cnt <= sort_cnt + 1;
// 			default: sort_cnt <= sort_cnt;
// 		endcase
// 	end
// end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16;i=i+1) begin
			processed[i] <= 0;
		end
	end
	else begin
		case (CurState)
			IDLE:begin
				for (i=0; i<16;i=i+1) begin
					processed[i] <= 0;
				end
			end
			SORT:begin
				if(processed[0]==0 && in_degree[0]==0) processed[0] <= 1;
				else if(processed[1]==0 && in_degree[1]==0) processed[1] <= 1;
				else if(processed[2]==0 && in_degree[2]==0) processed[2] <= 1;
				else if(processed[3]==0 && in_degree[3]==0) processed[3] <= 1;
				else if(processed[4]==0 && in_degree[4]==0) processed[4] <= 1;
				else if(processed[5]==0 && in_degree[5]==0) processed[5] <= 1;
				else if(processed[6]==0 && in_degree[6]==0) processed[6] <= 1;
				else if(processed[7]==0 && in_degree[7]==0) processed[7] <= 1;
				else if(processed[8]==0 && in_degree[8]==0) processed[8] <= 1;
				else if(processed[9]==0 && in_degree[9]==0) processed[9] <= 1;
				else if(processed[10]==0 && in_degree[10]==0) processed[10] <= 1;
				else if(processed[11]==0 && in_degree[11]==0) processed[11] <= 1;
				else if(processed[12]==0 && in_degree[12]==0) processed[12] <= 1;
				else if(processed[13]==0 && in_degree[13]==0) processed[13] <= 1;
				else if(processed[14]==0 && in_degree[14]==0) processed[14] <= 1;
				else if(processed[15]==0 && in_degree[15]==0) processed[15] <= 1;
			end
			default: processed <= processed;
		endcase
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		pointer <= 0;
	end
	else begin
		case(CurState)
			IDLE: pointer <= 0;
			SORT: begin
				if(processed[0]==0 && in_degree[0]==0)        pointer <= ptr1;
				else if(processed[1]==0 && in_degree[1]==0)   pointer <= ptr1;
				else if(processed[2]==0 && in_degree[2]==0)   pointer <= ptr1;
				else if(processed[3]==0 && in_degree[3]==0)   pointer <= ptr1;
				else if(processed[4]==0 && in_degree[4]==0)   pointer <= ptr1;
				else if(processed[5]==0 && in_degree[5]==0)   pointer <= ptr1;
				else if(processed[6]==0 && in_degree[6]==0)   pointer <= ptr1;
				else if(processed[7]==0 && in_degree[7]==0)   pointer <= ptr1;
				else if(processed[8]==0 && in_degree[8]==0)   pointer <= ptr1;
				else if(processed[9]==0 && in_degree[9]==0)   pointer <= ptr1;
				else if(processed[10]==0 && in_degree[10]==0) pointer <= ptr1;
				else if(processed[11]==0 && in_degree[11]==0) pointer <= ptr1;
				else if(processed[12]==0 && in_degree[12]==0) pointer <= ptr1;
				else if(processed[13]==0 && in_degree[13]==0) pointer <= ptr1;
				else if(processed[14]==0 && in_degree[14]==0) pointer <= ptr1;
				else if(processed[15]==0 && in_degree[15]==0) pointer <= ptr1;
			end
			CALCULATE:begin
				if(ptr1 < graph_cnt[current_node])begin
					pointer <= ptr1;
				end
				else if (ptr1 == graph_cnt[current_node]) begin
					pointer <= 0;
				end
				else begin
					pointer <= pointer;
				end
			end
		endcase
	end
end

assign ptr1 = pointer + 1;

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		topo_index <= 0;
	end
	else begin
		case(CurState)
			IDLE: topo_index <= 0;
			SORT: begin
				if(!still_process)begin
					topo_index <= topo_index + 1;
				end
				else if (topo_index == 14) begin
					topo_index <= 0;
				end
				else begin
					topo_index <= topo_index;
				end
			end
			CALCULATE:begin
				if (ptr1 == graph_cnt[current_node]) begin
					topo_index <= topo_index + 1;
				end
				else if (topo_index==15)begin
					topo_index <= 0;
				end
				else begin
					topo_index <= topo_index;
				end
			end
		endcase
	end
end


always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16;i=i+1) begin
			topo_order[i] <= 0;
		end
	end
	else begin
		case (CurState)
			IDLE: begin
				for (i=0; i<16;i=i+1) begin
					topo_order[i] <= 0;
				end
			end 
			SORT:begin
				if(processed[0]==0 && in_degree[0]==0)        topo_order[pointer] <= 0;
				else if(processed[1]==0 && in_degree[1]==0)   topo_order[pointer] <= 1;
				else if(processed[2]==0 && in_degree[2]==0)   topo_order[pointer] <= 2;
				else if(processed[3]==0 && in_degree[3]==0)   topo_order[pointer] <= 3;
				else if(processed[4]==0 && in_degree[4]==0)   topo_order[pointer] <= 4;
				else if(processed[5]==0 && in_degree[5]==0)   topo_order[pointer] <= 5;
				else if(processed[6]==0 && in_degree[6]==0)   topo_order[pointer] <= 6;
				else if(processed[7]==0 && in_degree[7]==0)   topo_order[pointer] <= 7;
				else if(processed[8]==0 && in_degree[8]==0)   topo_order[pointer] <= 8;
				else if(processed[9]==0 && in_degree[9]==0)   topo_order[pointer] <= 9;
				else if(processed[10]==0 && in_degree[10]==0) topo_order[pointer] <= 10;
				else if(processed[11]==0 && in_degree[11]==0) topo_order[pointer] <= 11;
				else if(processed[12]==0 && in_degree[12]==0) topo_order[pointer] <= 12;
				else if(processed[13]==0 && in_degree[13]==0) topo_order[pointer] <= 13;
				else if(processed[14]==0 && in_degree[14]==0) topo_order[pointer] <= 14;
				else if(processed[15]==0 && in_degree[15]==0) topo_order[pointer] <= 15;
			end
			default: topo_order <= topo_order;
		endcase
	end
end

/////////////////////////////////////////////////////////////////////////////////////
// calculate phase

always @(*) begin
		case (CurState)
			CALCULATE: begin
				current_node = quick_order;
			end
			default: begin
				current_node = next_node ;
			end
		endcase
end

always @(*) begin
	case (CurState)
		CALCULATE: begin
			next_node = graph[current_node][pointer];
		end
		default: next_node = 0;
	endcase
end


always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16;i=i+1) begin
			parent[i] <= 0;
		end
	end
	else begin
		case (CurState)
			IDLE: begin
				for (i=0; i<16;i=i+1) begin
					parent[i] <= 0;
				end
			end 
			CALCULATE:begin
				if(change) parent[next_node] <= current_node;
			end
			default: parent <= parent;
		endcase
	end
end

// always @(*) begin
// 	if(CurState==CALCULATE && current_node==1) cal_done = 1;
// 	else cal_done =0;
// end
/////////////////////////////////////////////////////////////////////////////////////
// path generate phase
always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		for (i=0; i<16;i=i+1) begin
			critical_path[i] <= 0;
		end
	end
	else begin
		case (CurState)
			IDLE: begin
				for (i=0; i<16;i=i+1) begin
					critical_path[i] <= 0;
				end
			end
			GEN_PATH: begin
				if (input_cnt==0) begin
					critical_path[0] <= 1;
				end
				else begin
					critical_path[input_cnt] <= parent[critical_path[input_cnt-1]];
				end
			end 
		endcase
	end
end
/////////////////////////////////////////////////////////////////////////////////////
// output phase
always @(posedge clk or negedge rst_n) begin
	if(!rst_n) begin
		out_valid <= 0;
	end
	else begin
		if(out_done)begin
			out_valid <= 0;
		end
		else if(CurState==SEND)begin
			out_valid <= 1;
		end
	end
end

// always @(posedge clk or negedge rst_n) begin
// 	if(!rst_n)begin
// 		out_cnt <= 0;
// 	end
// 	else begin
// 		case (CurState)
// 			IDLE: out_cnt <= 0;
// 			SEND: out_cnt <= out_cnt + 1;
// 			default: out_cnt <= out_cnt;
// 		endcase
// 	end
// end


always @(*) begin
	if((CurState==SEND) && (send_cnt==input_cnt)) out_done = 1;
	else out_done = 0;
end

always @(*) begin
	if(out_valid && send_cnt==1) begin
		worst_delay = distance[1];
	end
	else begin
		worst_delay = 0;
	end
end

always @(*) begin
	if(out_valid)begin
		path = critical_path[input_cnt-send_cnt];
	end
	else begin
		path = 0;
	end
end

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		send_cnt <= 0;
	end
	else begin
		case (CurState)
			IDLE: send_cnt <= 0;
			SEND: send_cnt <= send_cnt + 1;
			default: send_cnt <= send_cnt;
		endcase
	end
end
endmodule