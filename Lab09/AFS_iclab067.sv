//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//    (C) Copyright System Integration and Silicon Implementation Laboratory
//    All Right Reserved
//		Date		: 2025/4
//		Version		: v1.0
//   	File Name   : AFS.sv
//   	Module Name : AFS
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
module AFS(input clk, INF.AFS_inf inf);
import usertype::*;
    //==============================================//
    //              logic declaration               //
    // ============================================ //
state_type current_state, next_state;
Action act_reg;
Strategy_Type strategy_reg;
Mode mode_reg;
Date date_reg;
Data_No data_no_reg;
Stock flower_type[0:3];
Data_Dir dram_data;
Warn_Msg warn_message;
logic complete_reg, expire, out_of_stock, excess_stock;
logic excess_rose, excess_lily, excess_carnation, excess_babybreath;
logic [9:0] purchase_Rose, purchase_Rose_comb;
logic [9:0] purchase_Lily, purchase_Lily_comb;
logic [9:0] purchase_Carnation, purchase_Carnation_comb;
logic [1:0] flower_cnt;
logic [9:0] purchase_Baby_Breath, purchase_Baby_Breath_comb;
//======================================================
//                Finite State Machine                 
//======================================================
always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) current_state <= IDLE;
    else current_state <= next_state;
end
always_comb begin
    
    case (current_state)
        IDLE: begin
            if (inf.sel_action_valid)begin
                case(inf.D.d_act[0])
                    Purchase: next_state = COLLECT_PURCHASE;
                    Restock: next_state = COLLECT_RESTOCK;
                    Check_Valid_Date: next_state = COLLECT_CVD;
                    default: next_state = current_state;
                endcase
            end
            else next_state = IDLE;
        end 
        COLLECT_PURCHASE: begin
            if(inf.data_no_valid) next_state = READ_ADDRESS;
            else next_state = COLLECT_PURCHASE;
        end
        READ_ADDRESS: begin
            if(inf.AR_READY) next_state = WAIT_DATA;
            else next_state = READ_ADDRESS;
        end
        WAIT_DATA: begin
            if(inf.R_VALID) begin
                if(act_reg == Restock) next_state = UPDATE_RESTOCK;
                else next_state = DATE_CHECK;
            end 
            else next_state = WAIT_DATA;
        end
        DATE_CHECK: begin
            if(act_reg == Purchase) begin
                if(expire) next_state = OUTPUT;
                else next_state = CHECK_STOCK;
            end
            else next_state = OUTPUT;
        end
        CHECK_STOCK: begin
            if(out_of_stock) next_state = OUTPUT;
            else next_state = SUBSTRACT_STOCK;
        end
        SUBSTRACT_STOCK: next_state = WRITE_DRAM;
        WRITE_DRAM: begin
            if(inf.W_READY) next_state = RESPONSE;
            else next_state = WRITE_DRAM;
        end
        RESPONSE: begin
            if(inf.B_VALID) next_state = OUTPUT;
            else next_state = RESPONSE;
        end
        UPDATE_RESTOCK: next_state = WRITE_DRAM;
        COLLECT_RESTOCK: begin
            if(flower_cnt == 3) next_state = READ_ADDRESS;
            else next_state = COLLECT_RESTOCK;
        end
        COLLECT_CVD: begin
            if(inf.data_no_valid) next_state = READ_ADDRESS;
            else next_state = COLLECT_CVD;
        end
        OUTPUT: next_state = IDLE;
        default: next_state = current_state;
    endcase
end

//======================================================
//                   Input Storation                 
//======================================================
always_ff @(posedge clk) begin
    if(inf.sel_action_valid) act_reg <= inf.D.d_act[0];
    else act_reg <= act_reg;
end

always_ff @(posedge clk) begin
    if(inf.strategy_valid) strategy_reg <= inf.D.d_strategy[0];
    else strategy_reg <= strategy_reg;
end

always_ff @(posedge clk) begin
    if(inf.mode_valid) mode_reg <= inf.D.d_mode[0];
    else mode_reg <= mode_reg;
end

always_ff @(posedge clk) begin
    if(inf.date_valid) date_reg <= inf.D.d_date[0];
    else date_reg <= date_reg;
end

always_ff @(posedge clk) begin
    if(inf.data_no_valid) data_no_reg <= inf.D.d_data_no[0];
    else data_no_reg <= data_no_reg;
end

