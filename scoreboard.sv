`timescale 1ns/100ps
module scoreboard #(parameter NUM_REGS = 16)(
	input logic		clk,
	input logic		reset, 
	input logic	[3:0]	check_reg1,
	input logic	[3:0]	check_reg2,
	input logic	[3:0]	check_dest,
	input logic		will_write,

	output logic		stall,

	input logic		issue_valid,	
	input logic 	[3:0]	issue_dest_reg,
	input logic             writeback_valid,
	input logic	[3:0]	writeback_reg
);
	logic 	[NUM_REGS-1:0]	pending;
	assign stall = pending[check_reg1] || pending[check_reg2] || (will_write && pending[check_dest]);


	always_ff @(posedge clk) begin
		if (reset) begin
			pending <= '0;
		end
		else begin
			if (issue_valid)
				pending[issue_dest_reg] <= 1'b1;

			if (writeback_valid)
				pending[writeback_reg] <= 1'b0;
		end
	end
endmodule
