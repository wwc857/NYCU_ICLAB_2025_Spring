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
module MVDM(
    // input signals
    clk,
    rst_n,
    in_valid, 
    in_valid2,
    in_data,
    // output signals
    out_valid,
    out_sad
    );

input clk;
input rst_n;
input in_valid;
input in_valid2;
input [11:0] in_data;

output reg out_valid;
output reg out_sad;


parameter IDLE = 4'd0;
parameter IN_L0 = 4'd1;
parameter IN_L1 = 4'd2;
parameter WAIT = 4'd3;
parameter MV = 4'd4;
parameter CAL_P1 = 4'd5;
parameter CAL_P2 = 4'd6;
parameter MIN = 4'd7;
parameter OUT = 4'd8;
//=======================================================
//                   Reg/Wire
//=======================================================
reg [3:0] current_state, next_state;
reg write_l0, write_l1;
reg [13:0] load_cnt;
reg [7:0] cal_cnt;
reg [3:0] newline_cnt;
reg [13:0] addr_l0, addr_l1;
reg [7:0] l0_in, l1_in, sram_in;
reg l0_done, l1_done, P1_done, P2_done, ready;
reg [11:0] mvx_l0_1, mvy_l0_1, mvx_l1_1, mvy_l1_1, mvx_l0_2, mvy_l0_2, mvx_l1_2, mvy_l1_2;
reg [7:0] l0_out, l1_out;
reg [7:0] cal_bi0[0:12];
reg [7:0] cal_bi1[0:12];
reg [9:0] weight_l0[0:3];
reg [9:0] weight_l1[0:3];
reg [23:0] bi_map0 [0:44];
reg [23:0] bi_map1 [0:44];
reg [17:0] now_cal0, now_cal1;
reg [23:0] sad_p1[0:8];
reg [23:0] sad_p2[0:8];
reg [23:0] diff1, diff2, diff3, diff4, diff5, diff6, diff7, diff8, diff0;
reg [23:0]pt0_1, pt0_2, pt0_3, pt0_4, pt0_5, pt0_6, pt0_7, pt0_8, pt0_0;
reg [23:0]pt1_1, pt1_2, pt1_3, pt1_4, pt1_5, pt1_6, pt1_7, pt1_8, pt1_0;
reg [23:0] min_value;
reg [3:0] min_idx;
reg [3:0] min_cnt;
reg [55:0] out_value;
reg [5:0] out_cnt;
integer i;
//=======================================================
//                   Design
//=======================================================
//finite state machine
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) current_state <= IDLE;
    else begin current_state <= next_state;
    end
end
always @(*) begin
    case (current_state)
        IDLE:begin
            if(in_valid) next_state = IN_L0;
            else if(in_valid2) next_state = MV;
            else next_state = IDLE;
        end
        IN_L0:begin
            if(l0_done) next_state = IN_L1;
            else next_state = IN_L0;
        end
        IN_L1:begin
            if(l1_done) next_state = WAIT;
            else next_state = IN_L1;
        end
        WAIT:begin
            if(in_valid2) next_state = MV;
            else next_state = WAIT;
        end
        MV:begin
            if(!in_valid2) next_state = CAL_P1;
            else next_state = MV;
        end
        CAL_P1:begin
            if(P1_done) next_state = CAL_P2;
            else next_state = CAL_P1;
        end
        CAL_P2:begin
            if(P2_done) next_state = MIN;
            else next_state = CAL_P2;
        end
        MIN:begin
            if(ready) next_state = OUT;
            else next_state = MIN;
        end
        OUT:begin
            if(out_cnt==55) next_state = IDLE;
            else next_state = OUT;
        end
        default:next_state = current_state;
    endcase
end
//==============================================================================================================
//LOAD
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        load_cnt <= 14'd0;
    end
    else begin
        if(in_valid) begin
            if (load_cnt < 16384) load_cnt <= load_cnt + 1;
            else load_cnt <= 0;
        end
        else if (current_state == IN_L1) begin
            if (load_cnt < 16384) load_cnt <= load_cnt + 1;
            else load_cnt <= 0;
        end
        else if (in_valid2) begin
            if (load_cnt < 7) load_cnt <= load_cnt + 1;
            else load_cnt <= 0;
        end
        else begin
            load_cnt <= 0;
        end
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) l0_done <= 0;
    else begin
        if(current_state==IN_L0 && load_cnt==16383) l0_done <= 1;
        else l0_done <= 0;
    end
end 
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) l1_done <= 0;
    else begin
        if(current_state==IN_L1 && load_cnt==16383) l1_done <= 1;
        else l1_done <= 0;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        addr_l0 <= 0;
    end
    else begin
        case (current_state)
            IN_L0: addr_l0 <= load_cnt;
            MV: begin
                if(!in_valid2) addr_l0 <= (mvy_l0_1[11:4] << 7) + mvx_l0_1[11:4];
                else addr_l0 <= 0;
            end
            CAL_P1: begin 
                if(P1_done) addr_l0 <= (mvy_l0_2[11:4] << 7) + mvx_l0_2[11:4];
                else if (cal_cnt>=120) addr_l0 <= 0;
                else if(newline_cnt==10) addr_l0 <= addr_l0 + 118;
                else addr_l0 <= addr_l0 + 1;
            end
            CAL_P2: begin 
                if(cal_cnt>=120) addr_l0 <= 0;
                else if(newline_cnt==10) addr_l0 <= addr_l0 + 118;
                else addr_l0 <= addr_l0 + 1;
            end
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        addr_l1 <= 0;
    end
    else begin
        case (current_state)
            IN_L1: addr_l1 <= load_cnt;
            MV: begin
                if(!in_valid2) addr_l1 <= (mvy_l1_1[11:4] << 7) + mvx_l1_1[11:4];
                else addr_l1 <= 0;
            end
            CAL_P1: begin 
                if(P1_done) addr_l1 <= (mvy_l1_2[11:4] << 7) + mvx_l1_2[11:4];
                else if (cal_cnt>=120) addr_l1 <= 0;
                else if(newline_cnt==10) addr_l1 <= addr_l1 + 118;
                else addr_l1 <= addr_l1 + 1;
            end
            CAL_P2: begin
                if (cal_cnt>=120) addr_l1 <= 0; 
                else if(newline_cnt==10) addr_l1 <= addr_l1 + 118;
                else addr_l1 <= addr_l1 + 1;
            end
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) sram_in <= 0;
    else begin
        if(in_valid) sram_in <= in_data[11:4];
        else sram_in <= 0;
    end
