`ifndef MUX2
`define MUX2
`timescale 1ns/100ps
module mux2(
	input		[15:0]	a,
	input 		[15:0]	b,
	input			s,
	output		[15:0]	y
);
	assign y = s ? a : b;
endmodule
`endif
