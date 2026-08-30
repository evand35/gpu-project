`timescale 1ns/100ps
`include "scoreboard.sv"

module tb_scoreboard;

        logic       clk, reset;
        logic [3:0] check_reg1, check_reg2, check_dest;
        logic       will_write;
        logic       stall;
        logic       issue_valid;
        logic [3:0] issue_dest_reg;
        logic       writeback_valid;
        logic [3:0] writeback_reg;

        scoreboard #(.NUM_REGS(16)) dut(
                .clk(clk), .reset(reset),
                .check_reg1(check_reg1), .check_reg2(check_reg2), .check_dest(check_dest),
                .will_write(will_write), .stall(stall),
                .issue_valid(issue_valid), .issue_dest_reg(issue_dest_reg),
                .writeback_valid(writeback_valid), .writeback_reg(writeback_reg)
        );

        initial clk = 0;
        always #5 clk = ~clk;

        initial begin
                $dumpfile("tb_scoreboard.vcd");
                $dumpvars(0, tb_scoreboard);

                reset = 1;
                check_reg1 = 0; check_reg2 = 0; check_dest = 0; will_write = 0;
                issue_valid = 0; issue_dest_reg = 0;
                writeback_valid = 0; writeback_reg = 0;
                @(posedge clk); #1;
                reset = 0;

                // ── cycle 1: LW R2, ... issues, marks R2 pending ──
                check_reg1 = 4'd0; check_reg2 = 4'd0; check_dest = 4'd2;
                will_write = 1;
                issue_valid = 1; issue_dest_reg = 4'd2;
                @(posedge clk); #1;
                issue_valid = 0; // only pulse for one cycle

                // ── reset check inputs to something genuinely unrelated (R9) ──
                check_reg1 = 4'd9; check_reg2 = 4'd9; check_dest = 4'd9;
                will_write = 0;

                $display("== After LW R2 issues, checking unrelated R9 ==");
                #1;
                $display("stall=%b (expect 0)", stall);
                assert (stall == 0) else $error("FAIL: unrelated reg shouldn't stall");

                // ── cycle 2: ADD tries to read R2 immediately -- should STALL ──
                check_reg1 = 4'd2; check_reg2 = 4'd3; check_dest = 4'd4;
                will_write = 1;
                #1;
                $display("\n== ADD tries to read R2 (still pending) ==");
                $display("stall=%b (expect 1)", stall);
                assert (stall == 1) else $error("FAIL: should stall on pending R2");

                // ── simulate a few cycles passing, still pending ──
                @(posedge clk); #1;
                $display("stall=%b (expect still 1, R2 not written back yet)", stall);
                assert (stall == 1) else $error("FAIL: should still stall");

                // ── cycle N: writeback for R2 finally happens ──
                writeback_valid = 1; writeback_reg = 4'd2;
                @(posedge clk); #1;
                writeback_valid = 0;

                $display("\n== After R2 writeback completes ==");
                #1;
                $display("stall=%b (expect 0, R2 no longer pending)", stall);
                assert (stall == 0) else $error("FAIL: should NOT stall, R2 cleared");

                // ── confirm ADD can now issue ──
                issue_valid = 1; issue_dest_reg = 4'd4;
                @(posedge clk); #1;
                issue_valid = 0;

                // ── unrelated instruction, different registers -- should never stall ──
                check_reg1 = 4'd5; check_reg2 = 4'd6; check_dest = 4'd7;
                will_write = 1;
                #1;
                $display("\n== Unrelated instruction (R5,R6->R7) ==");
                $display("stall=%b (expect 0)", stall);
                assert (stall == 0) else $error("FAIL: unrelated regs shouldn't stall");

                $display("\ndone");
                $finish;
        end

endmodule
