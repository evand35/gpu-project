`include "alu.sv"
`include "register_file.sv"
`include "register_file_gpu.sv"
`include "util/mux2.sv"
module simd_lanes #(parameter NUM_LANES = 8)(
	input logic			clk,
	input logic		[3:0]	alu_ctrl,
	input logic		[3:0]	rs_addr,
	input logic		[3:0]	rd_addr,
	input logic		[3:0]	write_addr,
	input logic			reg_write,
	input logic		[7:0]	active_mask,
	input logic		[15:0]	imm,
	input logic			alu_src,
	output logic		[15:0]	alu_out [NUM_LANES],
	output logic		[7:0]	lane_zero
); 
	genvar i;
	generate
		for(i = 0; i < NUM_LANES; i = i + 1) begin : lane
			logic 	[15:0] 	rdata1, rdata2;
			logic	[15:0]	alu_b;
			logic		lane_write_en;
			logic		zero, negative, carry, overflow;
			
			assign lane_write_en = reg_write & active_mask[i];
			//each lane shoud have its own private register file
			//and alu
			//since each register file is local, the alu_src mux
			//must be given independatly to each lane aswell
			register_file_gpu #(.LANE_ID(i)) rf_lane(
			        .clk(clk),
			        .write_en(lane_write_en),
			        .reg_addr1(rs_addr),
			        .reg_addr2(rd_addr),
			        .write_reg(write_addr),
			        .write_data(alu_out[i]),
			        .read_data1(rdata1),
			        .read_data2(rdata2)
			);
			alu alu_lane(
				.a(rdata1),
				.b(alu_b),
				.op(alu_ctrl),
				.y(alu_out[i]),
				.zero(zero),
				.negative(negative),
				.carry(carry),
				.overflow(overflow)
			);
			mux2 alu_src_mux(
				.a(imm),
				.b(rdata2),
				.s(alu_src),
				.y(alu_b)
			);
			assign lane_zero[i] = zero;
		end
	endgenerate
endmodule