always_ff @(posedge clk) begin
    if(inf.restock_valid) begin
        flower_type[3] <= inf.D.d_stock[0];
        flower_type[2] <= flower_type[3];
        flower_type[1] <= flower_type[2];
        flower_type[0] <= flower_type[1];
    end
    else begin
        flower_type[3] <= flower_type[3];
        flower_type[2] <= flower_type[2];
        flower_type[1] <= flower_type[1];
        flower_type[0] <= flower_type[0];
    end
end

//======================================================
//                Action : Purchase                 
//======================================================
always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.AR_VALID <= 0;
    else begin
        if(current_state == READ_ADDRESS) inf.AR_VALID <= 1;
        else inf.AR_VALID <= 0;
    end
end

always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.AR_ADDR <= 0;
    else begin
        if(current_state == READ_ADDRESS) inf.AR_ADDR <= 17'h10000 + (data_no_reg << 3);
        else inf.AR_ADDR <= 0;
    end
end

always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.R_READY <= 0;
    else begin
        if(inf.R_VALID) inf.R_READY <= 0;
        else if (inf.AR_READY) inf.R_READY <= 1;
        else inf.R_READY <= inf.R_READY;
    end
end

always_ff @(posedge clk) begin
    if(inf.R_VALID && inf.R_READY) begin
        dram_data.Rose <= inf.R_DATA[63:52];
        dram_data.Lily <= inf.R_DATA[51:40];
        dram_data.M <= inf.R_DATA[35:32];
        dram_data.Carnation <= inf.R_DATA[31:20];
        dram_data.Baby_Breath <= inf.R_DATA[19:8];
        dram_data.D <= inf.R_DATA[4:0];
    end
    else if (current_state == SUBSTRACT_STOCK) begin
        dram_data.Rose <=  dram_data.Rose - purchase_Rose;
        dram_data.Lily <= dram_data.Lily - purchase_Lily;
        dram_data.M <= dram_data.M;
        dram_data.Carnation <= dram_data.Carnation - purchase_Carnation;
        dram_data.Baby_Breath <= dram_data.Baby_Breath - purchase_Baby_Breath;
        dram_data.D <= dram_data.D;
    end
    else if (current_state == UPDATE_RESTOCK) begin
        dram_data.Rose <=  excess_rose ? 'd4095 : dram_data.Rose + flower_type[0];
        dram_data.Lily <= excess_lily ? 'd4095 : dram_data.Lily + flower_type[1];
        dram_data.M <= date_reg.M;
        dram_data.Carnation <= excess_carnation ? 'd4095 : dram_data.Carnation + flower_type[2];
        dram_data.Baby_Breath <= excess_babybreath ? 'd4095 : dram_data.Baby_Breath + flower_type[3];
        dram_data.D <= date_reg.D;
    end
    else begin
        dram_data <= dram_data;
    end
end

