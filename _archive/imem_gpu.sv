`timescale 1ns/100ps

module imem_gpu(
	input logic	[15:0]	addr,
	output logic	[15:0]	instr,
	output logic	[15:0]	rom_data [0:63] //create ROM array from imem that that the RPC scanner can look through
);
	logic [15:0] ROM [0:63];
	initial begin
		$readmemh("program.hex", ROM);
	end
	assign instr = ROM[addr[6:1]]; //read only single instruciton 
	genvar g;
	generate
		for (g = 0; g < 64; g = g + 1) begin : rom_export //read only block of 64 lines of code
			assign rom_data[g] = ROM[g];
		end
	endgenerate
endmodule
