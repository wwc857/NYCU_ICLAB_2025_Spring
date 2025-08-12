module MAZE(
    // input
    input clk,
    input rst_n,
	input in_valid,
	input [1:0] in,

    // output
    output reg out_valid,
    output reg [1:0] out // 00:right, 01:down, 10:left, 11:up
);
// --------------------------------------------------------------
// Reg & Wire
// --------------------------------------------------------------
//state
parameter WAIT = 3'd0;
parameter LOAD = 3'd1;
parameter SEARCH = 3'd2;
parameter CHECK = 3'd3;
parameter OUTPUT = 3'd4;
parameter SWORD = 3'd5;
parameter WAIT2 =3'd6;
parameter WAIT1 = 3'd7;
//dir
reg RIGHT;
reg DOWN;
reg LEFT;
reg UP;
integer i,j;
reg [8:0]load_cnt, next_load_cnt;
reg [7:0]step_cnt,check_cnt,sword_cnt;
reg [2:0]current_state, next_state;
reg [1:0]maze[0:288]; //[row(y)][col(x)] 0:road, 1:wall, 2:sword, 3:monster 
//reg [4:0]pos_x, pos_y; 
reg [3:0]direction;
// reg check;
//reg [1:0]next_dir;
//reg [9:0]Cross_stack[0:49];
// reg [8:0]path[0:162];
reg [1:0]out_dir[0:161];
reg [1:0]sword_dir[0:161];
reg visit[0:288];
reg [8:0]pos_now;
reg [1:0]dir_now;
// reg [8:0]sword_path[0:162];
// reg [8:0]golden_sword;
reg sword_buf, check_buf;
reg [1:0]in_buf;
reg monster;
reg [9:0]out_cnt;
reg sword_flag;
wire [9:0] total, GnB;
reg is_left, is_right;
// -------------------------------------------------------------
// Design
// --------------------------------------------------------------
// -------------------------------Finite State Machine-------------------------------
always @(*) begin
        // State transition logic
        case(current_state)
            WAIT:begin
                if(in_valid) next_state = LOAD;
                else next_state = WAIT;
            end
            LOAD:begin
                if(!in_valid) next_state = SEARCH;
                else next_state = LOAD;
            end
            SEARCH:begin
                if(pos_now==288) next_state = WAIT1;
                else next_state = SEARCH;
            end
            SWORD:begin
                if(sword_flag) next_state = OUTPUT;
                else next_state = SWORD;
            end
            CHECK:begin
                if(monster) next_state = WAIT2;
                else if (pos_now==288) next_state = OUTPUT;
                else next_state = CHECK;
            end
            WAIT1:begin
                if (check_buf) next_state = CHECK; 
                else next_state = current_state;
            end
            WAIT2:begin
                if(sword_buf) next_state = SWORD;
                else next_state = current_state;
            end
            OUTPUT:begin
                if (sword_cnt==0 && out_cnt == step_cnt) next_state = WAIT;
                else if (sword_cnt!=0 && out_cnt==total) next_state = WAIT;
                else next_state = OUTPUT;  
            end
            default:begin
                next_state = current_state;
            end
        endcase
    end
always @(posedge clk or negedge rst_n) begin
        // asynchronous reset
        if(!rst_n) current_state <= WAIT;
        else current_state <= next_state;
    end
// -------------------------------Loading Maze-------------------------------

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        in_buf <= 0;
    end
    else begin
        in_buf <= in;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i=0; i<289; i=i+1)begin
            maze[i] <= 0;
        end
    end
    else begin
        if(current_state==LOAD) begin
            maze[load_cnt] <= in_buf;
        end
        else begin
            maze <= maze;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        load_cnt <= 0;
    end
    else begin
        load_cnt <= next_load_cnt;
    end
end

