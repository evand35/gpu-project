`timescale 1ns/100ps

module rpc_scanner(
        input  logic [15:0] start_pc,
        output logic [15:0] rpc_found
);
        localparam [3:0] RECONV_OP = 4'b0111;
	localparam [3:0] BEQ_OP  = 4'b0100;
	localparam [3:0] BNE_OP = 4'b0101;
        logic [15:0] ROM [0:63];

        initial begin
                $readmemh("program.hex", ROM);
        end

        logic [5:0] start_word;
        assign start_word = start_pc[6:1];

        integer i;
        logic [6:0] idx;
        logic [3:0] op_at_idx;
        logic       found;
        logic [15:0] word_at_idx;
        logic [5:0] idx_lower;
	integer depth;
        always @(*) begin
                rpc_found = 16'hFFFE;
                found     = 1'b0;
		depth = 0;
                for (i = 1; i <= 63; i = i + 1) begin
                        idx = start_word + i;
                        if (!found && idx < 64) begin
                                word_at_idx = ROM[idx];
                                op_at_idx   = word_at_idx[15:12];
				if (op_at_idx == BEQ_OP || op_at_idx == BNE_OP) begin
					depth = depth +1;
				end
                                else if (op_at_idx == RECONV_OP) begin
					if(depth  == 0) begin
                                        idx_lower = idx[5:0];
                                        rpc_found = {idx_lower, 1'b0};
                                        found = 1'b1;
				end else begin
					depth = depth -1;
				end
                                end
                        end
                end
        end

endmodule
