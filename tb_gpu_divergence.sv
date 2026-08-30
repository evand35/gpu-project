`timescale 1ns/100ps
`include "gpu_datapath.sv"

module tb_gpu_divergence;

        logic        clk, reset;
        logic [15:0] pc_out;
        logic [15:0] alu_out [8];

        gpu_datapath #(.NUM_LANES(8)) dut(
                .clk(clk), .reset(reset), .pc_out(pc_out), .alu_out(alu_out)
        );

        initial clk = 0;
        always #5 clk = ~clk;

        initial begin
                $dumpfile("tb_gpu_divergence.vcd");
                $dumpvars(0, tb_gpu_divergence);

                $display("\n== Loaded program.hex ==");
                for (int a = 0; a < 8; a = a + 1)
                        $display("addr %02h: %04h", a*2, dut.imem_unit.ROM[a]);

                reset = 1;
                @(posedge clk); #1;
                @(posedge clk); #1;
                reset = 0;

                repeat (10) begin
                        @(posedge clk); #1;
                        $display("pc=%04h mask=%08b", pc_out, dut.active_mask);
                end

                $display("\n== R2 per lane (expect lane0=1, lanes1-7=99) ==");
		
		$display("Lane 0: R2=%0d", dut.lanes.lane[0].rf_lane.rf.registers[2]);
		$display("Lane 1: R2=%0d", dut.lanes.lane[1].rf_lane.rf.registers[2]);
		$display("Lane 2: R2=%0d", dut.lanes.lane[2].rf_lane.rf.registers[2]);
		$display("Lane 3: R2=%0d", dut.lanes.lane[3].rf_lane.rf.registers[2]);
		$display("Lane 4: R2=%0d", dut.lanes.lane[4].rf_lane.rf.registers[2]);
		$display("Lane 5: R2=%0d", dut.lanes.lane[5].rf_lane.rf.registers[2]);
		$display("Lane 6: R2=%0d", dut.lanes.lane[6].rf_lane.rf.registers[2]);
		$display("Lane 7: R2=%0d", dut.lanes.lane[7].rf_lane.rf.registers[2]);
                
		assert (dut.lanes.lane[0].rf_lane.rf.registers[2] == 1)  else $error("FAIL lane 0");
                assert (dut.lanes.lane[3].rf_lane.rf.registers[2] == 99) else $error("FAIL lane 3");
                assert (dut.lanes.lane[7].rf_lane.rf.registers[2] == 99) else $error("FAIL lane 7");

                $display("\ndone");
                $finish;
        end

endmodule
