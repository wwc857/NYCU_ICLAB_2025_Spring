//############################################################################
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//    (C) Copyright System Integration and Silicon Implementation Laboratory
//    All Right Reserved
//		Date		: 2023/10
//		Version		: v1.0
//   	File Name   : Division_IP.v
//   	Module Name : Division_IP
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//############################################################################
module Division_IP #(parameter IP_WIDTH = 7) (
    // Input signals
    IN_Dividend, IN_Divisor,
    // Output signals
    OUT_Quotient
);

// ===============================================================
// Input & Output
// ===============================================================
input [IP_WIDTH*4-1:0]  IN_Dividend;
input [IP_WIDTH*4-1:0]  IN_Divisor;

output reg [IP_WIDTH*4-1:0] OUT_Quotient;

// ===============================================================
// reg and wire
// ===============================================================
reg [3:0] a[(IP_WIDTH-1):0];   // coefficient of dividend (power)
reg [3:0] b[(IP_WIDTH-1):0];   // coefficient of divisor (power)
reg [2:0] m, n;  
reg [3:0] b_n; 
reg [3:0] r[IP_WIDTH:0][(IP_WIDTH-1):0];    //[step][exponentiation] 
reg [3:0] q[(IP_WIDTH-1):0];
wire [3:0] bn_inv;
genvar i;
// ===============================================================
// Design
// ===============================================================
generate
    for (i=0; i<IP_WIDTH; i=i+1) begin : coeff_input
        always @(*) begin
            a[i] = IN_Dividend[(i<<2)+3:(i<<2)];
        end
        always @(*) begin
            b[i] = IN_Divisor[(i<<2)+3:(i<<2)];
        end
    end
endgenerate

