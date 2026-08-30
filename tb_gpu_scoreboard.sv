`timescale 1ns/100ps
`include "gpu_datapath.sv"

module tb_gpu_scoreboard;

        logic        clk, reset;
        logic [15:0] pc_out;
        logic [15:0] alu_out [8];

        gpu_datapath #(.NUM_LANES(8)) dut(
                .clk(clk), .reset(reset), .pc_out(pc_out), .alu_out(alu_out)
        );

        initial clk = 0;
        always #5 clk = ~clk;

        initial begin
                $dumpfile("tb_gpu_scoreboard.vcd");
                $dumpvars(0, tb_gpu_scoreboard);

                $display("\n== Loaded program.hex ==");
                for (int a = 0; a < 8; a = a + 1)
                        $display("addr %02h: %04h", a*2, dut.imem_unit.ROM[a]);

                reset = 1;
                @(posedge clk); #1;
                @(posedge clk); #1;
                reset = 0;

                // run enough cycles to cover the 5-cycle memory latency + a few extra
                repeat (14) begin
                        @(posedge clk); #1;
                        $display("pc=%04h stall=%b mem_stall=%b scoreboard_stall=%b dmem_ready=%b",
                                pc_out, dut.pipeline_stall, dut.mem_stall,
                                dut.scoreboard_stall, dut.dmem_ready);
                end

                $display("\n== Final R0 (lane 0) ==");
                $display("R0=%0d (should reflect ADD using LOADED R2, not garbage)",
                        dut.lanes.lane[0].rf_lane.rf.registers[0]);

                $display("\ndone");
                $finish;
        end

endmodule