assign excess_rose = (dram_data.Rose + flower_type[0] > 'd4095);
assign excess_lily = (dram_data.Lily + flower_type[1] > 'd4095);
assign excess_carnation = (dram_data.Carnation + flower_type[2] > 'd4095);
assign excess_babybreath = (dram_data.Baby_Breath + flower_type[3] > 'd4095);


always_comb begin
    if((date_reg.M > dram_data.M) || (date_reg.M == dram_data.M && date_reg.D >= dram_data.D)) expire = 0;
    else expire = 1;
end

always_ff @(posedge clk)begin
    case (current_state)
        IDLE: begin
            purchase_Rose <= 0;
            purchase_Lily <= 0;
            purchase_Carnation <= 0;
            purchase_Baby_Breath <= 0;
        end
        CHECK_STOCK:begin
            purchase_Rose <= purchase_Rose_comb;
            purchase_Lily <= purchase_Lily_comb;
            purchase_Carnation <= purchase_Carnation_comb;
            purchase_Baby_Breath <= purchase_Baby_Breath_comb;
        end 
        default: begin
            purchase_Rose <= purchase_Rose;
            purchase_Lily <= purchase_Lily;
            purchase_Carnation <= purchase_Carnation;
            purchase_Baby_Breath <= purchase_Baby_Breath;
        end
    endcase
end

always_comb begin
    case (strategy_reg)
        Strategy_A:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd120;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd480;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end 
                default:begin
                    purchase_Rose_comb = 'd960;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end 
            endcase
        end
        Strategy_B:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd120;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd480;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
                default:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd960;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
            endcase
        end
        Strategy_C:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd120;
                    purchase_Baby_Breath_comb = 'd0;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd480;
                    purchase_Baby_Breath_comb = 'd0;
                end
                default:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd960;
                    purchase_Baby_Breath_comb = 'd0;
                end
            endcase
        end
        Strategy_D:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd120;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd480;
                end
                default:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd960;
                end
            endcase
        end
        Strategy_E:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd60;
                    purchase_Lily_comb = 'd60;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd240;
                    purchase_Lily_comb = 'd240;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
                default:begin
                    purchase_Rose_comb = 'd480;
                    purchase_Lily_comb = 'd480;
                    purchase_Carnation_comb = 'd0;
                    purchase_Baby_Breath_comb = 'd0;
                end
            endcase
        end
        Strategy_F:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd60;
                    purchase_Baby_Breath_comb = 'd60;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd240;
                    purchase_Baby_Breath_comb = 'd240;
                end
                default:begin
                    purchase_Rose_comb = 'd0;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd480;
                    purchase_Baby_Breath_comb = 'd480;
                end
            endcase
        end
        Strategy_G:begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd60;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd60;
                    purchase_Baby_Breath_comb = 'd0;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd240;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd240;
                    purchase_Baby_Breath_comb = 'd0;
                end
                default:begin
                    purchase_Rose_comb = 'd480;
                    purchase_Lily_comb = 'd0;
                    purchase_Carnation_comb = 'd480;
                    purchase_Baby_Breath_comb = 'd0;
                end
            endcase
        end 
        default: begin
            case (mode_reg)
                Single:begin
                    purchase_Rose_comb = 'd30;
                    purchase_Lily_comb = 'd30;
                    purchase_Carnation_comb = 'd30;
                    purchase_Baby_Breath_comb = 'd30;
                end
                Group_Order:begin
                    purchase_Rose_comb = 'd120;
                    purchase_Lily_comb = 'd120;
                    purchase_Carnation_comb = 'd120;
                    purchase_Baby_Breath_comb = 'd120;
                end
                default:begin
                    purchase_Rose_comb = 'd240;
                    purchase_Lily_comb = 'd240;
                    purchase_Carnation_comb = 'd240;
                    purchase_Baby_Breath_comb = 'd240;
                end
            endcase
        end 
    endcase
end
// always_comb begin
//     case (mode_reg)
//         Single: begin   //120
//             case (strategy_reg)
//                 Strategy_A: begin
//                     purchase_Rose_comb = 'd120;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_B: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd120;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_C: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd120;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_D: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd120;
//                 end
//                 Strategy_E: begin
//                     purchase_Rose_comb = 'd60;
//                     purchase_Lily_comb = 'd60;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_F: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd60;
//                     purchase_Baby_Breath_comb = 'd60;
//                 end
//                 Strategy_G: begin
//                     purchase_Rose_comb = 'd60;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd60;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 default: begin
//                     purchase_Rose_comb = 'd30;
//                     purchase_Lily_comb = 'd30;
//                     purchase_Carnation_comb = 'd30;
//                     purchase_Baby_Breath_comb = 'd30;
//                 end
//             endcase
//         end
//         Group_Order: begin  //480
//             case (strategy_reg)
//                 Strategy_A: begin
//                     purchase_Rose_comb = 'd480;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_B: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd480;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_C: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd480;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_D: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd480;
//                 end
//                 Strategy_E: begin
//                     purchase_Rose_comb = 'd240;
//                     purchase_Lily_comb = 'd240;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_F: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd240;
//                     purchase_Baby_Breath_comb = 'd240;
//                 end
//                 Strategy_G: begin
//                     purchase_Rose_comb = 'd240;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd240;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 default: begin
//                     purchase_Rose_comb = 'd120;
//                     purchase_Lily_comb = 'd120;
//                     purchase_Carnation_comb = 'd120;
//                     purchase_Baby_Breath_comb = 'd120;
//                 end
//             endcase
//         end
//         default: begin    //960
//             case (strategy_reg)
//                 Strategy_A: begin
//                     purchase_Rose_comb = 'd960;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_B: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd960;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_C: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd960;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_D: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd960;
//                 end
//                 Strategy_E: begin
//                     purchase_Rose_comb = 'd480;
//                     purchase_Lily_comb = 'd480;
//                     purchase_Carnation_comb = 'd0;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 Strategy_F: begin
//                     purchase_Rose_comb = 'd0;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd480;
//                     purchase_Baby_Breath_comb = 'd480;
//                 end
//                 Strategy_G: begin
//                     purchase_Rose_comb = 'd480;
//                     purchase_Lily_comb = 'd0;
//                     purchase_Carnation_comb = 'd480;
//                     purchase_Baby_Breath_comb = 'd0;
//                 end
//                 default: begin
//                     purchase_Rose_comb = 'd240;
//                     purchase_Lily_comb = 'd240;
//                     purchase_Carnation_comb = 'd240;
//                     purchase_Baby_Breath_comb = 'd240;
//                 end
//             endcase
//         end 
//     endcase
// end

always_comb begin
    if((dram_data.Rose < purchase_Rose_comb) || (dram_data.Lily < purchase_Lily_comb) || (dram_data.Carnation < purchase_Carnation_comb) || (dram_data.Baby_Breath < purchase_Baby_Breath_comb)) begin
        out_of_stock = 1;
    end
    else out_of_stock = 0;
end

always_comb begin
    if (excess_rose || excess_lily || excess_carnation || excess_babybreath) begin
        excess_stock = 1;
    end
    else excess_stock = 0;
end

always_ff @(posedge clk)begin
    case (current_state)
        DATE_CHECK: begin
            if(expire) warn_message <= Date_Warn;
            else warn_message <= No_Warn;
        end
        CHECK_STOCK: begin
            if(out_of_stock) warn_message <= Stock_Warn;
            else warn_message <= No_Warn;
        end
        UPDATE_RESTOCK: begin
            if(excess_stock) warn_message <= Restock_Warn;
            else warn_message <= No_Warn;
        end
        IDLE: warn_message <= No_Warn;
        default: warn_message <= warn_message;
    endcase
end

always_ff @(posedge clk)begin
    case (current_state)
        DATE_CHECK: begin
            if(expire) complete_reg <= 0;
            else complete_reg <= 1;
        end
        CHECK_STOCK: begin
            if(out_of_stock) complete_reg <= 0;
            else complete_reg <= 1;
        end
        UPDATE_RESTOCK: begin
            if(excess_stock) complete_reg <= 0;
            else complete_reg <= 1;
        end
        IDLE: complete_reg <= 0;
        default: complete_reg <= complete_reg;
    endcase
end
always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.AW_VALID <= 0;
    else begin
        if(inf.AW_READY) inf.AW_VALID <= 0;
        else if((next_state == WRITE_DRAM && current_state == SUBSTRACT_STOCK) || (next_state == WRITE_DRAM && current_state == UPDATE_RESTOCK)) inf.AW_VALID <= 1;
        else inf.AW_VALID <= inf.AW_VALID;
    end
end

always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.AW_ADDR <= 0;
    else begin
        if(inf.AW_READY) inf.AW_ADDR <= 0;
        else if((next_state == WRITE_DRAM && current_state == SUBSTRACT_STOCK) || (next_state == WRITE_DRAM && current_state == UPDATE_RESTOCK)) inf.AW_ADDR <= 17'h10000 + (data_no_reg << 3);
        else inf.AW_ADDR <= inf.AW_ADDR;
    end
end

always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.W_VALID <= 0;
    else begin
        if (inf.AW_READY) inf.W_VALID <= 1;
        else if (inf.W_READY) inf.W_VALID <= 0;
        else inf.W_VALID <= inf.W_VALID;
    end
end

always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.W_DATA <= 0;
    else begin
        if (inf.AW_READY) begin
            inf.W_DATA[63:52] <= dram_data.Rose;
            inf.W_DATA[51:40] <= dram_data.Lily;
            inf.W_DATA[35:32] <= dram_data.M;
            inf.W_DATA[31:20] <= dram_data.Carnation;
            inf.W_DATA[19:8] <= dram_data.Baby_Breath;
            inf.W_DATA[4:0] <= dram_data.D;
        end
        else if (inf.W_READY) inf.W_DATA <= 0;
        else inf.W_DATA <= inf.W_DATA;
    end
end

always_ff @(posedge clk or negedge inf.rst_n) begin
    if(!inf.rst_n) inf.B_READY <= 0;
    else begin
        if(inf.AW_READY) inf.B_READY <= 1;
        else if (inf.B_VALID) inf.B_READY <= 0;
        else inf.B_READY <= inf.B_READY;
    end
end
//======================================================
//                Action : Restock                 
//======================================================
always_ff @(posedge clk)begin
    if(current_state == IDLE) flower_cnt <= 0;
    else if (inf.restock_valid) flower_cnt <= flower_cnt + 'd1;
    else flower_cnt <= flower_cnt;
end
//======================================================
//                Output Phase                 
//======================================================
always_comb begin
    if(current_state == OUTPUT) inf.out_valid = 1;
    else inf.out_valid = 0;
end

always_comb begin
    if(current_state == OUTPUT) inf.warn_msg = warn_message;
    else inf.warn_msg = No_Warn;
end

always_comb begin
    if(current_state == OUTPUT) inf.complete = complete_reg;
    else inf.complete = 0;
end
endmodule



