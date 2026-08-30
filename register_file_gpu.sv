`timescale 1ns/100ps
`include "register_file.sv"

module register_file_gpu #(parameter LANE_ID = 0)(
        input  logic         clk,
        input  logic         write_en,
        input  logic [3:0]   reg_addr1,
        input  logic [3:0]   reg_addr2,
        input  logic [3:0]   write_reg,
        input  logic [15:0]  write_data,
        output logic [15:0]  read_data1,
        output logic [15:0]  read_data2
);

        logic [15:0] rd1_internal, rd2_internal;
        logic        write_en_gated;

        // block any write attempt to R14 (lane_id is read-only)
        assign write_en_gated = write_en & (write_reg != 4'd14);

        register_file rf(
                .clk(clk),
                .write_en(write_en_gated),
                .reg_addr1(reg_addr1),
                .reg_addr2(reg_addr2),
                .write_reg(write_reg),
                .write_data(write_data),
                .read_data1(rd1_internal),
                .read_data2(rd2_internal)
        );

        // override read value if reading R14 — always return this lane's ID
        assign read_data1 = (reg_addr1 == 4'd14) ? LANE_ID : rd1_internal;
        assign read_data2 = (reg_addr2 == 4'd14) ? LANE_ID : rd2_internal;

endmodule