always @(*) begin
    if (current_state==LOAD)begin
        if(load_cnt<289) begin
            next_load_cnt = load_cnt + 1'b1;
        end
        else begin
            next_load_cnt = 1'd0;
        end
        end
    else begin
        next_load_cnt = 1'd0;
    end
end

// -------------------------------Maze Logic-------------------------------
always@(*)begin
    is_right = (((pos_now + 1) == 17) || ((pos_now + 1) == 34) || 
    ((pos_now + 1) == 51) || ((pos_now + 1) == 68) || ((pos_now + 1) == 85) ||
    ((pos_now + 1) == 102) || ((pos_now + 1) == 119) || ((pos_now + 1) == 136) || 
    ((pos_now + 1) == 153) || ((pos_now + 1) == 170) ||  ((pos_now + 1) == 187) ||
    ((pos_now + 1) == 204) || ((pos_now + 1) == 221) || ((pos_now + 1) == 238) ||
    ((pos_now + 1) == 255) || ((pos_now + 1) == 272));
end
always@(*)begin
    is_left = ((pos_now == 0) || (pos_now == 17) || (pos_now == 34) || 
    (pos_now == 51) || (pos_now == 68) || (pos_now == 85) ||
    (pos_now == 102) || (pos_now == 119) || (pos_now == 136) || 
    (pos_now == 153) || (pos_now == 170) ||  (pos_now == 187) ||
    (pos_now == 204) || (pos_now == 221) || (pos_now == 238) ||
    (pos_now == 255) || (pos_now == 272));
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i=0; i<289; i=i+1)begin
            visit[i] <= 0;
        end
    end
    else begin
        case (current_state)
            WAIT: begin
                visit[0] <= 1;
            end
            SEARCH:begin
                if ((maze[pos_now+1]!=1) && (visit[pos_now+1]==0) && (!is_right)) begin// %17=0 means change row
                    visit[pos_now+1] <= 1;
                end
                else if ((maze[pos_now+17]!=1) && (visit[pos_now+17]==0) && (pos_now <= 271)) begin// greater than 271 means last row
                    visit[pos_now+17] <= 1;
                end
                else if ((maze[pos_now-1]!=1) && (visit[pos_now-1]==0) && (!is_left)) begin
                    visit[pos_now-1] <= 1;
                end
                else if ((maze[pos_now-17]!=1) && (visit[pos_now-17]==0) && (pos_now>=17))begin
                    visit[pos_now-17] <= 1;
                end
            end
            SWORD:begin
                if (((maze[pos_now+1]!=1) && (maze[pos_now+1]!=3)) && (visit[pos_now+1]==0) && (!is_right)) begin// %17=0 means change row
                    visit[pos_now+1] <= 1;
                end
                else if (((maze[pos_now+17]!=1) && (maze[pos_now+17]!=3)) && (visit[pos_now+17]==0) && (pos_now <= 271)) begin// greater than 271 means last row
                    visit[pos_now+17] <= 1;
                end
                else if (((maze[pos_now-1]!=1) && (maze[pos_now-1]!=3)) && (visit[pos_now-1]==0) && (!is_left)) begin
                    visit[pos_now-1] <= 1;
                end
                else if (((maze[pos_now-17]!=1) && (maze[pos_now-17]!=3)) && (visit[pos_now-17]==0) && (pos_now>=17))begin
                    visit[pos_now-17] <= 1;
                end
            end
            default:begin
                for(j=0; j<289; j=j+1)begin
                    visit[j] <= 0;
                end
            end
        endcase
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        pos_now  <= 0;
    end
    else begin
        case (current_state)
            SEARCH:begin
                if(pos_now==288)begin
                    pos_now <= 0;
                end
                else begin
                    if (maze[pos_now+1]!=1 && visit[pos_now+1]==0 && !is_right) begin// %17=0 means change row
                        pos_now <= pos_now + 1;
                    end
                    else if (maze[pos_now+17]!=1 && visit[pos_now+17]==0 && pos_now<=271) begin// greater than 271 means last row
                        pos_now <= pos_now + 17;
                    end
                    else if (maze[pos_now-1]!=1 && visit[pos_now-1]==0 && !is_left) begin
                        pos_now <= pos_now - 1;
                    end
                    else if (maze[pos_now-17]!=1 && visit[pos_now-17]==0 && pos_now>=17)begin
                        pos_now <= pos_now - 17;
                    end
                    else if (direction==4'd0) begin
                        case (out_dir[step_cnt-1])
                            2'd0: pos_now <= pos_now - 1; 
                            2'd1: pos_now <= pos_now - 17;
                            2'd2: pos_now <= pos_now + 1;
                            2'd3: pos_now <= pos_now + 17;
                        endcase
                    end
                end
            end
            CHECK:begin
                case (out_dir[check_cnt])
                    2'd0: pos_now <= pos_now + 1; 
                    2'd1: pos_now <= pos_now + 17;
                    2'd2: pos_now <= pos_now - 1;
                    2'd3: pos_now <= pos_now - 17;
                endcase
            end
            SWORD:begin
                if(maze[pos_now]==2)begin
                    pos_now <= pos_now;
                end
                else begin
                    if ((maze[pos_now+1] != 1 && maze[pos_now+1] != 3) && visit[pos_now+1]==0 && !is_right) begin// %17=0 means change row
                        pos_now <= pos_now + 1;
                    end
                    else if ((maze[pos_now+17] != 1 && maze[pos_now+17] != 3) && visit[pos_now+17]==0 && pos_now<=271) begin// greater than 271 means last row
                        pos_now <= pos_now + 17;
                    end
                    else if ((maze[pos_now-1] != 1 && maze[pos_now-1] != 3) && visit[pos_now-1]==0 && !is_left) begin
                        pos_now <= pos_now - 1;
                    end
                    else if ((maze[pos_now-17] != 1 && maze[pos_now-17] != 3) && visit[pos_now-17]==0 && pos_now>=17)begin
                        pos_now <= pos_now - 17;
                    end
                    else if (direction==4'd0) begin
                        case (sword_dir[sword_cnt-1])
                            2'd0: pos_now <= pos_now - 1; 
                            2'd1: pos_now <= pos_now - 17;
                            2'd2: pos_now <= pos_now + 1;
                            2'd3: pos_now <= pos_now + 17;
                        endcase
                    end
                end
            end
            default:begin
                pos_now <= 0;
            end
        endcase
    end
end

//direction determination
always @(*) begin
    direction = {UP, LEFT, DOWN, RIGHT};
end
always @(*) begin
    if(current_state==SEARCH && pos_now!=288)begin
        if(!is_right)begin
            if(maze[pos_now+1]!=1 && visit[pos_now+1]==0) RIGHT = 1;
            else RIGHT = 0;
        end
        else begin
            RIGHT = 0;
        end
    end
    else if (current_state==SWORD && !sword_flag) begin
        if(!is_right)begin
            if((maze[pos_now+1] != 1 && maze[pos_now+1] != 3) && visit[pos_now+1]==0) RIGHT = 1;
            else RIGHT = 0;
        end
        else begin
            RIGHT = 0;
        end
    end
    else begin
        RIGHT = 0;
    end
end
always @(*) begin
    if(current_state==SEARCH && pos_now!=288)begin
        if(pos_now <= 271)begin
            if(maze[pos_now+17]!=1 && visit[pos_now+17]==0) DOWN = 1;
            else DOWN = 0;
        end
        else begin
            DOWN = 0;
        end
    end
    else if(current_state==SWORD && !sword_flag)begin
        if(pos_now <= 271)begin
            if((maze[pos_now+17] != 1 && maze[pos_now+17] != 3) && visit[pos_now+17]==0) DOWN = 1;
            else DOWN = 0;
        end
        else begin
            DOWN = 0;
        end
    end
    else begin
        DOWN = 0;
    end
end
always @(*) begin
    if(current_state==SEARCH && pos_now!=288)begin
        if(!is_left)begin
            if(maze[pos_now-1]!=1 && visit[pos_now-1]==0) LEFT = 1;
            else LEFT = 0;
        end
        else begin
            LEFT = 0;
        end
    end
    else if(current_state==SWORD && !sword_flag)begin
        if(!is_left)begin
            if((maze[pos_now-1] != 1 && maze[pos_now-1] != 3) && visit[pos_now-1]==0) LEFT = 1;
            else LEFT = 0;
        end
        else begin
            LEFT = 0;
        end
    end
    else begin
        LEFT = 0;
    end
end
always @(*) begin
    if(current_state==SEARCH && pos_now!=288)begin
        if(pos_now >= 17)begin
            if(maze[pos_now-17]!=1 && visit[pos_now-17]==0) UP = 1;
            else UP = 0;
        end
        else begin
            UP = 0;
        end
    end
    else if(current_state==SWORD && !sword_flag)begin
        if(pos_now >= 17)begin
            if((maze[pos_now-17] != 1 && maze[pos_now-17] != 3) && visit[pos_now-17]==0) UP = 1;
            else UP = 0;
        end
        else begin
            UP = 0;
        end
    end
    else begin
        UP = 0;
    end
end

//path recording 
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        step_cnt <= 8'd0;
    end
    else begin
        case(current_state)
        WAIT: step_cnt <= 8'd0;
        SEARCH:begin
            if (direction==4'd0 && pos_now!=288)begin
                step_cnt <= step_cnt - 1;
            end
            else if (pos_now==288) begin
                step_cnt <= step_cnt;
            end
            else begin
                step_cnt <= step_cnt + 1;
            end
        end
        default: step_cnt <= step_cnt;
        endcase
    end
end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         for(i=0; i<163; i=i+1) begin
//             path[i] <= 0;
//         end
//     end
//     else begin
//         case(current_state)
//             WAIT:begin
//                 for(j=0; j<163; j=j+1) begin
//                     path[j] <= 0;
//                 end
//             end
//             SEARCH:begin
//                 if (direction==4'd0 && pos_now != 288) begin
//                     path[step_cnt] <= 0;
//                 end
//                 else begin
//                     path[step_cnt] <= pos_now;
//                 end
//             end
//             default: path <= path;
//         endcase
//     end
// end

always @(*) begin
    case (current_state)
        SEARCH:begin
            if(pos_now==288)begin
                dir_now = 2'd3;
            end
            else begin
                if (maze[pos_now+1]!=1 && visit[pos_now+1]==0 && !is_right) begin// %17=0 means change row
                    dir_now = 2'd0;
                end
                else if (maze[pos_now+17]!=1 && visit[pos_now+17]==0 && pos_now<=271) begin// greater than 271 means last row
                    dir_now = 2'd1;
                end
                else if (maze[pos_now-1]!=1 && visit[pos_now-1]==0 && !is_left) begin
                    dir_now = 2'd2;
                end
                else if (maze[pos_now-17]!=1 && visit[pos_now-17]==0 && pos_now>=17)begin
                    dir_now = 2'd3;
                end
                else if (direction==4'd0) begin
                    if(out_dir[step_cnt-1]==2'd0)begin
                        dir_now = 2'd2;
                    end
                    else if (out_dir[step_cnt-1]==2'd2) begin
                        dir_now = 2'd0;
                    end
                    else if (out_dir[step_cnt-1]==2'd1) begin
                        dir_now = 2'd3;
                    end
                    else if (out_dir[step_cnt-1]==2'd3) begin
                        dir_now = 2'd1;
                    end
                    else begin
                        dir_now = 0;
                    end
                end
                else begin
                    dir_now = 0;
                end
            end
        end
        SWORD:begin
            if(sword_flag)begin
                dir_now = 2'd3;
            end
            else begin
                if ((maze[pos_now+1] != 1 && maze[pos_now+1] != 3) && visit[pos_now+1]==0 && !is_right) begin// %17=0 means change row
                    dir_now = 2'd0;
                end
                else if ((maze[pos_now+17] != 1 && maze[pos_now+17] != 3) && visit[pos_now+17]==0 && pos_now<=271) begin// greater than 271 means last row
                    dir_now = 2'd1;
                end
                else if ((maze[pos_now-1] != 1 && maze[pos_now-1] != 3) && visit[pos_now-1]==0 && !is_left) begin
                    dir_now = 2'd2;
                end
                else if ((maze[pos_now-17] != 1 && maze[pos_now-17] != 3) && visit[pos_now-17]==0 && pos_now>=17)begin
                    dir_now = 2'd3;
                end
                else if (direction==4'd0) begin
                    if(sword_dir[sword_cnt-1]==2'd0)begin
                        dir_now = 2'd2;
                    end
                    else if (sword_dir[sword_cnt-1]==2'd2) begin
                        dir_now = 2'd0;
                    end
                    else if (sword_dir[sword_cnt-1]==2'd1) begin
                        dir_now = 2'd3;
                    end
                    else if (sword_dir[sword_cnt-1]==2'd3) begin
                        dir_now = 2'd1;
                    end
                    else begin
                        dir_now = 0;
                    end
                end
                else begin
                    dir_now = 0;
                end
            end
        end
        default:begin
            dir_now = 0;
        end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i=0; i<162; i=i+1) begin
            out_dir[i] <= 0;
        end
    end
    else begin
        case(current_state)
            WAIT: begin
                for(j=0; j<162; j=j+1) begin
                    out_dir[j] <= 0;
                end
            end
            SEARCH:begin
                if (direction==4'd0 && pos_now != 288) begin
                    out_dir[step_cnt] <= 0;
                end
                else begin
                    out_dir[step_cnt] <= dir_now;
                end
            end
            default: out_dir <= out_dir;
        endcase
    end
end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         golden_sword <= 0;
//     end
//     else begin
//         case (current_state)
//             WAIT: begin
//                 golden_sword <= 0;
//             end
//             SEARCH:begin
//                 if(sword_flag)begin
//                     golden_sword <= pos_now;
//                 end
//                 else begin
//                     golden_sword <= golden_sword;
//                 end
//             end
//             default:golden_sword <= golden_sword;
//         endcase
//     end
// end
// -------------------------------monster check-------------------------------
always @(*) begin
    if (current_state==WAIT1) begin
        check_buf = 1;
    end
    else begin
        check_buf = 0;
    end
end
always@(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        check_cnt <= 0;
    end
    else begin
        case (current_state)
            WAIT: check_cnt <= 0;
            CHECK:begin
                check_cnt <= check_cnt + 1;
            end 
            default: begin
                check_cnt <= check_cnt;
            end
        endcase
    end
end
always @(*) begin
    if (current_state==CHECK && maze[pos_now]==3) begin
        monster = 1;
    end
    else begin
        monster = 0;
    end
end
// -------------------------------sword finding-------------------------------
always@(*)begin
    if(current_state==SWORD && maze[pos_now]==2)begin
        sword_flag = 1;
    end
    else begin
        sword_flag = 0;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        sword_cnt <= 8'd0;
    end
    else begin
        case(current_state)
        WAIT: sword_cnt <= 8'd0;
        SWORD:begin
            if (direction==4'd0 && !sword_flag)begin
                sword_cnt <= sword_cnt - 1;
            end
            else if (sword_flag) begin
                sword_cnt <= sword_cnt;
            end
            else begin
                sword_cnt <= sword_cnt + 1;
            end
        end
        default: sword_cnt <= sword_cnt;
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i=0; i<162; i=i+1) begin
            sword_dir[i] <= 0;
        end
    end
    else begin
        case(current_state)
            WAIT: begin
                for(j=0; j<162; j=j+1) begin
                    sword_dir[j] <= 0;
                end
            end
            SWORD:begin
                if (direction==4'd0 && !sword_flag) begin
                    sword_dir[sword_cnt] <= 0;
                end
                else begin
                    sword_dir[sword_cnt] <= dir_now;
                end
            end
            default: sword_dir <= sword_dir;
        endcase
    end
end
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         for(i=0; i<163; i=i+1) begin
//             sword_path[i] <= 0;
//         end
//     end
//     else begin
//         case(current_state)
//             WAIT: begin
//                 for(j=0; j<163; j=j+1) begin
//                     sword_path[j] <= 0;
//                 end
//             end
//             SWORD:begin
//                 if (direction==4'd0 && pos_now != sword_flag) begin
//                     sword_path[sword_cnt] <= 0;
//                 end
//                 else begin
//                     sword_path[sword_cnt] <= pos_now;
//                 end
//             end
//             default: sword_path <= sword_path;
//         endcase
//     end
// end

always @(*) begin
    if (current_state==WAIT2) begin
        sword_buf = 1;
    end
    else begin
        sword_buf = 0;
    end
end
// -------------------------------output logic-------------------------------
assign total = (GnB)+step_cnt;
assign GnB = sword_cnt << 1;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        out_cnt <= 0;
    end
    else begin
        case(current_state)
        WAIT: out_cnt <= 0;
        OUTPUT:begin
            if(current_state==OUTPUT && sword_cnt==0 && out_cnt != step_cnt)begin
                out_cnt <= out_cnt + 1;
            end
            else if (current_state==OUTPUT && sword_cnt!=0 && out_cnt != total) begin
                out_cnt  <= out_cnt + 1;
            end
            else begin
                out_cnt <= out_cnt;
            end
        end
        default: out_cnt <= out_cnt;
        endcase
    end
end

// always@(posedge clk or negedge rst_n) begin
// 	if(!rst_n) begin
// 		out_valid <= 0;	
// 	end
// 	else begin
// 		if(current_state == OUTPUT)begin
//             if(sword_cnt!=0 && out_cnt!=total+1)begin
//                 out_valid <= 1;
//             end
//             else if (sword_cnt==0 && out_cnt != step_cnt+1) begin
//                 out_valid <= 1;
//             end
//             else begin
//                 out_valid <= 0;
//             end
//         end
//         else begin
//             out_valid <= 0;
//         end
// 	end
// end	
// always@(posedge clk or negedge rst_n) begin
// 	if(!rst_n) begin
// 		out <= 0;	
// 	end
// 	else begin
// 		if(current_state == OUTPUT)begin
//             if(sword_cnt==0 && out_cnt != step_cnt)begin
//                 out <= out_dir[out_cnt];
//             end
//             else if (sword_cnt!=0) begin
//                 if (out_cnt < (sword_cnt+1)) begin
//                     out <= sword_dir[out_cnt];
//                 end
//                 else if (out_cnt < GnB)begin
//                     out <= {~sword_dir[GnB-1-out_cnt][1], sword_dir[GnB-1-out_cnt][0]};
//                 end
//                 else if (out_cnt != total) begin
//                     out <= out_dir[out_cnt-GnB];
//                 end
//             end
//             else begin
//                 out <= 0;
//             end
//         end
//         else begin
//             out <= 0;
//         end
// 	end
// end	
always@(*) begin
    if (!out_valid)begin
        out = 0;
    end
	else if(current_state == OUTPUT)begin
        if(sword_cnt==0 && out_cnt != step_cnt)begin
            out = out_dir[out_cnt];
        end
        else if (sword_cnt!=0) begin
            if (out_cnt < sword_cnt) begin
                out = sword_dir[out_cnt];
            end
            else if (out_cnt < GnB)begin
                out = {(~sword_dir[GnB-1-out_cnt][1]), sword_dir[GnB-1-out_cnt][0]};
            end
            else if (out_cnt != total) begin
                out = out_dir[out_cnt-GnB];
            end
            else begin
                out = 0;
            end
        end
        else begin
            out = 0;
        end
    end
    else begin
        out = 0;
    end
end	

always@(*) begin
	if(current_state == OUTPUT)begin
        if(sword_cnt!=0 && out_cnt!=total)begin
            out_valid = 1;
        end
        else if (sword_cnt==0 && (out_cnt!=step_cnt)) begin
            out_valid = 1;
        end
        else begin
            out_valid = 0;
        end
    end
    else begin
        out_valid = 0;
    end
end





endmodule
// always @(posedge clk or negedge rst_n) begin
//     if (!rst_n) begin
//         dir_now <= 2'd3;
//     end
//     else begin
//         case (current_state)
//             SEARCH:begin
//                 if(pos_now==288)begin
//                     dir_now <= 2'd3;
//                 end
//                 else begin
//                     if (maze[pos_now+1]!=1 && visit[pos_now+1]==0 && (pos_now+1)%17!=0) begin// %17=0 means change row
//                         dir_now <= 2'd0;
//                     end
//                     else if (maze[pos_now+17]!=1 && visit[pos_now+17]==0 && pos_now<=271) begin// greater than 271 means last row
//                         dir_now <= 2'd1;
//                     end
//                     else if (maze[pos_now-1]!=1 && visit[pos_now-1]==0 && pos_now%17!=0) begin
//                         dir_now <= 2'd2;
//                     end
//                     else if (maze[pos_now-17]!=1 && visit[pos_now-17]==0 && pos_now>=17)begin
//                         dir_now <= 2'd3;
//                     end
//                     else if (direction==4'd0) begin
//                         if(pos_now - path[step_cnt-1]==1)begin
//                             dir_now <= 2'd2;
//                         end
//                         else if (path[step_cnt-1] - pos_now==1) begin
//                             dir_now <= 2'd0;
//                         end
//                         else if (pos_now - path[step_cnt-1]==17) begin
//                             dir_now <= 2'd3;
//                         end
//                         else if (path[step_cnt-1] - pos_now==17) begin
//                             dir_now <= 2'd1;
//                         end
//                     end
//                 end
//             end
//             default:begin
//                 dir_now <= dir_now;
//             end
//         endcase
//     end
// end
// always @(posedge clk) begin
//     case (current_state)
//     WAIT:begin
//         for (i=0;i<19;i=i+1) begin
//             maze[0][i] <= 3'd1;
//             maze[18][i] <= 3'd1;
//             maze[i][0] <= 3'd1;
//             maze[i][18] <= 3'd1;
//         end
//     end
//     LOAD:begin
//         maze[load_cnt / 17 + 1][load_cnt % 17 + 1] <= in;
//     end
//     OUTPUT:begin
//         maze <= maze;
//     end
//     endcase
// end
// always @(posedge clk or negedge rst_n) begin // x coordinate
//     if(!rst_n)begin
//         pos_x <= 5'd1;
//     end
//     else begin
//         if (current_state==FORWARD || current_state==BACKWARD)begin
//             case (dir)
//                 RIGHT:begin
//                     pos_x <= pos_x + 5'd1;
//                 end
//                 LEFT:begin
//                     pos_x <= pos_x - 5'd1;
//                 end
//                 default:begin
//                     pos_x <= pos_x;
//                 end
//             endcase
//         end
//         else begin
//             pos_x <= pos_x;
//         end
//     end
// end
// always @(posedge clk or negedge rst_n) begin // y coordinate
//     if(!rst_n)begin
//         pos_y <= 5'd1;
//     end
//     else begin
//         if (current_state==FORWARD || current_state==BACKWARD)begin
//             case (dir)
//                 DOWN:begin
//                     pos_y <= pos_y + 5'd1;
//                 end
//                 UP:begin
//                     pos_y <= pos_y - 5'd1;
//                 end
//                 default:begin
//                     pos_y <= pos_y;
//                 end
//             endcase
//         end
//         else begin
//             pos_y <= pos_y;
//         end
//     end
// end 


// always @(posedge clk or negedge rst_n) begin
//         // asynchronous reset
//         if(!rst_n) dir <= RIGHT;
//         else dir <= next_dir;
//     end

// always @(*) begin
//         case(dir)
//             RIGHT:begin
//                 if(maze[pos_x+1][pos_y]==0) begin
//                     next_dir = RIGHT;
//                 end
//                 else if (maze[pos_x][pos_y+1]==0) begin
//                     next_dir = DOWN;
//                 end
//                 else if (maze[pos_x-1][pos_y]==0) begin
//                     next_dir = LEFT;
//                 end
//                 else next_dir = UP;
//             end
//             DOWN:begin
//                 if (maze[pos_x][pos_y+1]==0) begin
//                     next_dir = DOWN;
//                 end
//                 else if(maze[pos_x+1][pos_y]==0) begin
//                     next_dir = RIGHT;
//                 end
//                 else if (maze[pos_x-1][pos_y]==0) begin
//                     next_dir = LEFT;
//                 end
//                 else next_dir = UP;
//             end
//             LEFT:begin
//                 if (maze[pos_x-1][pos_y]==0) begin
//                     next_dir = LEFT;
//                 end
//                 else if (maze[pos_x][pos_y+1]==0) begin
//                     next_dir = DOWN;
//                 end
//                 else if(maze[pos_x+1][pos_y]==0) begin
//                     next_dir = RIGHT;
//                 end
//                 else next_dir = UP;
//             end
//             default:begin
//                 if (maze[pos_x][pos_y-1]==0) begin
//                     next_dir = UP;
//                 end
//                 else if(maze[pos_x+1][pos_y]==0) begin
//                     next_dir = RIGHT;
//                 end
//                 else if (maze[pos_x-1][pos_y]==0) begin
//                     next_dir = LEFT;
//                 end
//                 else next_dir = DOWN;
//             end
//         endcase
//     end
// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         goal <= 0;
//     end
//     else begin
//         case (current_state)
//             SEARCH:begin
//                 if(pos_now==288) goal <= 1;
//                 else goal <= 0;
//             end
//             default: goal <= 0;
//         endcase
//     end
// end
// always @(*) begin
//     if(current_state==FORWARD || current_state==BACKWARD)begin
//         if(next_step_cnt<163)begin
//             next_step_cnt = step_cnt + 1;
//         end
//         else begin
//             next_step_cnt = 0;
//         end
//     end
//     else begin
//         next_step_cnt = 0;
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if (!rst_n) begin
//         for (i=0; i<163; i=i+1) begin
//             path[i] <= 0;
//         end
//     end 
//     else begin
//         if (current_state==FORWARD)begin
//             path[0] <= dir;
//             for(i=1; i<163; i=i+1)begin
//                 path[i] <= path[i-1];
//             end
//         end
//         else if (current_state==BACKWARD) begin
            
//         end
//         else begin
//             path <= path;
//         end
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if(!rst_n)begin
//         has_sword <= 0;
//     end
//     else begin
//         if (maze[pos_x][pos_y]==2) has_sword <= 1;
//         else has_sword <= 0;
//     end
// end

// always @(posedge clk or negedge rst_n) begin
//     if (!rst_n) begin
//         for(i=0; i<17; i=i+1)begin
//             for (j=0; j<17; j=j+1) begin
//                 visited[i][j] <= 0;
//             end
//         end
//     end
//     else begin
//         if(current_state==FORWARD)begin
//             visited[pos_x-1][pos_y-1] <= 1;
//         end
//         else begin
//             visited <= visited;
//         end
//     end
// end