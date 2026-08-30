`timescale 1ns/100ps
`include "rpc_scanner.sv"
module simt_stack(
	input logic		clk,
	input logic		reset,

	input logic		branch,
	input logic	[7:0]	lane_zero,
	input logic	[15:0]	branch_target,
	input logic	[15:0]	fallthrough_pc,
	
	input logic		jump,
	input logic	[15:0]	jump_target,
	
	input logic		pipeline_stall,

	output logic	[15:0]	current_pc,
	output logic	[7:0]	current_mask
);
	localparam STACK_DEPTH = 16;//this will allow about 5 levels of nesting
	//internal logic for the simt_stack
	logic	[15:0]	rpc_stack	[0:STACK_DEPTH-1];
	logic	[15:0]	next_pc_stack	[0:STACK_DEPTH-1];
	logic	[7:0]	mask_stack	[0:STACK_DEPTH-1];
	logic	[4:0]	sp;
	//divide the lane by the zero flag when beq is calculated
	logic	[7:0] taken_mask, not_taken_mask;
	logic	is_divergent;
	
	assign taken_mask = lane_zero & mask_stack[sp];
	assign not_taken_mask = (~lane_zero) & mask_stack[sp];
	assign is_divergent = branch && (taken_mask != 8'b0) && (not_taken_mask != 8'b0);
	
	//find the reconvergence point
	logic  [15:0] rpc_from_scan;

	rpc_scanner scanner(
		.start_pc(current_pc),
		.rpc_found(rpc_from_scan)
	);
	//simt_stack combinational logic
	always_ff @(posedge clk) begin
		//reset logic
		if (reset) begin
			sp			<= 0;
			mask_stack[0]		<= 8'b11111111; //defualt: all on
			next_pc_stack[0]	<= 16'b0;
			rpc_stack[0]		<= 16'hFFFE; //constant signaling no pop state
		end
	 
		else if (!pipeline_stall) begin
			//case 1:reconvergence
			/* once we execute the branch taken, we will walk the
			* pc until we reach the reconvergece point, pop, do
			* the same wiht the branch not taken, pop, then
			* execute from the reconvergence point*/
			if(sp > 0 &&(next_pc_stack[sp] == rpc_stack[sp])) begin
				sp <= sp - 1;
			end
			//case2:divergent branch
			else if (is_divergent) begin
				//push reconvergence point 1st
				mask_stack[sp+1]	<= mask_stack[sp];
				next_pc_stack[sp+1]	<= rpc_from_scan;
				rpc_stack[sp+1]		<= rpc_stack[sp];
				//push not taken branch 2nd
				mask_stack[sp+2]	<= not_taken_mask;
				next_pc_stack[sp+2]	<= fallthrough_pc;
				rpc_stack[sp+2]		<= rpc_from_scan;
				//push the taken branch 3rd
				mask_stack[sp+3]	<= taken_mask;
				next_pc_stack[sp+3]	<= branch_target;
				rpc_stack[sp+3]		<= rpc_from_scan;

				sp <= sp +3; // updtate the stack pointer
			end
			//case3:normal instruction (non-warp-splitting or unanim0us branch)
			else begin//must ask: so then how does it knwo to go to the next entry in the stack
				if (jump)
					next_pc_stack[sp] <= jump_target;
				else if (branch)
					next_pc_stack[sp] <= (taken_mask != 8'b0) ? branch_target : fallthrough_pc;
				else
					next_pc_stack[sp] <= fallthrough_pc;
			end
		end
	end
	//use the simt_stack
	assign current_pc = next_pc_stack[sp];
	assign current_mask = mask_stack[sp];
endmodule 

		