end
always @(*) begin
    if(current_state==IN_L0) begin
        l0_in = sram_in;
        write_l0 = 0;
    end
    else begin
        l0_in = 0;
        write_l0 = 1;
    end
end

always @(*) begin
    if(current_state==IN_L1) begin
        l1_in = sram_in;
        write_l1 = 0;
    end
    else begin
        l1_in = 0;
        write_l1 = 1;
    end
end
//==============================================================================================================
//MV
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        mvx_l0_1 <= 0;
        mvx_l0_2 <= 0;
        mvx_l1_1 <= 0;
        mvx_l1_2 <= 0;
        mvy_l0_1 <= 0;
        mvy_l0_2 <= 0;
        mvy_l1_1 <= 0;
        mvy_l1_2 <= 0;
    end
    else begin
        if(in_valid2) begin
            case (load_cnt)
                3'd0:mvx_l0_1 <= in_data;
                3'd1:mvy_l0_1 <= in_data;
                3'd2:mvx_l1_1 <= in_data;
                3'd3:mvy_l1_1 <= in_data;
                3'd4:mvx_l0_2 <= in_data;
                3'd5:mvy_l0_2 <= in_data;
                3'd6:mvx_l1_2 <= in_data;
                3'd7:mvy_l1_2 <= in_data;
            endcase
        end
        else if (current_state==IDLE) begin
            mvx_l0_1 <= 0;
            mvx_l0_2 <= 0;
            mvx_l1_1 <= 0;
            mvx_l1_2 <= 0;
            mvy_l0_1 <= 0;
            mvy_l0_2 <= 0;
            mvy_l1_1 <= 0;
            mvy_l1_2 <= 0;
        end
        else begin
            mvx_l0_1 <= mvx_l0_1;
            mvx_l0_2 <= mvx_l0_2;
            mvx_l1_1 <= mvx_l1_1;
            mvx_l1_2 <= mvx_l1_2;
            mvy_l0_1 <= mvy_l0_1;
            mvy_l0_2 <= mvy_l0_2;
            mvy_l1_1 <= mvy_l1_1;
            mvy_l1_2 <= mvy_l1_2;
        end
    end
