`ifndef REGISTER_FILE
`define REGISTER_FILE
`timescale 1ns/100ps
module register_file(
	input logic 		clk,
	input logic		write_en,
	input logic	[3:0]	reg_addr1,
	input logic	[3:0]	reg_addr2,
	input logic	[3:0]	write_reg,
	input logic	[15:0] 	write_data,
	output logic	[15:0]	read_data1,
	output logic	[15:0]  read_data2
);
	logic		[15:0] registers [0:15]; //16 regsiters each 16 bits wide
	//innitialize them all to zero in start
	integer i;
	initial begin 
		for(i = 0; i<16; i = i + 1)
			registers[i] = 16'b0;
	end
	always_ff @(negedge clk) begin
		if (write_en)
			registers[write_reg] <= write_data;
	end
	assign read_data1 = registers[reg_addr1];
	assign read_data2 = registers[reg_addr2];
endmodule
`endif
