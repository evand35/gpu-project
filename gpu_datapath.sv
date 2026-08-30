`timescale 1ns/100ps
`include "control_unit.sv"
`include "sign_extend.sv"
`include "simd_lanes.sv"
`include "imem.sv"
`include "simt_stack.sv"
`include "dmem_gpu.sv"
`include "scoreboard.sv"


module gpu_datapath #(parameter NUM_LANES = 8)(
	input logic		clk,
	input logic		reset,
	output logic	[15:0]	pc_out,
	output logic	[15:0]	alu_out [NUM_LANES]
);
	//pc
	logic		[15:0]	pc;
	logic           [15:0]  pc_plus2;

	assign pc 	= pc_out;
	assign pc_plus2 = pc + 16'd2;

	//ifetch
	logic	[15:0]	instr;
	imem imem_unit(
		.addr(pc),
		.instr(instr)
	);
	
	logic	[3:0]	op_field;
	logic	[3:0]	rd_field;
	logic 	[3:0]	rs_field;
	logic	[3:0]	funct_field;
	logic	[7:0]	imm_field;

	assign op_field		= instr[15:12];
	assign rd_field		= instr[11:8];
	assign rs_field		= instr[7:4];
	assign funct_field	= instr[3:0];
	assign imm_field	= instr[7:0];
	//r-type writes to r0, while i type writes to rd
	logic [3:0] write_reg;
	assign write_reg = (op_field == 4'b0000)? 4'b0000 : rd_field;
	//ctrl
	logic		reg_write;
	logic		mem_write;
	logic		mem_read;
	logic		mem_to_reg;
	logic 		alu_src;
	logic		branch;
	logic		jump;
	logic		jr;
	logic	[3:0]	alu_ctrl;

	control_unit ctrl_unit(
		.op(op_field),
		.funct(funct_field),
		.reg_write(reg_write),
		.mem_write(mem_write),
		.mem_read(mem_read),
		.mem_to_reg(mem_to_reg),
		.alu_src(alu_src),
		.branch(branch),
		.jump(jump),
		.jr(jr),
		.alu_ctrl(alu_ctrl)
);
        logic [15:0] sign_imm;

        sign_extend se(
                .a(imm_field),
                .y(sign_imm)
        );

        //branch target = pc+2 + signedImm << 1
	logic [15:0]	shift_imm;
	logic [15:0]	branch_target;

	assign shift_imm	= {sign_imm[14:0], 1'b0};
	assign branch_target	= pc_plus2 + shift_imm;
	//jump target  = {pc+2[15:13], instr[11:0], 1'b0}
	logic [11:0]	jump_imm;
	logic [2:0]	pc_top;
	logic [15:0]	jump_target;

	assign jump_imm = instr[11:0];
	assign pc_top	= pc_plus2[15:13];
	assign jump_target = {pc_top, jump_imm, 1'b0};
	
	// simt_stack
	logic [7:0]	active_mask;
	logic [7:0]	lane_zero;
	
	logic [15:0] mem_addr;
	logic [15:0] mem_write_data;
	logic [15:0] mem_read_data;
	logic	     dmem_ready;

	assign mem_addr		= alu_out[0];
	assign mem_write_data	= alu_out[0];

	dmem_gpu #(.LATENCY(5)) dmem_unit(
		.clk(clk),
		.reset(reset),
		.mem_read(mem_read),
		.mem_write(mem_write),
		.addr(mem_addr),
		.write_data(mem_write_data),
		.dmem_ready(dmem_ready),
		.read_data(mem_read_data)
	);
	logic scoreboard_stall;
	logic mem_stall;
	logic pipeline_stall;
	logic writeback_fires;

	assign mem_stall = (mem_read || mem_write) && !dmem_ready;
	assign pipeline_stall = scoreboard_stall || mem_stall;
	assign writeback_fires = (reg_write && !mem_read) || (mem_read && dmem_ready);
	
	scoreboard #(.NUM_REGS(16)) sb(
		.clk(clk),
		.reset(reset),
		.check_reg1(rs_field),
		.check_reg2(rd_field),
		.check_dest(write_reg),
		.will_write(reg_write),
		.stall(scoreboard_stall),
		.issue_valid(reg_write && !pipeline_stall),
		.issue_dest_reg(write_reg),
		.writeback_valid(writeback_fires),
		.writeback_reg(write_reg)
	);
		
	simt_stack stack(
		.clk(clk),
		.reset(reset),
		.branch(branch),
		.lane_zero(lane_zero),
		.branch_target(branch_target),
		.fallthrough_pc(pc_plus2),
		.jump(jump),
		.jump_target(jump_target),
		.pipeline_stall(pipeline_stall),
		.current_pc(pc_out),
		.current_mask(active_mask)
	);
        //simd execution core
        simd_lanes #(.NUM_LANES(NUM_LANES)) lanes(
                .clk(clk),
                .alu_ctrl(alu_ctrl),
                .rs_addr(rs_field),
                .rd_addr(rd_field),
                .write_addr(write_reg),
                .reg_write(reg_write && !pipeline_stall),
                .active_mask(active_mask),
                .imm(sign_imm),
                .alu_src(alu_src),
                .alu_out(alu_out),
		.lane_zero(lane_zero)
        );
endmodule      
		

