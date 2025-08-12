//############################################################################
//   2025 ICLAB Spring Course
//   Sparse Matrix Multiplier (SMM)
//############################################################################

module SMM(
  // Input Port
  clk,
  rst_n,
  in_valid_size,
  in_size,
  in_valid_a,
  in_row_a,
  in_col_a,
  in_val_a,
  in_valid_b,
  in_row_b,
  in_col_b,
  in_val_b,
  // Output Port
  out_valid,
  out_row,
  out_col,
  out_val
);



//==============================================//
//                   PARAMETER                  //
//==============================================//



//==============================================//
//                   I/O PORTS                  //
//==============================================//
input             clk, rst_n, in_valid_size, in_valid_a, in_valid_b;
input             in_size;
input      [4:0]  in_row_a, in_col_a, in_row_b, in_col_b;
input      [3:0]  in_val_a, in_val_b;
output reg        out_valid;
output reg [4:0]  out_row, out_col;
output reg [8:0] out_val;


//==============================================//
//            reg & wire declaration            //
//==============================================//
parameter IDLE = 3'd0;
parameter IN_DATA = 3'd1;
parameter CAL = 3'd5;
parameter CAL16 = 3'd2;
parameter CAL32 = 3'd3;
parameter OUT = 3'd4;
reg [2:0] current_state, next_state;
reg in_size_reg;
reg [8:0] cnt16;
reg [10:0] cnt32;
reg [9:0] out_cnt;
reg [7:0] nonzero16;
reg [9:0] nonzero32;
reg [3:0] MA_16[0:15][0:15];
reg [3:0] MB_16[0:15][0:15];
// reg [8:0] Mul16[0:15][0:15];
reg [3:0] MA_32[0:31][0:31];
reg [3:0] MB_32[0:31][0:31];
// reg [8:0] Mul32[0:31][0:31];
reg [8:0] value16, value32;
reg [4:0] row, col;
reg [4:0] out_row_slot[0:1023];
reg [4:0] out_col_slot[0:1023];
reg [8:0] out_val_slot[0:1023];
// reg [8:0] value16[0:15][0:15];
integer i, j, k;

//==============================================//
//                   Design                     //
//==============================================//
//fsm
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) current_state <= IDLE;
  else current_state <= next_state;
end
always @(*) begin
  case (current_state)
    IDLE: begin
      if(in_valid_a | in_valid_b) next_state = IN_DATA;
      else next_state = IDLE;
    end 
    IN_DATA: begin
      if(!in_valid_a & !in_valid_b)begin
        next_state = CAL;
      end
      else next_state = IN_DATA;
    end
    CAL: begin
      if(in_size_reg) next_state = CAL32;
      else next_state = CAL16;
    end
    CAL16: begin
      if(cnt16==256) next_state = OUT;
      else next_state = CAL16;
    end
    CAL32: begin
      if(cnt32==1024) next_state = OUT;
      else next_state = CAL32;
    end
    OUT: begin
      if(in_size_reg) begin
        if(out_cnt == nonzero32-1) next_state = IDLE;
        else next_state = OUT;
      end
      else begin
        if(out_cnt == nonzero16-1) next_state = IDLE;
        else next_state = OUT;
      end
    end
    default: next_state = current_state;
  endcase
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) in_size_reg <= 0;
  else if(in_valid_size) in_size_reg <= in_size;
  else in_size_reg <= in_size_reg;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<16; i=i+1)begin
      for(j=0; j<16; j=j+1)begin
        MA_16[i][j] <= 0;
      end
    end
  end
  else begin
    if (next_state==IDLE)begin
      for(i=0; i<16; i=i+1)begin
        for(j=0; j<16; j=j+1)begin
          MA_16[i][j] <= 0;
        end
      end
    end
    else if(in_valid_a & !in_size_reg) begin
        MA_16[in_row_a][in_col_a] <= in_val_a;
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<16; i=i+1)begin
      for(j=0; j<16; j=j+1)begin
        MB_16[i][j] <= 0;
      end
    end
  end
  else begin
    if (next_state==IDLE)begin
      for(i=0; i<16; i=i+1)begin
        for(j=0; j<16; j=j+1)begin
          MB_16[i][j] <= 0;
        end
      end
    end
    else if(in_valid_b & !in_size_reg) begin
        MB_16[in_row_b][in_col_b] <= in_val_b;
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<32; i=i+1)begin
      for(j=0; j<32; j=j+1)begin
        MA_32[i][j] <= 0;
      end
    end
  end
  else begin
    if (next_state==IDLE)begin
      for(i=0; i<32; i=i+1)begin
        for(j=0; j<32; j=j+1)begin
          MA_32[i][j] <= 0;
        end
      end
    end
    else if(in_valid_a & in_size_reg) begin
        MA_32[in_row_a][in_col_a] <= in_val_a;
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<32; i=i+1)begin
      for(j=0; j<32; j=j+1)begin
        MB_32[i][j] <= 0;
      end
    end
  end
  else begin
    if (next_state==IDLE)begin
      for(i=0; i<32; i=i+1)begin
        for(j=0; j<32; j=j+1)begin
          MB_32[i][j] <= 0;
        end
      end
    end
    else if(in_valid_b & in_size_reg) begin
        MB_32[in_row_b][in_col_b] <= in_val_b;
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) cnt16 <= 0;
  else begin
    case (current_state)
      IDLE: cnt16 <= 0;
      CAL16: cnt16 <= cnt16 + 1; 
      default: cnt16 <= cnt16;
    endcase
  end
