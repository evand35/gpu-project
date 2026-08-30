/*program
F000
4000
4000
0000
7000
0000
7000
F000
*/
`timescale 1ns/100ps
`include "rpc_scanner.sv"

module tb_rpc_scanner;

        logic [15:0] start_pc;
        logic [15:0] rpc_found;

        rpc_scanner scanner(
                .start_pc(start_pc),
                .rpc_found(rpc_found)
        );

        initial begin
                #1;
                start_pc = 16'h0002;
                #1;
                $display("start_pc=%04h rpc_found=%04h (expect 000c)", start_pc, rpc_found);
                assert (rpc_found == 16'h000c) else $error("FAIL: wrong RPC found");
                $display("done");
                $finish;
        end

endmodule
