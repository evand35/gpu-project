/*
F000
4000
0000
0000
0000
7000
F000
F000
*/
`timescale 1ns/100ps
`include "simt_stack.sv"

module tb_simt_stack;

        logic        clk;
        logic        reset;
        logic        branch;
        logic [7:0]  lane_zero;
        logic [15:0] branch_target;
        logic [15:0] fallthrough_pc;
        logic [15:0] current_pc;
        logic [7:0]  current_mask;

        simt_stack dut(
                .clk(clk),
                .reset(reset),
                .branch(branch),
                .lane_zero(lane_zero),
                .branch_target(branch_target),
                .fallthrough_pc(fallthrough_pc),
                .current_pc(current_pc),
                .current_mask(current_mask)
        );

        initial clk = 0;
        always #5 clk = ~clk;

        initial begin
                $dumpfile("tb_simt_stack.vcd");
                $dumpvars(0, tb_simt_stack);

                reset = 1;
                branch = 0;
                lane_zero = 8'b0;
                branch_target = 16'h0000;
                fallthrough_pc = 16'h0000;
                @(posedge clk); #1;
                @(posedge clk); #1;
                reset = 0;

                $display("\n== Initial state (A, address 0x0000) ==");
                $display("pc=%04h mask=%08b", current_pc, current_mask);

                // ── run A: normal instruction, advances to B's address (0x0002) ──
                branch = 0;
                fallthrough_pc = 16'h0002;
                @(posedge clk); #1;

                $display("\n== After A: now at B (0x0002) ==");
                $display("pc=%04h mask=%08b (expect pc=0002)", current_pc, current_mask);
                assert (current_pc == 16'h0002) else $error("FAIL: didn't reach B");

                // ── NOW assert the divergent branch, with current_pc correctly at B's address ──
                branch         = 1;
                lane_zero      = 8'b11110000; // lanes 4-7 taken, lanes 0-3 not
                branch_target  = 16'h0004;    // C
                fallthrough_pc = 16'h0008;    // D
                @(posedge clk); #1;

                $display("\n== After divergent branch (push) ==");
                $display("pc=%04h mask=%08b (expect pc=0004 mask=11110000)", current_pc, current_mask);
                assert (current_pc == 16'h0004) else $error("FAIL push: wrong pc");
                assert (current_mask == 8'b11110000) else $error("FAIL push: wrong mask");

                // ── C runs, sets next_pc toward E (0x000a) ──
                branch = 0;
                fallthrough_pc = 16'h000a;
                @(posedge clk); #1;

                $display("\n== C sets next_pc=000a (pop not yet checked) ==");
                $display("pc=%04h mask=%08b", current_pc, current_mask);

                // ── one more cycle needed for the pop check to actually fire ──
                @(posedge clk); #1;

                $display("\n== Pop #1 (should switch to D, not-taken) ==");
                $display("pc=%04h mask=%08b (expect pc=0008 mask=00001111)", current_pc, current_mask);
                assert (current_pc == 16'h0008) else $error("FAIL pop1: wrong pc");
                assert (current_mask == 8'b00001111) else $error("FAIL pop1: wrong mask");

                // ── D runs, sets next_pc toward E (0x000a) too ──
                fallthrough_pc = 16'h000a;
                @(posedge clk); #1;

                $display("\n== D sets next_pc=000a (pop not yet checked) ==");
                $display("pc=%04h mask=%08b", current_pc, current_mask);

                @(posedge clk); #1;

                $display("\n== Pop #2 (should fully reconverge) ==");
                $display("pc=%04h mask=%08b (expect pc=000a mask=11111111)", current_pc, current_mask);
                assert (current_pc == 16'h000a) else $error("FAIL pop2: wrong pc");
                assert (current_mask == 8'b11111111) else $error("FAIL pop2: wrong mask");

                $display("\ndone");
                $finish;
        end

endmodule