//determine the actual level of dividend
generate
    case (IP_WIDTH)
        2: begin: IP_WIDTH_m2
            always @(*) begin
                if(a[IP_WIDTH-1] != 4'd15) m = 1;
                else m = 0;
            end
        end
        3:begin:IP_WIDTH_m3
            always @(*) begin
                if(a[IP_WIDTH-1] != 4'd15) begin
                    m = 2;
                end
                else begin
                    if(a[IP_WIDTH-2] != 4'd15) m = 1;
                    else m = 0;
                end
            end
        end
        4:begin: IP_WIDTH_m4
            always @(*) begin
                if(a[IP_WIDTH-1] != 4'd15) begin
                    m = 3;
                end
                else begin
                    if(a[IP_WIDTH-2] != 4'd15) begin
                        m = 2;
                    end
                    else begin
                        if(a[IP_WIDTH-3] != 4'd15) m = 1;
                        else m = 0;
                    end 
                end
            end
        end
        5:begin:IP_WIDTH_m5
            always @(*) begin
                if(a[IP_WIDTH-1] != 4'd15) begin
                    m = 4;
                end
                else begin
                    if(a[IP_WIDTH-2] != 4'd15) begin
                        m = 3;
                    end
                    else begin
                        if(a[IP_WIDTH-3] != 4'd15) begin
                            m = 2;
                        end
                        else begin
                            if(a[IP_WIDTH-4] != 4'd15) m = 1;
                            else m = 0;
                        end
                    end 
                end
            end
        end
        6:begin:IP_WIDTH_m6
            always @(*) begin
                if(a[IP_WIDTH-1] != 4'd15) begin
                    m = 5;
                end
                else begin
                    if(a[IP_WIDTH-2] != 4'd15) begin
                        m = 4;
                    end
                    else begin
                        if(a[IP_WIDTH-3] != 4'd15) begin
                            m = 3;
                        end
                        else begin
                            if(a[IP_WIDTH-4] != 4'd15) begin
                                m = 2;
                            end
                            else begin
                                if(a[IP_WIDTH-5] != 4'd15) m = 1;
                                else m = 0;
                            end
                        end
                    end 
                end
            end
        end
        7:begin:IP_WIDTH_m7
            always @(*) begin
                if(a[IP_WIDTH-1] != 4'd15) begin
                    m = 6;
                end
                else begin
                    if(a[IP_WIDTH-2] != 4'd15) begin
                        m = 5;
                    end
                    else begin
                        if(a[IP_WIDTH-3] != 4'd15) begin
                            m = 4;
                        end
                        else begin
                            if(a[IP_WIDTH-4] != 4'd15) begin
                                m = 3;
                            end
                            else begin
                                if(a[IP_WIDTH-5] != 4'd15) begin
                                    m = 2;
                                end
                                else begin
                                    if(a[IP_WIDTH-6] != 4'd15) m = 1;
                                    else m = 0;
                                end
                            end
                        end
                    end 
                end
            end
        end
        default:begin :DEFAULT_m
        end
    endcase
endgenerate

//determine the actual level of divisor
generate
    case (IP_WIDTH)
        2: begin: IP_WIDTH_n2
            always @(*) begin
                if(b[IP_WIDTH-1] != 4'd15) n = 1;
                else n = 0;
            end
        end
        3:begin:IP_WIDTH_n3
            always @(*) begin
                if(b[IP_WIDTH-1] != 4'd15) begin
                    n = 2;
                end
                else begin
                    if(b[IP_WIDTH-2] != 4'd15) n = 1;
                    else n = 0;
                end
            end
        end
        4:begin: IP_WIDTH_n4
            always @(*) begin
                if(b[IP_WIDTH-1] != 4'd15) begin
                    n = 3;
                end
                else begin
                    if(b[IP_WIDTH-2] != 4'd15) begin
                        n = 2;
                    end
                    else begin
                        if(b[IP_WIDTH-3] != 4'd15) n = 1;
                        else n = 0;
                    end 
                end
            end
        end
        5:begin:IP_WIDTH_n5
            always @(*) begin
                if(b[IP_WIDTH-1] != 4'd15) begin
                    n = 4;
                end
                else begin
                    if(b[IP_WIDTH-2] != 4'd15) begin
                        n = 3;
                    end
                    else begin
                        if(b[IP_WIDTH-3] != 4'd15) begin
                            n = 2;
                        end
                        else begin
                            if(b[IP_WIDTH-4] != 4'd15) n = 1;
                            else n = 0;
                        end
                    end 
                end
            end
        end
        6:begin:IP_WIDTH_n6
            always @(*) begin
                if(b[IP_WIDTH-1] != 4'd15) begin
                    n = 5;
                end
                else begin
                    if(b[IP_WIDTH-2] != 4'd15) begin
                        n = 4;
                    end
                    else begin
                        if(b[IP_WIDTH-3] != 4'd15) begin
                            n = 3;
                        end
                        else begin
                            if(b[IP_WIDTH-4] != 4'd15) begin
                                n = 2;
                            end
                            else begin
                                if(b[IP_WIDTH-5] != 4'd15) n = 1;
                                else n = 0;
                            end
                        end
                    end 
                end
            end
        end
        7:begin:IP_WIDTH_n7
            always @(*) begin
                if(b[IP_WIDTH-1] != 4'd15) begin
                    n = 6;
                end
                else begin
                    if(b[IP_WIDTH-2] != 4'd15) begin
                        n = 5;
                    end
                    else begin
                        if(b[IP_WIDTH-3] != 4'd15) begin
                            n = 4;
                        end
                        else begin
                            if(b[IP_WIDTH-4] != 4'd15) begin
                                n = 3;
                            end
                            else begin
                                if(b[IP_WIDTH-5] != 4'd15) begin
                                    n = 2;
                                end
                                else begin
                                    if(b[IP_WIDTH-6] != 4'd15) n = 1;
                                    else n = 0;
                                end
                            end
                        end
                    end 
                end
            end
        end
        default:begin :DEFAULT_n
        end
    endcase
endgenerate

wire m_less_than_n;
assign m_less_than_n = (m < n);

wire b_is_zero;
assign b_is_zero = (n == 0 && b[0] == 4'd15);

integer l, step, k, j, item;
always @(*) begin
    b_n = 4'b1111;
    for (l = 0; l < IP_WIDTH; l = l + 1) begin
        if (l == n) b_n = b[l];
    end
end
assign bn_inv = gf_inverse(b_n);

reg  [3:0] leading;
// reg  [3:0] b_sel;
reg  [3:0] term[IP_WIDTH-1:0];

always @(*) begin
    for (l = 0; l < IP_WIDTH; l = l + 1) begin
        q[l] = 4'd15;
    end
    if(!m_less_than_n || !b_is_zero)begin
        for (k = 0; k < IP_WIDTH; k = k + 1) begin
            r[0][k] = a[k];
        end
        for (step = 0; step <= IP_WIDTH ; step = step + 1) begin
            if (!m_less_than_n)
                leading = r[step][m - step];
            else
                leading = 4'd15;

            q[(m - n) - step] = gf_multiply(leading, bn_inv);

            for (j = 0; j <IP_WIDTH; j = j + 1) begin
                term[j] = gf_multiply(q[(m - n) - step], b[j]);
            end
            for ( item=0; item<IP_WIDTH; item=item+1) begin
                if(item >= m-n-step)begin
                    r[step+1][item] = gf_add(term[item-(m-n-step)], r[step][item]);
                end
                else begin
                    r[step+1][item] = r[step][item];
                end
            end
        end
    end
end
// always @(*) begin
//     for (k=0; k<IP_WIDTH; k=k+1) begin
//         if()
//     end
// end
generate
    for(i=0; i<IP_WIDTH; i=i+1)begin:q_out
        assign OUT_Quotient[(i<<2)+3:(i<<2)] = (b_is_zero || m_less_than_n || i > m-n || m < n) ? 4'd15 : q[i];
    end
endgenerate


function [3:0] gf_add;
        input [3:0] a_in, b_in;
        reg [3:0] poly_a, poly_b, poly_c;
        begin
            case (a_in)
                4'b1111: poly_a = 4'b0000; // 15 -> 0
                4'b0000: poly_a = 4'b0001; // 0 -> 1
                4'b0001: poly_a = 4'b0010; // 1 -> 2
                4'b0010: poly_a = 4'b0100; // 2 -> 4
                4'b0011: poly_a = 4'b1000; // 3 -> 8
                4'b0100: poly_a = 4'b0011; // 4 -> 3
                4'b0101: poly_a = 4'b0110; // 5 -> 6
                4'b0110: poly_a = 4'b1100; // 6 -> 12
                4'b0111: poly_a = 4'b1011; // 7 -> 11
                4'b1000: poly_a = 4'b0101; // 8 -> 5
                4'b1001: poly_a = 4'b1010; // 9 -> 10
                4'b1010: poly_a = 4'b0111; // 10 -> 7
                4'b1011: poly_a = 4'b1110; // 11 -> 14
                4'b1100: poly_a = 4'b1111; // 12 -> 15
                4'b1101: poly_a = 4'b1101; // 13 -> 13
                4'b1110: poly_a = 4'b1001; // 14 -> 9
                default: poly_a = 4'b0000;
            endcase

            case (b_in)
                4'b1111: poly_b = 4'b0000;
                4'b0000: poly_b = 4'b0001;
                4'b0001: poly_b = 4'b0010;
                4'b0010: poly_b = 4'b0100;
                4'b0011: poly_b = 4'b1000;
                4'b0100: poly_b = 4'b0011;
                4'b0101: poly_b = 4'b0110;
                4'b0110: poly_b = 4'b1100;
                4'b0111: poly_b = 4'b1011;
                4'b1000: poly_b = 4'b0101;
                4'b1001: poly_b = 4'b1010;
                4'b1010: poly_b = 4'b0111;
                4'b1011: poly_b = 4'b1110;
                4'b1100: poly_b = 4'b1111;
                4'b1101: poly_b = 4'b1101;
                4'b1110: poly_b = 4'b1001;
                default: poly_b = 4'b0000;
            endcase

            // GF add ： XOR
            poly_c = poly_a ^ poly_b;

            case (poly_c)
                4'b0000: gf_add = 4'b1111;
                4'b0001: gf_add = 4'b0000;
                4'b0010: gf_add = 4'b0001;
                4'b0011: gf_add = 4'b0100;
                4'b0100: gf_add = 4'b0010;
                4'b0101: gf_add = 4'b1000;
                4'b0110: gf_add = 4'b0101;
                4'b0111: gf_add = 4'b1010;
                4'b1000: gf_add = 4'b0011;
                4'b1001: gf_add = 4'b1110;
                4'b1010: gf_add = 4'b1001;
                4'b1011: gf_add = 4'b0111;
                4'b1100: gf_add = 4'b0110;
                4'b1101: gf_add = 4'b1101;
                4'b1110: gf_add = 4'b1011;
                4'b1111: gf_add = 4'b1100;
                default: gf_add = 4'b1111;
            endcase
        end
endfunction
function [4:0] gf_multiply;
        input [4:0] a_in, b_in;
        begin
            if (a_in == 4'd15 || b_in == 4'd15)
                gf_multiply = 4'd15; 
            else if (a_in + b_in >= 4'd15)
                gf_multiply = a_in + b_in - 4'd15;
            else
                gf_multiply = a_in + b_in;
        end
endfunction

function [3:0] gf_inverse;
    input [3:0] a_in;
    begin
        if(a_in == 4'd15)begin
        gf_inverse = 4'd15;
    end
    else begin
        if(a_in == 4'd0)begin
            gf_inverse = 4'd0; //alpha^-0 = alpha^0
        end
        else begin
            gf_inverse = 4'd15 - a_in; 
        end
    end
    end
endfunction


endmodule



/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/*submodule*/
// module GF_add(
//     input [3:0] a,
//     input [3:0] b,
//     output reg [3:0] c
// );
// reg[3:0] poly_a, poly_b, poly_c;
// always @(*) begin
//     case (a)
//         4'b1111: poly_a = 4'b0000; // 15 -> 0
//         4'b0000: poly_a = 4'b0001; // 0 -> 1
//         4'b0001: poly_a = 4'b0010; // 1 -> 2
//         4'b0010: poly_a = 4'b0100; // 2 -> 4
//         4'b0011: poly_a = 4'b1000; // 3 -> 8
//         4'b0100: poly_a = 4'b0011; // 4 -> 3
//         4'b0101: poly_a = 4'b0110; // 5 -> 6
//         4'b0110: poly_a = 4'b1100; // 6 -> 12
//         4'b0111: poly_a = 4'b1011; // 7 -> 11
//         4'b1000: poly_a = 4'b0101; // 8 -> 5
//         4'b1001: poly_a = 4'b1010; // 9 -> 10
//         4'b1010: poly_a = 4'b0111; // 10 -> 7
//         4'b1011: poly_a = 4'b1110; // 11 -> 14
//         4'b1100: poly_a = 4'b1111; // 12 -> 15
//         4'b1101: poly_a = 4'b1101; // 13 -> 13
//         4'b1110: poly_a = 4'b1001; // 14 -> 9
//         default: poly_a = 4'b0000;
//     endcase
// end
// always @(*) begin
//     case (b)
//         4'b1111: poly_b = 4'b0000; // 15 -> 0
//         4'b0000: poly_b = 4'b0001; // 0 -> 1
//         4'b0001: poly_b = 4'b0010; // 1 -> 2
//         4'b0010: poly_b = 4'b0100; // 2 -> 4
//         4'b0011: poly_b = 4'b1000; // 3 -> 8
//         4'b0100: poly_b = 4'b0011; // 4 -> 3
//         4'b0101: poly_b = 4'b0110; // 5 -> 6
//         4'b0110: poly_b = 4'b1100; // 6 -> 12
//         4'b0111: poly_b = 4'b1011; // 7 -> 11
//         4'b1000: poly_b = 4'b0101; // 8 -> 5
//         4'b1001: poly_b = 4'b1010; // 9 -> 10
//         4'b1010: poly_b = 4'b0111; // 10 -> 7
//         4'b1011: poly_b = 4'b1110; // 11 -> 14
//         4'b1100: poly_b = 4'b1111; // 12 -> 15
//         4'b1101: poly_b = 4'b1101; // 13 -> 13
//         4'b1110: poly_b = 4'b1001; // 14 -> 9
//         default: poly_b = 4'b0000;
//     endcase
// end

// always @(*) begin
//     poly_c = poly_a ^ poly_b;
// end

// always @(*) begin
//         case (poly_c)
//             4'b0000: c = 4'b1111; // 0 -> 15
//             4'b0001: c = 4'b0000; // 1 -> 0
//             4'b0010: c = 4'b0001; // 2 -> 1
//             4'b0011: c = 4'b0100; // 3 -> 4
//             4'b0100: c = 4'b0010; // 4 -> 2
//             4'b0101: c = 4'b1000; // 5 -> 8
//             4'b0110: c = 4'b0101; // 6 -> 5
//             4'b0111: c = 4'b1010; // 7 -> 10
//             4'b1000: c = 4'b0011; // 8 -> 3
//             4'b1001: c = 4'b1110; // 9 -> 14
//             4'b1010: c = 4'b1001; // 10 -> 9
//             4'b1011: c = 4'b0111; // 11 -> 7
//             4'b1100: c = 4'b0110; // 12 -> 6
//             4'b1101: c = 4'b1101; // 13 -> 13
//             4'b1110: c = 4'b1011; // 14 -> 11
//             4'b1111: c = 4'b1100; // 15 -> 12
//             default: c = 4'b1111;
//         endcase
//     end

// endmodule

module GF_multiply(
    input [4:0] a,
    input [4:0] b,
    output reg [4:0] c
);
always @(*) begin
    if(a == 4'd15 || b == 4'd15)begin
        c = 4'd15;    //anyone times 0 to be 0
    end
    else begin
        if(a + b >= 4'd15)begin
            c = a + b - 4'd15;
        end
        else begin
            c = a + b;
        end
    end
end
endmodule