end
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) cnt32 <= 0;
  else begin
    case (current_state)
      IDLE: cnt32 <= 0;
      CAL32: cnt32 <= cnt32 + 1; 
      default: cnt32 <= cnt32;
    endcase
  end
end
// always @(posedge clk or negedge rst_n) begin
//   if(!rst_n) begin
//     for(i=0; i<16; i=i+1)begin
//       for(j=0; j<16; j=j+1)begin
//         Mul16[i][j] <= 0;
//       end
//     end
//   end
//   else begin
//     if(current_state==CAL) begin
//       for(i=0; i<16; i=i+1)begin
//         for(j=0; j<16; j=j+1)begin
//           Mul16[i][j] <= MA_16[i][0] * MB_16[0][j]
//                         + MA_16[i][1] * MB_16[1][j]
//                         + MA_16[i][2] * MB_16[2][j]
//                         + MA_16[i][3] * MB_16[3][j]
//                         + MA_16[i][4] * MB_16[4][j]
//                         + MA_16[i][5] * MB_16[5][j]
//                         + MA_16[i][6] * MB_16[6][j]
//                         + MA_16[i][7] * MB_16[7][j]
//                         + MA_16[i][8] * MB_16[8][j]
//                         + MA_16[i][9] * MB_16[9][j]
//                         + MA_16[i][10] * MB_16[10][j]
//                         + MA_16[i][11] * MB_16[11][j]
//                         + MA_16[i][12] * MB_16[12][j]
//                         + MA_16[i][13] * MB_16[13][j]
//                         + MA_16[i][14] * MB_16[14][j]
//                         + MA_16[i][15] * MB_16[15][j];
//         end
//       end
//     end
//   end
// end

// always @(posedge clk or negedge rst_n) begin
//   if(!rst_n) begin
//     for(i=0; i<32; i=i+1)begin
//       for(j=0; j<32; j=j+1)begin
//         Mul32[i][j] <= 0;
//       end
//     end
//   end
//   else begin
//     if(current_state==CAL) begin
//         for(i=0; i<32; i=i+1)begin
//           for(j=0; j<32; j=j+1)begin
//             Mul32[i][j] <= MA_32[i][0] * MB_32[0][j]
//                           + MA_32[i][1] * MB_32[1][j]
//                           + MA_32[i][2] * MB_32[2][j]
//                           + MA_32[i][3] * MB_32[3][j]
//                           + MA_32[i][4] * MB_32[4][j]
//                           + MA_32[i][5] * MB_32[5][j]
//                           + MA_32[i][6] * MB_32[6][j]
//                           + MA_32[i][7] * MB_32[7][j]
//                           + MA_32[i][8] * MB_32[8][j]
//                           + MA_32[i][9] * MB_32[9][j]
//                           + MA_32[i][10] * MB_32[10][j]
//                           + MA_32[i][11] * MB_32[11][j]
//                           + MA_32[i][12] * MB_32[12][j]
//                           + MA_32[i][13] * MB_32[13][j]
//                           + MA_32[i][14] * MB_32[14][j]
//                           + MA_32[i][15] * MB_32[15][j]
//                           + MA_32[i][16] * MB_32[16][j]
//                           + MA_32[i][17] * MB_32[17][j]
//                           + MA_32[i][18] * MB_32[18][j]
//                           + MA_32[i][19] * MB_32[19][j]
//                           + MA_32[i][20] * MB_32[20][j]
//                           + MA_32[i][21] * MB_32[21][j]
//                           + MA_32[i][22] * MB_32[22][j]
//                           + MA_32[i][23] * MB_32[23][j]
//                           + MA_32[i][24] * MB_32[24][j]
//                           + MA_32[i][25] * MB_32[25][j]
//                           + MA_32[i][26] * MB_32[26][j]
//                           + MA_32[i][27] * MB_32[27][j]
//                           + MA_32[i][28] * MB_32[28][j]
//                           + MA_32[i][29] * MB_32[29][j]
//                           + MA_32[i][30] * MB_32[30][j]
//                           + MA_32[i][31] * MB_32[31][j];
//           end
//         end
//       end
//   end
// end

