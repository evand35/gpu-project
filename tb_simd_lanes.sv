`timescale 1ns/100ps
`include "simd_lanes.sv"

module tb_simd_lanes;

        parameter NUM_LANES = 8;

        logic                    clk;
        logic [3:0]               alu_ctrl;
        logic [3:0]               rs_addr;
        logic [3:0]               rd_addr;
        logic [3:0]               write_addr;
        logic                    reg_write;
        logic [7:0]               active_mask;
        logic [15:0]              imm;
        logic                    alu_src;
        logic [15:0]              alu_out [NUM_LANES];

        simd_lanes #(.NUM_LANES(NUM_LANES)) dut (
                .clk(clk),
                .alu_ctrl(alu_ctrl),
                .rs_addr(rs_addr),
                .rd_addr(rd_addr),
                .write_addr(write_addr),
                .reg_write(reg_write),
                .active_mask(active_mask),
                .imm(imm),
                .alu_src(alu_src),
                .alu_out(alu_out)
        );

        // clock generation
        initial clk = 0;
        always #5 clk = ~clk;

        integer lane;

        initial begin
                $dumpfile("tb_simd_lanes.vcd");
                $dumpvars(0, tb_simd_lanes);

                // ── STEP 1: load different R1 values into each lane ──
                // use LI-style: write immediate directly using alu PASS op
                alu_ctrl   = 4'b1010; // PASS b (b = imm)
                alu_src    = 1;       // select immediate
                write_addr = 4'd1;    // writing to R1
                reg_write  = 1;

                for (lane = 0; lane < NUM_LANES; lane = lane + 1) begin
                        active_mask = (8'b1 << lane); // only this lane active
                        imm         = lane + 10;      // lane 0 gets 10, lane1 gets 11, etc
                        @(negedge clk); #1;
                end

                // ── STEP 2: load different R2 values into each lane ──
                write_addr = 4'd2; // writing to R2
                for (lane = 0; lane < NUM_LANES; lane = lane + 1) begin
                        active_mask = (8'b1 << lane);
                        imm         = lane + 100; // lane0 gets 100, lane1 gets 101, etc
                        @(negedge clk); #1;
                end
		
		$display("\nBefore ADD - checking R1/R2 values per lane:");
		$display("Lane 0: R1=%0h R2=%0h", dut.lane[0].rf_lane.registers[1], dut.lane[0].rf_lane.registers[2]);
		$display("Lane 1: R1=%0h R2=%0h", dut.lane[1].rf_lane.registers[1], dut.lane[1].rf_lane.registers[2]);
		$display("Lane 7: R1=%0h R2=%0h", dut.lane[7].rf_lane.registers[1], dut.lane[7].rf_lane.registers[2]);

                // ── STEP 3: run shared ADD instruction across ALL lanes ──
                alu_ctrl    = 4'b0000; // ADD
                alu_src     = 0;       // use register not immediate
                rs_addr     = 4'd1;    // R1
                rd_addr     = 4'd2;    // R2
                write_addr  = 4'd0;    // write to R0 (accumulator)
                active_mask = 8'b11111111; // ALL lanes active
                reg_write   = 1;

                @(negedge clk); #1;
		#1;	
                // ── check results ──
                $display("\n== SIMD ADD results (R1 + R2 per lane) ==");
                $display("Lane 0: R0=%0d (expected %0d)", dut.lane[0].rf_lane.registers[0], (0+10)+(0+100));
		$display("Lane 1: R0=%0d (expected %0d)", dut.lane[1].rf_lane.registers[0], (1+10)+(1+100));
		$display("Lane 2: R0=%0d (expected %0d)", dut.lane[2].rf_lane.registers[0], (2+10)+(2+100));
		$display("Lane 3: R0=%0d (expected %0d)", dut.lane[3].rf_lane.registers[0], (3+10)+(3+100));
		$display("Lane 4: R0=%0d (expected %0d)", dut.lane[4].rf_lane.registers[0], (4+10)+(4+100));
		$display("Lane 5: R0=%0d (expected %0d)", dut.lane[5].rf_lane.registers[0], (5+10)+(5+100));
		$display("Lane 6: R0=%0d (expected %0d)", dut.lane[6].rf_lane.registers[0], (6+10)+(6+100));
		$display("Lane 7: R0=%0d (expected %0d)", dut.lane[7].rf_lane.registers[0], (7+10)+(7+100));

		assert (dut.lane[0].rf_lane.registers[0] == (0+10)+(0+100)) else $error("FAIL lane 0");
		assert (dut.lane[1].rf_lane.registers[0] == (1+10)+(1+100)) else $error("FAIL lane 1");
		assert (dut.lane[7].rf_lane.registers[0] == (7+10)+(7+100)) else $error("FAIL lane 7");

                // ── STEP 4: test active_mask divergence ──
                // disable lanes 0,1,2 — only 3-7 should update R0
                $display("\n== Testing active_mask divergence ==");
                alu_ctrl    = 4'b0001; // SUB this time
                active_mask = 8'b11111000; // lanes 0,1,2 disabled
                @(negedge clk); #1;

                $display("Lane 0: R0 = %0h", dut.lane[0].rf_lane.registers[0]);
		$display("Lane 1: R0 = %0h", dut.lane[1].rf_lane.registers[0]);
		$display("Lane 2: R0 = %0h", dut.lane[2].rf_lane.registers[0]);
		$display("Lane 3: R0 = %0h", dut.lane[3].rf_lane.registers[0]);
		$display("Lane 4: R0 = %0h", dut.lane[4].rf_lane.registers[0]);
		$display("Lane 5: R0 = %0h", dut.lane[5].rf_lane.registers[0]);
		$display("Lane 6: R0 = %0h", dut.lane[6].rf_lane.registers[0]);
		$display("Lane 7: R0 = %0h", dut.lane[7].rf_lane.registers[0]);
                
		$display("\ndone");
                $finish;
        end

endmodule
