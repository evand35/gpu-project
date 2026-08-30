`ifndef ALU
`define ALU
`timescale 1ns/100ps
module alu(
        input logic     [15:0]  a,b,
        input logic     [3:0]   op,
        output logic    [15:0]  y,
        //flags
        output logic            zero,
        output logic            negative,
        output logic            carry,
        output logic            overflow
);
        logic [16:0] 	full;       // 17 bit full with the last bit equaling the carry
        logic [15:0] 	full_result;// workaround: icarus doesnt support bit selects on signals in always blocks
        logic        	full_carry; // workaround: same issue for single bit select
        logic [7:0]  	b_lower;    // workaround: icarus doesnt support picking out specific input digits
        logic [3:0]  	shift_amt;  // workaround: same issue for shift amount
        logic        	a_sign;     // workaround: same issue for sign bits
        logic        	b_sign;     // workaround: same issue for sign bits
	logic	     	y_sign;

        assign full_result = full[15:0];
        assign full_carry  = full[16];
        assign b_lower     = b[7:0];
        assign shift_amt   = b[3:0];
        assign a_sign      = a[15];
        assign b_sign      = b[15];
	assign y_sign	   = y[15];
        always_comb begin

     		/// initialize
                full     = 17'b0;
                y        = 16'b0;
                carry    = 1'b0;
                overflow = 1'b0;

                case(op)
                        4'b0000: begin // add
                                full     = {1'b0, a} + {1'b0, b};
                                y        = full_result;
                                carry    = full_carry;
                                overflow = (a_sign == b_sign) && (y_sign != a_sign); // overflow occurs when both inputs have same sign but result sign changes
                        end
                        4'b0001: begin // sub
                                full     = {1'b0, a} - {1'b0, b};
                                y        = full_result;
                                carry    = full_carry;
                                overflow = (a_sign != b_sign) && (y_sign != a_sign); // overflow occurs when inputs have different signs but result sign changes
                        end
                        4'b0010: y = a & b;          // and
                        4'b0011: y = a | b;          // or
                        4'b0100: y = a ^ b;          // xor
                        4'b0101: y = ~a;             // not
                        4'b0110: y = a << shift_amt; // sll
                        4'b0111: y = a >> shift_amt; // slr (logical, fills with 0)
                        4'b1000: y = (a < b) ? 16'b1 : 16'b0; // slt
                        4'b1001: y = {b_lower, 8'b0}; // lui: shift lower byte of b to upper byte
                        4'b1010: y = b;              // pass a (no op)
                        4'b1011: y = 16'b0;
                        4'b1100: y = 16'b0;
                        4'b1101: y = 16'b0;
                        4'b1110: y = 16'b0;
                        4'b1111: y = b;
                        default: y = 16'b0;
                endcase
        end
        assign zero     = (y == 16'b0);   // zero flag: result is zero
        assign negative = y_sign;           // negative flag: top bit of result
endmodule
`endif