reg [4:0] row_ff, col_ff;

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) row_ff <= 0;
  else begin
    row_ff <= row;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) col_ff <= 0;
  else begin
    col_ff <= col;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) row <= 0;
  else begin
    if(current_state == IDLE) begin
      row <= 0;
    end
    if(current_state==CAL16) begin
      if(row==15 && col==15) row <= 0;
      else if (col==15) row <= row + 1;
      else row <= row;
    end
    else if(current_state==CAL32) begin
      if(row==31 && col==31) row <= 0;
      else if (col==31) row <= row + 1;
      else row <= row;
    end
  end
end




always @(posedge clk or negedge rst_n) begin
  if(!rst_n) col <= 0;
  else begin
    if(current_state == IDLE) begin
      col <= 0;
    end
    if(current_state==CAL16) begin
      if(col==15) col <= 0;
      else col <= col + 1;
    end
    else if(current_state==CAL32) begin
      if(col==31) col <= 0;
      else col <= col + 1;
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) value16 <= 0;
  
  else if(current_state==CAL16) begin
    value16 <= MA_16[row][0] * MB_16[0][col]
                        + MA_16[row][1] * MB_16[1][col]
                        + MA_16[row][2] * MB_16[2][col]
                        + MA_16[row][3] * MB_16[3][col]
                        + MA_16[row][4] * MB_16[4][col]
                        + MA_16[row][5] * MB_16[5][col]
                        + MA_16[row][6] * MB_16[6][col]
                        + MA_16[row][7] * MB_16[7][col]
                        + MA_16[row][8] * MB_16[8][col]
                        + MA_16[row][9] * MB_16[9][col]
                        + MA_16[row][10] * MB_16[10][col]
                        + MA_16[row][11] * MB_16[11][col]
                        + MA_16[row][12] * MB_16[12][col]
                        + MA_16[row][13] * MB_16[13][col]
                        + MA_16[row][14] * MB_16[14][col]
                        + MA_16[row][15] * MB_16[15][col];
  end
  else value16 <= 0;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) value32 <= 0;
  
  else if(current_state==CAL32) begin
    value32 <=MA_32[row][0] * MB_32[0][col]
                          + MA_32[row][1] * MB_32[1][col]
                          + MA_32[row][2] * MB_32[2][col]
                          + MA_32[row][3] * MB_32[3][col]
                          + MA_32[row][4] * MB_32[4][col]
                          + MA_32[row][5] * MB_32[5][col]
                          + MA_32[row][6] * MB_32[6][col]
                          + MA_32[row][7] * MB_32[7][col]
                          + MA_32[row][8] * MB_32[8][col]
                          + MA_32[row][9] * MB_32[9][col]
                          + MA_32[row][10] * MB_32[10][col]
                          + MA_32[row][11] * MB_32[11][col]
                          + MA_32[row][12] * MB_32[12][col]
                          + MA_32[row][13] * MB_32[13][col]
                          + MA_32[row][14] * MB_32[14][col]
                          + MA_32[row][15] * MB_32[15][col]
                          + MA_32[row][16] * MB_32[16][col]
                          + MA_32[row][17] * MB_32[17][col]
                          + MA_32[row][18] * MB_32[18][col]
                          + MA_32[row][19] * MB_32[19][col]
                          + MA_32[row][20] * MB_32[20][col]
                          + MA_32[row][21] * MB_32[21][col]
                          + MA_32[row][22] * MB_32[22][col]
                          + MA_32[row][23] * MB_32[23][col]
                          + MA_32[row][24] * MB_32[24][col]
                          + MA_32[row][25] * MB_32[25][col]
                          + MA_32[row][26] * MB_32[26][col]
                          + MA_32[row][27] * MB_32[27][col]
                          + MA_32[row][28] * MB_32[28][col]
                          + MA_32[row][29] * MB_32[29][col]
                          + MA_32[row][30] * MB_32[30][col]
                          + MA_32[row][31] * MB_32[31][col];
  end
  else value32 <= 0;
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    nonzero16 <= 0;
  end
  else if(current_state == IDLE) begin
    nonzero16 <= 0;
  end
  else if(current_state==CAL16)begin
    if(value16 != 0 ) nonzero16 <= nonzero16 + 1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    nonzero32 <= 0;
  end
  else if(current_state == IDLE) begin
    nonzero32 <= 0;
  end
  else if(current_state==CAL32)begin
    if(value32 != 0 ) nonzero32 <= nonzero32 + 1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<1024; i=i+1)begin
      out_row_slot[i] <= 0; 
    end
  end
  else begin
    case (current_state)
      IDLE: begin
        for(i=0; i<1024; i=i+1)begin
          out_row_slot[i] <= 0; 
        end
      end 
      CAL16:begin
        if(value16 != 0 ) begin
          out_row_slot[0] <= row_ff;
          for(i=0; i<1023; i=i+1)begin
            out_row_slot[i+1] <= out_row_slot[i]; 
          end
        end
      end
      CAL32:begin
        if(value32 != 0 ) begin
          out_row_slot[0] <= row_ff;
          for(i=0; i<1023; i=i+1)begin
            out_row_slot[i+1] <= out_row_slot[i]; 
          end
        end
      end
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<1024; i=i+1)begin
      out_col_slot[i] <= 0; 
    end
  end
  else begin
    case (current_state)
      IDLE: begin
        for(i=0; i<1024; i=i+1)begin
          out_col_slot[i] <= 0; 
        end
      end 
      CAL16:begin
        if(value16 != 0 ) begin
          out_col_slot[0] <= col_ff ;
          for(i=0; i<1023; i=i+1)begin
            out_col_slot[i+1] <= out_col_slot[i]; 
          end
        end
      end
      CAL32:begin
        if(value32 != 0 ) begin
          out_col_slot[0] <= col_ff ;
          for(i=0; i<1023; i=i+1)begin
            out_col_slot[i+1] <= out_col_slot[i]; 
          end
        end
      end
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    for(i=0; i<1024; i=i+1)begin
      out_val_slot[i] <= 0; 
    end
  end
  else begin
    case (current_state)
      IDLE: begin
        for(i=0; i<1024; i=i+1)begin
          out_val_slot[i] <= 0; 
        end
      end 
      CAL16:begin
        if(value16 != 0 ) begin
          out_val_slot[0] <= value16;
          for(i=0; i<1023; i=i+1)begin
            out_val_slot[i+1] <= out_val_slot[i]; 
          end
        end
      end
      CAL32:begin
        if(value32 != 0) begin
          out_val_slot[0] <= value32;
          for(i=0; i<1023; i=i+1)begin
            out_val_slot[i+1] <= out_val_slot[i]; 
          end
        end
      end
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) out_cnt <= 0;
  else begin
    if(next_state==IDLE) out_cnt <= 0;
    else if (current_state==OUT) out_cnt <= out_cnt + 1;
   end
end
always @(*) begin
  if(current_state==OUT) out_valid = 1;
  else out_valid = 0;
end
always @(*) begin

    if(current_state==OUT)begin
      out_row = out_row_slot[out_cnt];
      out_col = out_col_slot[out_cnt];
    end
    else begin
      out_row = 0;
      out_col = 0;
    end

end
always @(*) begin

    if(current_state==OUT)begin
      out_val = out_val_slot[out_cnt];
    end
    else begin
      out_val = 0;
    end

end
endmodule