end
//==============================================================================================================
//CAL_P1
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) cal_cnt <= 0;
    else begin
        if (cal_cnt==147) cal_cnt <= 0;
        else if(current_state==CAL_P1) cal_cnt <= cal_cnt + 1;
        else if (current_state==CAL_P2) cal_cnt <= cal_cnt + 1;
        else cal_cnt <= 0;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) newline_cnt <= 0;
    else begin
        if (newline_cnt==10)  newline_cnt <= 0;
        else if(P1_done) newline_cnt <= 0;
        else if(current_state==CAL_P1) newline_cnt <= newline_cnt + 1;
        else if (current_state==CAL_P2)  newline_cnt <= newline_cnt + 1;
        else newline_cnt <= 0;
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        for(i=0;i<13;i=i+1)begin
            cal_bi0[i] <= 0;
        end
    end
    else if (current_state==IDLE) begin
        for(i=0;i<13;i=i+1)begin
            cal_bi0[i] <= 0;
        end
    end
    else begin
        cal_bi0[12] <= l0_out;
        for(i=0;i<12;i=i+1)begin
            cal_bi0[i] <= cal_bi0[i+1];
        end
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        for(i=0;i<13;i=i+1)begin
            cal_bi1[i] <= 0;
        end
    end
    else if (current_state==IDLE) begin
        for(i=0;i<13;i=i+1)begin
            cal_bi1[i] <= 0;
        end
    end
    else begin
        cal_bi1[12] <= l1_out;
        for(i=0;i<12;i=i+1)begin
            cal_bi1[i] <= cal_bi1[i+1];
        end
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        for(i=0;i<4;i=i+1)begin
            weight_l0[i] <= 0;
        end
    end
    else begin
        case (current_state)
            CAL_P1:begin
                weight_l0[0] <= (5'b10000-{1'b0, mvx_l0_1[3:0]}) * (5'b10000-{1'b0, mvy_l0_1[3:0]});
                weight_l0[1] <= {1'b0, mvx_l0_1[3:0]} * (5'b10000-{1'b0, mvy_l0_1[3:0]});
                weight_l0[2] <= (5'b10000-{1'b0, mvx_l0_1[3:0]}) * {1'b0, mvy_l0_1[3:0]};
                weight_l0[3] <= {1'b0, mvx_l0_1[3:0]} * {1'b0, mvy_l0_1[3:0]};
            end
            CAL_P2:begin
                weight_l0[0] <= (5'b10000-{1'b0, mvx_l0_2[3:0]}) * (5'b10000-{1'b0, mvy_l0_2[3:0]});
                weight_l0[1] <= {1'b0, mvx_l0_2[3:0]} * (5'b10000-{1'b0, mvy_l0_2[3:0]});
                weight_l0[2] <= (5'b10000-{1'b0, mvx_l0_2[3:0]}) * {1'b0, mvy_l0_2[3:0]};
                weight_l0[3] <= {1'b0, mvx_l0_2[3:0]} * {1'b0, mvy_l0_2[3:0]};
            end
            default: begin
                for(i=0;i<4;i=i+1)begin
                    weight_l0[i] <= 0;
                end
            end
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        for(i=0;i<4;i=i+1)begin
            weight_l1[i] <= 0;
        end
    end
    else begin
        case (current_state)
            CAL_P1:begin
                weight_l1[0] <= (5'b10000-{1'b0, mvx_l1_1[3:0]}) * (5'b10000-{1'b0, mvy_l1_1[3:0]}); //weight[7:0] : fraction
                weight_l1[1] <= {1'b0, mvx_l1_1[3:0]} * (5'b10000-{1'b0, mvy_l1_1[3:0]}); //weight[7:0] : fraction
                weight_l1[2] <= (5'b10000-{1'b0, mvx_l1_1[3:0]}) * {1'b0, mvy_l1_1[3:0]}; //weight[7:0] : fraction
                weight_l1[3] <= {1'b0, mvx_l1_1[3:0]} * {1'b0, mvy_l1_1[3:0]}; //weight[7:0] : fraction
            end
            CAL_P2:begin
                weight_l1[0] <= (5'b10000-{1'b0, mvx_l1_2[3:0]}) * (5'b10000-{1'b0, mvy_l1_2[3:0]}); //weight[7:0] : fraction
                weight_l1[1] <= {1'b0, mvx_l1_2[3:0]} * (5'b10000-{1'b0, mvy_l1_2[3:0]}); //weight[7:0] : fraction
                weight_l1[2] <= (5'b10000-{1'b0, mvx_l1_2[3:0]}) * {1'b0, mvy_l1_2[3:0]}; //weight[7:0] : fraction
                weight_l1[3] <= {1'b0, mvx_l1_2[3:0]} * {1'b0, mvy_l1_2[3:0]}; //weight[7:0] : fraction
            end
            default: begin
                for(i=0;i<4;i=i+1)begin
                    weight_l1[i] <= 0;
                end
            end
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        now_cal0 <= 0;
    end
    else begin
        now_cal0 <= cal_bi0[0] * weight_l0[0] + cal_bi0[1] * weight_l0[1] + cal_bi0[11] * weight_l0[2] + cal_bi0[12] * weight_l0[3];
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        now_cal1 <= 0;
    end
    else begin
        now_cal1 <= cal_bi1[0] * weight_l1[0] + cal_bi1[1] * weight_l1[1] + cal_bi1[11] * weight_l1[2] + cal_bi1[12] * weight_l1[3];
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i=0;i<45;i=i+1)begin
            bi_map0[i] <= 0;
        end
    end
    else if (current_state==IDLE) begin
        for(i=0;i<45;i=i+1)begin
            bi_map0[i] <= 0;
        end
    end
    else begin
        case (cal_cnt)
            15:bi_map0[0] <= {6'b0, now_cal0};
            16:bi_map0[1] <= {6'b0, now_cal0};
            17:bi_map0[2] <= {6'b0, now_cal0};
            18:bi_map0[3] <= {6'b0, now_cal0};
            19:bi_map0[4] <= {6'b0, now_cal0};
            20:bi_map0[5] <= {6'b0, now_cal0};
            21:bi_map0[6] <= {6'b0, now_cal0};
            22:bi_map0[7] <= {6'b0, now_cal0};
            23:bi_map0[8] <= {6'b0, now_cal0};
            24:bi_map0[9] <= {6'b0, now_cal0};
            26:bi_map0[10] <= {6'b0, now_cal0};
            27:bi_map0[11] <= {6'b0, now_cal0};
            28:bi_map0[12] <= {6'b0, now_cal0};
            29:bi_map0[13] <= {6'b0, now_cal0};
            30:bi_map0[14] <= {6'b0, now_cal0};
            31:bi_map0[15] <= {6'b0, now_cal0};
            32:bi_map0[16] <= {6'b0, now_cal0};
            33:bi_map0[17] <= {6'b0, now_cal0};
            34:bi_map0[18] <= {6'b0, now_cal0};
            35:bi_map0[19] <= {6'b0, now_cal0};
            37:bi_map0[20] <= {6'b0, now_cal0};
            38:bi_map0[21] <= {6'b0, now_cal0};
            39:bi_map0[22] <= {6'b0, now_cal0};
            40:bi_map0[23] <= {6'b0, now_cal0};
            41:bi_map0[24] <= {6'b0, now_cal0};
            42:bi_map0[25] <= {6'b0, now_cal0};
            43:bi_map0[26] <= {6'b0, now_cal0};
            44:bi_map0[27] <= {6'b0, now_cal0};
            45:bi_map0[28] <= {6'b0, now_cal0};
            46:bi_map0[29] <= {6'b0, now_cal0};
            48:bi_map0[30] <= {6'b0, now_cal0};
            49:bi_map0[31] <= {6'b0, now_cal0};
            50:bi_map0[32] <= {6'b0, now_cal0};
            51:bi_map0[33] <= {6'b0, now_cal0};
            52:bi_map0[34] <= {6'b0, now_cal0};
            53:bi_map0[35] <= {6'b0, now_cal0};
            54:bi_map0[36] <= {6'b0, now_cal0};
            55:bi_map0[37] <= {6'b0, now_cal0};
            56:bi_map0[38] <= {6'b0, now_cal0};
            57:bi_map0[39] <= {6'b0, now_cal0};
            59:bi_map0[40] <= {6'b0, now_cal0};
            60:bi_map0[41] <= {6'b0, now_cal0};
            61:bi_map0[42] <= {6'b0, now_cal0};
            62:bi_map0[43] <= {6'b0, now_cal0};
            63:bi_map0[44] <= {6'b0, now_cal0};
            64,65,66,67,68,70,71,72,73,74,75,76,77,78,79,81,82,83,84,85,86,87,88,89,90,92,93,94,95,96,97,98,99,100,101,103,104,105,106,107,108,109,110,111,112,114,115,116,117,118,119,120,121,122,123:begin
                bi_map0[44] <= {6'b0, now_cal0};
                for ( i=0 ;i<44 ;i=i+1 ) begin
                    bi_map0[i] <= bi_map0[i+1];
                end
            end
            default: bi_map0 <= bi_map0;
        endcase 
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i=0;i<45;i=i+1)begin
            bi_map1[i] <= 0;
        end
    end
    else if (current_state==IDLE) begin
        for(i=0;i<45;i=i+1)begin
            bi_map1[i] <= 0;
        end
    end
    else begin
        case (cal_cnt)
            15:bi_map1[0] <= {6'b0, now_cal1};
            16:bi_map1[1] <= {6'b0, now_cal1};
            17:bi_map1[2] <= {6'b0, now_cal1};
            18:bi_map1[3] <= {6'b0, now_cal1};
            19:bi_map1[4] <= {6'b0, now_cal1};
            20:bi_map1[5] <= {6'b0, now_cal1};
            21:bi_map1[6] <= {6'b0, now_cal1};
            22:bi_map1[7] <= {6'b0, now_cal1};
            23:bi_map1[8] <= {6'b0, now_cal1};
            24:bi_map1[9] <= {6'b0, now_cal1};
            26:bi_map1[10] <= {6'b0, now_cal1};
            27:bi_map1[11] <= {6'b0, now_cal1};
            28:bi_map1[12] <= {6'b0, now_cal1};
            29:bi_map1[13] <= {6'b0, now_cal1};
            30:bi_map1[14] <= {6'b0, now_cal1};
            31:bi_map1[15] <= {6'b0, now_cal1};
            32:bi_map1[16] <= {6'b0, now_cal1};
            33:bi_map1[17] <= {6'b0, now_cal1};
            34:bi_map1[18] <= {6'b0, now_cal1};
            35:bi_map1[19] <= {6'b0, now_cal1};
            37:bi_map1[20] <= {6'b0, now_cal1};
            38:bi_map1[21] <= {6'b0, now_cal1};
            39:bi_map1[22] <= {6'b0, now_cal1};
            40:bi_map1[23] <= {6'b0, now_cal1};
            41:bi_map1[24] <= {6'b0, now_cal1};
            42:bi_map1[25] <= {6'b0, now_cal1};
            43:bi_map1[26] <= {6'b0, now_cal1};
            44:bi_map1[27] <= {6'b0, now_cal1};
            45:bi_map1[28] <= {6'b0, now_cal1};
            46:bi_map1[29] <= {6'b0, now_cal1};
            48:bi_map1[30] <= {6'b0, now_cal1};
            49:bi_map1[31] <= {6'b0, now_cal1};
            50:bi_map1[32] <= {6'b0, now_cal1};
            51:bi_map1[33] <= {6'b0, now_cal1};
            52:bi_map1[34] <= {6'b0, now_cal1};
            53:bi_map1[35] <= {6'b0, now_cal1};
            54:bi_map1[36] <= {6'b0, now_cal1};
            55:bi_map1[37] <= {6'b0, now_cal1};
            56:bi_map1[38] <= {6'b0, now_cal1};
            57:bi_map1[39] <= {6'b0, now_cal1};
            59:bi_map1[40] <= {6'b0, now_cal1};
            60:bi_map1[41] <= {6'b0, now_cal1};
            61:bi_map1[42] <= {6'b0, now_cal1};
            62:bi_map1[43] <= {6'b0, now_cal1};
            63:bi_map1[44] <= {6'b0, now_cal1};
            64,65,66,67,68,70,71,72,73,74,75,76,77,78,79,81,82,83,84,85,86,87,88,89,90,92,93,94,95,96,97,98,99,100,101,103,104,105,106,107,108,109,110,111,112,114,115,116,117,118,119,120,121,122,123:begin
                bi_map1[44] <= {6'b0, now_cal1};
                for ( i=0 ;i<44 ;i=i+1 ) begin
                    bi_map1[i] <= bi_map1[i+1];
                end
            end
            default: bi_map1 <= bi_map1;
        endcase 
    end
end
//==============================================================================================================
//SAD
always @(*) begin
    case (cal_cnt)
        40:begin
            pt0_0 = bi_map0[0];
            pt1_0 = bi_map1[22];
        end
        41:begin
            pt0_0 = bi_map0[1];
            pt1_0 = bi_map1[23];
        end
        42:begin
            pt0_0 = bi_map0[2];
            pt1_0 = bi_map1[24];
        end
        43:begin
            pt0_0 = bi_map0[3];
            pt1_0 = bi_map1[25];
        end
        44:begin
            pt0_0 = bi_map0[4];
            pt1_0 = bi_map1[26];
        end
        45:begin
            pt0_0 = bi_map0[5];
            pt1_0 = bi_map1[27];
        end
        46:begin
            pt0_0 = bi_map0[6];
            pt1_0 = bi_map1[28];
        end
        47:begin
            pt0_0 = bi_map0[7];
            pt1_0 = bi_map1[29];
        end
        51:begin
            pt0_0 = bi_map0[10];
            pt1_0 = bi_map1[32];
        end
        52:begin
            pt0_0 = bi_map0[11];
            pt1_0 = bi_map1[33];
        end
        53:begin
            pt0_0 = bi_map0[12];
            pt1_0 = bi_map1[34];
        end
        54:begin
            pt0_0 = bi_map0[13];
            pt1_0 = bi_map1[35];
        end
        55:begin
            pt0_0 = bi_map0[14];
            pt1_0 = bi_map1[36];
        end
        56:begin
            pt0_0 = bi_map0[15];
            pt1_0 = bi_map1[37];
        end
        57:begin
            pt0_0 = bi_map0[16];
            pt1_0 = bi_map1[38];
        end
        58:begin
            pt0_0 = bi_map0[17];
            pt1_0 = bi_map1[39];
        end
        62:begin
            pt0_0 = bi_map0[20];
            pt1_0 = bi_map1[42];
        end
        63:begin
            pt0_0 = bi_map0[21];
            pt1_0 = bi_map1[43];
        end
        64,65,66,67,68,69,73,74,75,76,77,78,79,80,84,85,86,87,88,89,90,91,95,96,97,98,99,100,101,102,106,107,108,109,110,111,112,113,117,118,119,120,121,122,123,124:begin
            pt0_0 = bi_map0[22];
            pt1_0 = bi_map1[44];
        end
        default: begin
            pt0_0 = 0;
            pt1_0 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        51:begin
            pt0_1 = bi_map0[10];
            pt1_1 = bi_map1[12];
        end
        52:begin
            pt0_1 = bi_map0[11];
            pt1_1 = bi_map1[13];
        end
        53:begin
            pt0_1 = bi_map0[12];
            pt1_1 = bi_map1[14];
        end
        54:begin
            pt0_1 = bi_map0[13];
            pt1_1 = bi_map1[15];
        end
        55:begin
            pt0_1 = bi_map0[14];
            pt1_1 = bi_map1[16];
        end
        56:begin
            pt0_1 = bi_map0[15];
            pt1_1 = bi_map1[17];
        end
        57:begin
            pt0_1 = bi_map0[16];
            pt1_1 = bi_map1[18];
        end
        58:begin
            pt0_1 = bi_map0[17];
            pt1_1 = bi_map1[19];
        end
        62:begin
            pt0_1 = bi_map0[20];
            pt1_1 = bi_map1[22];
        end
        63:begin
            pt0_1 = bi_map0[21];
            pt1_1 = bi_map1[23];
        end
        64,65,66,67,68,69,73,74,75,76,77,78,79,80,84,85,86,87,88,89,90,91,95,96,97,98,99,100,101,102,106,107,108,109,110,111,112,113,117,118,119,120,121,122,123,124:begin
            pt0_1 = bi_map0[22];
            pt1_1 = bi_map1[24];
        end
        127:begin
            pt0_1 = bi_map0[25];
            pt1_1 = bi_map1[27];
        end
        128:begin
            pt0_1 = bi_map0[26];
            pt1_1 = bi_map1[28];
        end
        129:begin
            pt0_1 = bi_map0[27];
            pt1_1 = bi_map1[29];
        end
        130:begin
            pt0_1 = bi_map0[28];
            pt1_1 = bi_map1[30];
        end
        131:begin
            pt0_1 = bi_map0[29];
            pt1_1 = bi_map1[31];
        end
        132:begin
            pt0_1 = bi_map0[30];
            pt1_1 = bi_map1[32];
        end
        133:begin
            pt0_1 = bi_map0[31];
            pt1_1 = bi_map1[33];
        end
        134:begin
            pt0_1 = bi_map0[32];
            pt1_1 = bi_map1[34];
        end
        default: begin
            pt0_1 = 0;
            pt1_1 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        62:begin
            pt0_2 = bi_map0[20];
            pt1_2 = bi_map1[2];
        end
        63:begin
            pt0_2 = bi_map0[21];
            pt1_2 = bi_map1[3];
        end
        64,65,66,67,68,69,73,74,75,76,77,78,79,80,84,85,86,87,88,89,90,91,95,96,97,98,99,100,101,102,106,107,108,109,110,111,112,113,117,118,119,120,121,122,123,124:begin
            pt0_2 = bi_map0[22];
            pt1_2 = bi_map1[4];
        end
        127:begin
            pt0_2 = bi_map0[25];
            pt1_2 = bi_map1[7];
        end
        128:begin
            pt0_2 = bi_map0[26];
            pt1_2 = bi_map1[8];
        end
        129:begin
            pt0_2 = bi_map0[27];
            pt1_2 = bi_map1[9];
        end
        130:begin
            pt0_2 = bi_map0[28];
            pt1_2 = bi_map1[10];
        end
        131:begin
            pt0_2 = bi_map0[29];
            pt1_2 = bi_map1[11];
        end
        132:begin
            pt0_2 = bi_map0[30];
            pt1_2 = bi_map1[12];
        end
        133:begin
            pt0_2 = bi_map0[31];
            pt1_2 = bi_map1[13];
        end
        134:begin
            pt0_2 = bi_map0[32];
            pt1_2 = bi_map1[14];
        end
        137:begin
            pt0_2 = bi_map0[35];
            pt1_2 = bi_map1[17];
        end
        138:begin
            pt0_2 = bi_map0[36];
            pt1_2 = bi_map1[18];
        end
        139:begin
            pt0_2 = bi_map0[37];
            pt1_2 = bi_map1[19];
        end
        140:begin
            pt0_2 = bi_map0[38];
            pt1_2 = bi_map1[20];
        end
        141:begin
            pt0_2 = bi_map0[39];
            pt1_2 = bi_map1[21];
        end
        142:begin
            pt0_2 = bi_map0[40];
            pt1_2 = bi_map1[22];
        end
        143:begin
            pt0_2 = bi_map0[41];
            pt1_2 = bi_map1[23];
        end
        144:begin
            pt0_2 = bi_map0[42];
            pt1_2 = bi_map1[24];
        end
        default: begin
            pt0_2 = 0;
            pt1_2 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        41:begin
            pt0_3 = bi_map0[1];
            pt1_3 = bi_map1[21];
        end
        42:begin
            pt0_3 = bi_map0[2];
            pt1_3 = bi_map1[22];
        end
        43:begin
            pt0_3 = bi_map0[3];
            pt1_3 = bi_map1[23];
        end
        44:begin
            pt0_3 = bi_map0[4];
            pt1_3 = bi_map1[24];
        end
        45:begin
            pt0_3 = bi_map0[5];
            pt1_3 = bi_map1[25];
        end
        46:begin
            pt0_3 = bi_map0[6];
            pt1_3 = bi_map1[26];
        end
        47:begin
            pt0_3 = bi_map0[7];
            pt1_3 = bi_map1[27];
        end
        48:begin
            pt0_3 = bi_map0[8];
            pt1_3 = bi_map1[28];
        end
        52:begin
            pt0_3 = bi_map0[11];
            pt1_3 = bi_map1[31];
        end
        53:begin
            pt0_3 = bi_map0[12];
            pt1_3 = bi_map1[32];
        end
        54:begin
            pt0_3 = bi_map0[13];
            pt1_3 = bi_map1[33];
        end
        55:begin
            pt0_3 = bi_map0[14];
            pt1_3 = bi_map1[34];
        end
        56:begin
            pt0_3 = bi_map0[15];
            pt1_3 = bi_map1[35];
        end
        57:begin
            pt0_3 = bi_map0[16];
            pt1_3 = bi_map1[36];
        end
        58:begin
            pt0_3 = bi_map0[17];
            pt1_3 = bi_map1[37];
        end
        59:begin
            pt0_3 = bi_map0[18];
            pt1_3 = bi_map1[38];
        end
        63:begin
            pt0_3 = bi_map0[21];
            pt1_3 = bi_map1[41];
        end
        64,65,66,67,68,69,71,74,75,76,77,78,79,80,82,85,86,87,88,89,90,91,93,96,97,98,99,100,101,102,104,107,108,109,110,111,112,113,115,118,119,120,121,122,123,124:begin
            pt0_3 = bi_map0[22];
            pt1_3 = bi_map1[42];
        end
        125:begin
            pt0_3 = bi_map0[23];
            pt1_3 = bi_map1[43];
        end
        default: begin
            pt0_3 = 0;
            pt1_3 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        52:begin
            pt0_4 = bi_map0[11];
            pt1_4 = bi_map1[11];
        end
        53:begin
            pt0_4 = bi_map0[12];
            pt1_4 = bi_map1[12];
        end
        54:begin
            pt0_4 = bi_map0[13];
            pt1_4 = bi_map1[13];
        end
        55:begin
            pt0_4 = bi_map0[14];
            pt1_4 = bi_map1[14];
        end
        56:begin
            pt0_4 = bi_map0[15];
            pt1_4 = bi_map1[15];
        end
        57:begin
            pt0_4 = bi_map0[16];
            pt1_4 = bi_map1[16];
        end
        58:begin
            pt0_4 = bi_map0[17];
            pt1_4 = bi_map1[17];
        end
        59:begin
            pt0_4 = bi_map0[18];
            pt1_4 = bi_map1[18];
        end
        63:begin
            pt0_4 = bi_map0[21];
            pt1_4 = bi_map1[21];
        end
        64,65,66,67,68,69,71,74,75,76,77,78,79,80,82,85,86,87,88,89,90,91,93,96,97,98,99,100,101,102,104,107,108,109,110,111,112,113,115,118,119,120,121,122,123,124:begin
            pt0_4 = bi_map0[22];
            pt1_4 = bi_map1[22];
        end
        125:begin
            pt0_4 = bi_map0[23];
            pt1_4 = bi_map1[23];
        end
        128:begin
            pt0_4 = bi_map0[26];
            pt1_4 = bi_map1[26];
        end
        129:begin
            pt0_4 = bi_map0[27];
            pt1_4 = bi_map1[27];
        end
        130:begin
            pt0_4 = bi_map0[28];
            pt1_4 = bi_map1[28];
        end
        131:begin
            pt0_4 = bi_map0[29];
            pt1_4 = bi_map1[29];
        end
        132:begin
            pt0_4 = bi_map0[30];
            pt1_4 = bi_map1[30];
        end
        133:begin
            pt0_4 = bi_map0[31];
            pt1_4 = bi_map1[31];
        end
        134:begin
            pt0_4 = bi_map0[32];
            pt1_4 = bi_map1[32];
        end
        135:begin
            pt0_4 = bi_map0[33];
            pt1_4 = bi_map1[33];
        end
        default: begin
            pt0_4 = 0;
            pt1_4 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        63:begin
            pt0_5 = bi_map0[21];
            pt1_5 = bi_map1[1];
        end
        64,65,66,67,68,69,71,74,75,76,77,78,79,80,82,85,86,87,88,89,90,91,93,96,97,98,99,100,101,102,104,107,108,109,110,111,112,113,115,118,119,120,121,122,123,124:begin
            pt0_5 = bi_map0[22];
            pt1_5 = bi_map1[2];
        end
        125:begin
            pt0_5 = bi_map0[23];
            pt1_5 = bi_map1[3];
        end
        128:begin
            pt0_5 = bi_map0[26];
            pt1_5 = bi_map1[6];
        end
        129:begin
            pt0_5 = bi_map0[27];
            pt1_5 = bi_map1[7];
        end
        130:begin
            pt0_5 = bi_map0[28];
            pt1_5 = bi_map1[8];
        end
        131:begin
            pt0_5 = bi_map0[29];
            pt1_5 = bi_map1[9];
        end
        132:begin
            pt0_5 = bi_map0[30];
            pt1_5 = bi_map1[10];
        end
        133:begin
            pt0_5 = bi_map0[31];
            pt1_5 = bi_map1[11];
        end
        134:begin
            pt0_5 = bi_map0[32];
            pt1_5 = bi_map1[12];
        end
        135:begin
            pt0_5 = bi_map0[33];
            pt1_5 = bi_map1[13];
        end
        138:begin
            pt0_5 = bi_map0[36];
            pt1_5 = bi_map1[16];
        end
        139:begin
            pt0_5 = bi_map0[37];
            pt1_5 = bi_map1[17];
        end
        140:begin
            pt0_5 = bi_map0[38];
            pt1_5 = bi_map1[18];
        end
        141:begin
            pt0_5 = bi_map0[39];
            pt1_5 = bi_map1[19];
        end
        142:begin
            pt0_5 = bi_map0[40];
            pt1_5 = bi_map1[20];
        end
        143:begin
            pt0_5 = bi_map0[41];
            pt1_5 = bi_map1[21];
        end
        144:begin
            pt0_5 = bi_map0[42];
            pt1_5 = bi_map1[22];
        end
        145:begin
            pt0_5 = bi_map0[43];
            pt1_5 = bi_map1[23];
        end
        default: begin
            pt0_5 = 0;
            pt1_5 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        42:begin
            pt0_6 = bi_map0[2];
            pt1_6 = bi_map1[20];
        end
        43:begin
            pt0_6 = bi_map0[3];
            pt1_6 = bi_map1[21];
        end
        44:begin
            pt0_6 = bi_map0[4];
            pt1_6 = bi_map1[22];
        end
        45:begin
            pt0_6 = bi_map0[5];
            pt1_6 = bi_map1[23];
        end
        46:begin
            pt0_6 = bi_map0[6];
            pt1_6 = bi_map1[24];
        end
        47:begin
            pt0_6 = bi_map0[7];
            pt1_6 = bi_map1[25];
        end
        48:begin
            pt0_6 = bi_map0[8];
            pt1_6 = bi_map1[26];
        end
        49:begin
            pt0_6 = bi_map0[9];
            pt1_6 = bi_map1[27];
        end
        53:begin
            pt0_6 = bi_map0[12];
            pt1_6 = bi_map1[30];
        end
        54:begin
            pt0_6 = bi_map0[13];
            pt1_6 = bi_map1[31];
        end
        55:begin
            pt0_6 = bi_map0[14];
            pt1_6 = bi_map1[32];
        end
        56:begin
            pt0_6 = bi_map0[15];
            pt1_6 = bi_map1[33];
        end
        57:begin
            pt0_6 = bi_map0[16];
            pt1_6 = bi_map1[34];
        end
        58:begin
            pt0_6 = bi_map0[17];
            pt1_6 = bi_map1[35];
        end
        59:begin
            pt0_6 = bi_map0[18];
            pt1_6 = bi_map1[36];
        end
        60:begin
            pt0_6 = bi_map0[19];
            pt1_6 = bi_map1[37];
        end
        64,65,66,67,68,69,72,71,75,76,77,78,79,80,83,82,86,87,88,89,90,91,94,93,97,98,99,100,101,102,105,104,108,109,110,111,112,113,116,115,119,120,121,122,123,124:begin
            pt0_6 = bi_map0[22];
            pt1_6 = bi_map1[40];
        end
        125:begin
            pt0_6 = bi_map0[23];
            pt1_6 = bi_map1[41];
        end
        126:begin
            pt0_6 = bi_map0[24];
            pt1_6 = bi_map1[42];
        end
        default: begin
            pt0_6 = 0;
            pt1_6 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        53:begin
            pt0_7 = bi_map0[12];
            pt1_7 = bi_map1[10];
        end
        54:begin
            pt0_7 = bi_map0[13];
            pt1_7 = bi_map1[11];
        end
        55:begin
            pt0_7 = bi_map0[14];
            pt1_7 = bi_map1[12];
        end
        56:begin
            pt0_7 = bi_map0[15];
            pt1_7 = bi_map1[13];
        end
        57:begin
            pt0_7 = bi_map0[16];
            pt1_7 = bi_map1[14];
        end
        58:begin
            pt0_7 = bi_map0[17];
            pt1_7 = bi_map1[15];
        end
        59:begin
            pt0_7 = bi_map0[18];
            pt1_7 = bi_map1[16];
        end
        60:begin
            pt0_7 = bi_map0[19];
            pt1_7 = bi_map1[17];
        end
        64,65,66,67,68,69,72,71,75,76,77,78,79,80,83,82,86,87,88,89,90,91,94,93,97,98,99,100,101,102,105,104,108,109,110,111,112,113,116,115,119,120,121,122,123,124:begin
            pt0_7 = bi_map0[22];
            pt1_7 = bi_map1[20];
        end
        125:begin
            pt0_7 = bi_map0[23];
            pt1_7 = bi_map1[21];
        end
        126:begin
            pt0_7 = bi_map0[24];
            pt1_7 = bi_map1[22];
        end
        129:begin
            pt0_7 = bi_map0[27];
            pt1_7 = bi_map1[25];
        end
        130:begin
            pt0_7 = bi_map0[28];
            pt1_7 = bi_map1[26];
        end
        131:begin
            pt0_7 = bi_map0[29];
            pt1_7 = bi_map1[27];
        end
        132:begin
            pt0_7 = bi_map0[30];
            pt1_7 = bi_map1[28];
        end
        133:begin
            pt0_7 = bi_map0[31];
            pt1_7 = bi_map1[29];
        end
        134:begin
            pt0_7 = bi_map0[32];
            pt1_7 = bi_map1[30];
        end
        135:begin
            pt0_7 = bi_map0[33];
            pt1_7 = bi_map1[31];
        end
        136:begin
            pt0_7 = bi_map0[34];
            pt1_7 = bi_map1[32];
        end
        default: begin
            pt0_7 = 0;
            pt1_7 = 0;
        end
    endcase
end
always @(*) begin
    case (cal_cnt)
        64,65,66,67,68,69,72,71,75,76,77,78,79,80,83,82,86,87,88,89,90,91,94,93,97,98,99,100,101,102,105,104,108,109,110,111,112,113,116,115,119,120,121,122,123,124:begin
            pt0_8 = bi_map0[22];
            pt1_8 = bi_map1[0];
        end
        125:begin
            pt0_8 = bi_map0[23];
            pt1_8 = bi_map1[1];
        end
        126:begin
            pt0_8 = bi_map0[24];
            pt1_8 = bi_map1[2];
        end
        129:begin
            pt0_8 = bi_map0[27];
            pt1_8 = bi_map1[5];
        end
        130:begin
            pt0_8 = bi_map0[28];
            pt1_8 = bi_map1[6];
        end
        131:begin
            pt0_8 = bi_map0[29];
            pt1_8 = bi_map1[7];
        end
        132:begin
            pt0_8 = bi_map0[30];
            pt1_8 = bi_map1[8];
        end
        133:begin
            pt0_8 = bi_map0[31];
            pt1_8 = bi_map1[9];
        end
        134:begin
            pt0_8 = bi_map0[32];
            pt1_8 = bi_map1[10];
        end
        135:begin
            pt0_8 = bi_map0[33];
            pt1_8 = bi_map1[11];
        end
        136:begin
            pt0_8 = bi_map0[34];
            pt1_8 = bi_map1[12];
        end
        139:begin
            pt0_8 = bi_map0[37];
            pt1_8 = bi_map1[15];
        end
        140:begin
            pt0_8 = bi_map0[38];
            pt1_8 = bi_map1[16];
        end
        141:begin
            pt0_8 = bi_map0[39];
            pt1_8 = bi_map1[17];
        end
        142:begin
            pt0_8 = bi_map0[40];
            pt1_8 = bi_map1[18];
        end
        143:begin
            pt0_8 = bi_map0[41];
            pt1_8 = bi_map1[19];
        end
        144:begin
            pt0_8 = bi_map0[42];
            pt1_8 = bi_map1[20];
        end
        145:begin
            pt0_8 = bi_map0[43];
            pt1_8 = bi_map1[21];
        end
        146:begin
            pt0_8 = bi_map0[44];
            pt1_8 = bi_map1[22];
        end
        default: begin
            pt0_8 = 0;
            pt1_8 = 0;
        end
    endcase
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff0 <= 0;
    else begin
        diff0 <= (pt0_0 > pt1_0) ? (pt0_0 - pt1_0) : (pt1_0 - pt0_0);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff1 <= 0;
    else begin
        diff1 <= (pt0_1 > pt1_1) ? (pt0_1 - pt1_1) : (pt1_1 - pt0_1);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff2 <= 0;
    else begin
        diff2 <= (pt0_2 > pt1_2) ? (pt0_2 - pt1_2) : (pt1_2 - pt0_2);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff3 <= 0;
    else begin
        diff3 <= (pt0_3 > pt1_3) ? (pt0_3 - pt1_3) : (pt1_3 - pt0_3);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff4 <= 0;
    else begin
        diff4 <= (pt0_4 > pt1_4) ? (pt0_4 - pt1_4) : (pt1_4 - pt0_4);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff5 <= 0;
    else begin
        diff5 <= (pt0_5 > pt1_5) ? (pt0_5 - pt1_5) : (pt1_5 - pt0_5);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff6 <= 0;
    else begin
        diff6 <= (pt0_6 > pt1_6) ? (pt0_6 - pt1_6) : (pt1_6 - pt0_6);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff7 <= 0;
    else begin
        diff7 <= (pt0_7 > pt1_7) ? (pt0_7 - pt1_7) : (pt1_7 - pt0_7);
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) diff8 <= 0;
    else begin
        diff8 <= (pt0_8 > pt1_8) ? (pt0_8 - pt1_8) : (pt1_8 - pt0_8);
    end
end
// assign diff0 = (pt0_0 > pt1_0) ? (pt0_0 - pt1_0) : (pt1_0 - pt0_0);
// assign diff1 = (pt0_1 > pt1_1) ? (pt0_1 - pt1_1) : (pt1_1 - pt0_1);
// assign diff2 = (pt0_2 > pt1_2) ? (pt0_2 - pt1_2) : (pt1_2 - pt0_2);
// assign diff3 = (pt0_3 > pt1_3) ? (pt0_3 - pt1_3) : (pt1_3 - pt0_3);
// assign diff4 = (pt0_4 > pt1_4) ? (pt0_4 - pt1_4) : (pt1_4 - pt0_4);
// assign diff5 = (pt0_5 > pt1_5) ? (pt0_5 - pt1_5) : (pt1_5 - pt0_5);
// assign diff6 = (pt0_6 > pt1_6) ? (pt0_6 - pt1_6) : (pt1_6 - pt0_6);
// assign diff7 = (pt0_7 > pt1_7) ? (pt0_7 - pt1_7) : (pt1_7 - pt0_7);
// assign diff8 = (pt0_8 > pt1_8) ? (pt0_8 - pt1_8) : (pt1_8 - pt0_8);

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        for(i=0;i<9;i=i+1)begin
            sad_p1[i] <= 0;
        end
    end
    else if (current_state==IDLE) begin
        for(i=0;i<9;i=i+1)begin
            sad_p1[i] <= 0;
        end
    end
    else begin
        case (current_state)
            CAL_P1:begin
                sad_p1[0] <= sad_p1[0] + diff0;
                sad_p1[1] <= sad_p1[1] + diff1;
                sad_p1[2] <= sad_p1[2] + diff2;
                sad_p1[3] <= sad_p1[3] + diff3;
                sad_p1[4] <= sad_p1[4] + diff4;
                sad_p1[5] <= sad_p1[5] + diff5;
                sad_p1[6] <= sad_p1[6] + diff6;
                sad_p1[7] <= sad_p1[7] + diff7;
                sad_p1[8] <= sad_p1[8] + diff8;
            end
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) P1_done <= 0;
    else begin
        if (current_state==CAL_P1 && cal_cnt==146) P1_done <= 1;
        else P1_done <= 0;
    end
end
//==============================================================================================================
//CAL_P2
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        for(i=0;i<9;i=i+1)begin
            sad_p2[i] <= 0;
        end
    end
    else if (current_state==IDLE) begin
        for(i=0;i<9;i=i+1)begin
            sad_p2[i] <= 0;
        end
    end
    else begin
        case (current_state)
            CAL_P2:begin
                sad_p2[0] <= sad_p2[0] + diff0;
                sad_p2[1] <= sad_p2[1] + diff1;
                sad_p2[2] <= sad_p2[2] + diff2;
                sad_p2[3] <= sad_p2[3] + diff3;
                sad_p2[4] <= sad_p2[4] + diff4;
                sad_p2[5] <= sad_p2[5] + diff5;
                sad_p2[6] <= sad_p2[6] + diff6;
                sad_p2[7] <= sad_p2[7] + diff7;
                sad_p2[8] <= sad_p2[8] + diff8;
            end
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) P2_done <= 0;
    else begin
        if (current_state==CAL_P2&& cal_cnt==146) P2_done <= 1;
        else P2_done <= 0;
    end
end
//==============================================================================================================
//MIN
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) min_cnt <= 0;
    else begin
        case (current_state)
            CAL_P2:begin
                if(next_state==MIN) min_cnt <= 0;
                else min_cnt <= min_cnt + 1; 
            end
            MIN: min_cnt <= min_cnt + 1;
            default: min_cnt <= 0;
        endcase
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) min_value <= 0;
    else begin
        if(current_state==CAL_P1 && next_state==CAL_P2) min_value <= sad_p1[0];
        else if(current_state==CAL_P2 && next_state==CAL_P2) begin
            if(sad_p1[min_cnt]<min_value) min_value <= sad_p1[min_cnt];
        end
        else if (current_state==CAL_P2 && next_state==MIN) min_value <= sad_p2[0];
        else if(current_state==MIN) begin
            if(sad_p2[min_cnt]<min_value) begin
                min_value <= sad_p2[min_cnt];
            end
        end
        else begin
            min_value <= 0;
        end
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) min_idx <= 0;
    else begin
        if(current_state==CAL_P1 && next_state==CAL_P2) min_idx <= 0;
        else if(current_state==CAL_P2 && next_state==CAL_P2) begin
            if(sad_p1[min_cnt]<min_value) begin
                min_idx <= min_cnt;
            end
        end
        else if (current_state==CAL_P2 && next_state==MIN) min_idx <= 0;
        else if(current_state==MIN) begin
            if(sad_p2[min_cnt]<min_value) begin
                min_idx <= min_cnt;
            end
        end
        else begin
            min_idx <= 0;
        end
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_value <= 0;
    else begin
        if(current_state==CAL_P2 && min_cnt==8) begin
            out_value[27:0] <= {min_idx, min_value};
        end
        else if(current_state==MIN && min_cnt==9) begin
            out_value[55:28] <= {min_idx, min_value};
        end
        else if (current_state==OUT) begin
            out_value <= out_value >> 1; 
        end
    end
end
always @(*) begin
    if(current_state==MIN && min_cnt==9) ready = 1;
    else ready = 0;
end
//==============================================================================================================
//OUTPUT
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_valid <= 0;
    else begin
        if(current_state==OUT) begin
            out_valid <= 1;
        end 
        else begin
            out_valid <= 0;
        end
    end
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_sad <= 0;
    else begin
        if(current_state==OUT)begin
            out_sad <= out_value[0];
        end
        else begin
            out_sad <= 0;
        end
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) out_cnt <= 0;
    else begin
        if(current_state==OUT) begin
            out_cnt <= out_cnt + 1;
        end
        else begin
            out_cnt <= 0;
        end
    end
end




//=======================================================
//                   Memory
//=======================================================

L0 mem0(
    // Address bits A0~A13
    .A0(addr_l0[0]),  .A1(addr_l0[1]),  .A2(addr_l0[2]),  .A3(addr_l0[3]),
    .A4(addr_l0[4]),  .A5(addr_l0[5]),  .A6(addr_l0[6]),  .A7(addr_l0[7]),
    .A8(addr_l0[8]),  .A9(addr_l0[9]),  .A10(addr_l0[10]),.A11(addr_l0[11]),
    .A12(addr_l0[12]),.A13(addr_l0[13]),

    // Data Output DO0~DO7
    .DO0(l0_out[0]), .DO1(l0_out[1]), .DO2(l0_out[2]), .DO3(l0_out[3]),
    .DO4(l0_out[4]), .DO5(l0_out[5]), .DO6(l0_out[6]), .DO7(l0_out[7]),

    // Data Input DI0~DI7
    .DI0(l0_in[0]), .DI1(l0_in[1]), .DI2(l0_in[2]), .DI3(l0_in[3]),
    .DI4(l0_in[4]), .DI5(l0_in[5]), .DI6(l0_in[6]), .DI7(l0_in[7]),

    // Control signals
    .CK(clk),
    .WEB(write_l0),  // 0 = write, 1 = read
    .OE(1'b1),
    .CS(1'b1)
);

L1 mem1(
    // Address bits A0~A13
    .A0(addr_l1[0]),  .A1(addr_l1[1]),  .A2(addr_l1[2]),  .A3(addr_l1[3]),
    .A4(addr_l1[4]),  .A5(addr_l1[5]),  .A6(addr_l1[6]),  .A7(addr_l1[7]),
    .A8(addr_l1[8]),  .A9(addr_l1[9]),  .A10(addr_l1[10]),.A11(addr_l1[11]),
    .A12(addr_l1[12]),.A13(addr_l1[13]),

    // Data Output DO0~DO7
    .DO0(l1_out[0]), .DO1(l1_out[1]), .DO2(l1_out[2]), .DO3(l1_out[3]),
    .DO4(l1_out[4]), .DO5(l1_out[5]), .DO6(l1_out[6]), .DO7(l1_out[7]),

    // Data Input DI0~DI7
    .DI0(l1_in[0]), .DI1(l1_in[1]), .DI2(l1_in[2]), .DI3(l1_in[3]),
    .DI4(l1_in[4]), .DI5(l1_in[5]), .DI6(l1_in[6]), .DI7(l1_in[7]),

    // Control signals
    .CK(clk),
    .WEB(write_l1),  // 0 = write, 1 = read
    .OE(1'b1),
    .CS(1'b1)
);

endmodule