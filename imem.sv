`ifndef IMEM
`define IMEM
`timescale 1ns/100ps

module imem(
        input  logic 	[15:0]	addr,
        output logic 	[15:0] 	instr
);
        logic 		[15:0] ROM [0:63]; // 64 instructions

        initial begin
                $readmemh("program.hex", ROM); // load program from file
        end

        assign instr = ROM[addr[6:1]]; // word aligned, divide by 2

endmodule
`endif
