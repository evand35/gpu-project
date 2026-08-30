`timescale 1ns/100ps
`include "gpu_datapath.sv"

module tb_gpu_datapath;

        logic        clk;
        logic        reset;
        logic [15:0] pc_out;
        logic [15:0] alu_out [8];

        gpu_datapath #(.NUM_LANES(8)) dut(
                .clk(clk),
                .reset(reset),
                .pc_out(pc_out),
                .alu_out(alu_out)
        );

        initial clk = 0;
        always #5 clk = ~clk;

        integer lane;

        initial begin
                $dumpfile("tb_gpu_datapath.vcd");
                $dumpvars(0, tb_gpu_datapath);

		// ── dump the loaded program so we can see exactly what's running ──
        	$display("\n== Loaded program.hex ==");
        	for (int addr = 0; addr < 16; addr = addr + 1) begin
        	        $display("addr %02h: %04h", addr*2, dut.imem_unit.ROM[addr]);
        	end
        	$display("");
	
                // reset
                reset = 1;
                @(posedge clk); #1;
                @(posedge clk); #1;
                @(posedge clk); #1;
                reset = 0;

                // run enough cycles for the program to complete
                repeat (6) begin
                        @(posedge clk); #1;
                        $display("pc=%04h", pc_out);
                end

                // check results: each lane's R0 should be 100 + lane_id
                $display("\n== Per-lane R0 results (100 + lane_id) ==");
                for (lane = 0; lane < 8; lane = lane + 1) begin
                        case (lane)
                                0: $display("Lane 0: R0=%0d (expected 100)", dut.lanes.lane[0].rf_lane.rf.registers[0]);
                                1: $display("Lane 1: R0=%0d (expected 101)", dut.lanes.lane[1].rf_lane.rf.registers[0]);
                                2: $display("Lane 2: R0=%0d (expected 102)", dut.lanes.lane[2].rf_lane.rf.registers[0]);
                                3: $display("Lane 3: R0=%0d (expected 103)", dut.lanes.lane[3].rf_lane.rf.registers[0]);
                                4: $display("Lane 4: R0=%0d (expected 104)", dut.lanes.lane[4].rf_lane.rf.registers[0]);
                                5: $display("Lane 5: R0=%0d (expected 105)", dut.lanes.lane[5].rf_lane.rf.registers[0]);
                                6: $display("Lane 6: R0=%0d (expected 106)", dut.lanes.lane[6].rf_lane.rf.registers[0]);
                                7: $display("Lane 7: R0=%0d (expected 107)", dut.lanes.lane[7].rf_lane.rf.registers[0]);
                        endcase
                end

                assert (dut.lanes.lane[0].rf_lane.rf.registers[0] == 100) else $error("FAIL lane 0");
                assert (dut.lanes.lane[3].rf_lane.rf.registers[0] == 103) else $error("FAIL lane 3");
                assert (dut.lanes.lane[7].rf_lane.rf.registers[0] == 107) else $error("FAIL lane 7");

                $display("\ndone");
                $finish;
        end

endmodule
