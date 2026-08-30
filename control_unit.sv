`ifndef CONTROL_UNIT
`define CONTROL_UNIT
`timescale 1ns/100ps

module control_unit(//the op and the funct codes are the only thing that affect the control
        input  logic	[3:0] 	op,
        input  logic 	[3:0] 	funct,

        // datapath control signals
        output logic       	reg_write,
        output logic       	mem_write,
        output logic       	mem_read,
        output logic       	mem_to_reg,
        output logic       	alu_src,
        output logic       	branch,
        output logic       	jump,
        output logic       	jr,

        // alu control
        output logic 	[3:0] 	alu_ctrl
);

        always_comb begin
                //set defaults
                reg_write  = 0;
                mem_write  = 0;
                mem_read   = 0;
                mem_to_reg = 0;
                alu_src    = 0;
                branch     = 0;
                jump       = 0;
                jr         = 0;
                alu_ctrl   = 4'b1010; // defaulted to PASS(doesnt rlly matter

                case(op)
                        4'b0000: begin // R-type
                                reg_write = 1;
                                alu_ctrl  = funct; 
				// funct directly becomes aluCTRL only R type instrucitons really need to change the alu code wiht the ficntion code, we map out the fuction codes first then use those for the other signals by direcly maint the alu control, this does mean alot more gates but less work, the coding is simpler
                        end

                        4'b0001: begin // ADDI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b0000; // ADD
                        end

                        4'b0010: begin // LW
                                reg_write  = 1;
                                mem_read   = 1;
                                mem_to_reg = 1;
                                alu_src    = 1;
                                alu_ctrl   = 4'b0000; // ADD (addr calc)
                        end

                        4'b0011: begin // SW
                                mem_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b0000; // ADD (addr calc)
                        end

                        4'b0100: begin // BEQ
                                branch   = 1;
                                alu_ctrl = 4'b0001; // SUB (zero flag → branch)
                        end

                        4'b0101: begin // BNE
                                branch   = 1;
                                alu_ctrl = 4'b0001; // SUB (zero flag → branch)
                        end

                        4'b0110: begin // J
                                jump     = 1;
                                alu_ctrl = 4'b1010; // PASS (ALU unused)
                        end

                        4'b0111: begin // JAL
                                reg_write = 1;      // writes PC+2 to R15
                                jump      = 1;
                                alu_ctrl  = 4'b1010; // PASS (ALU unused)
                        end

                        4'b1000: begin // LI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b1010; // PASS (imm through)
                        end

                        4'b1001: begin // ANDI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b0010; // AND
                        end

                        4'b1010: begin // ORI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b0011; // OR
                        end

                        4'b1011: begin // XORI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b0100; // XOR
                        end

                        4'b1100: begin // SLTI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b1000; // SLT
                        end

                        4'b1101: begin // LUI
                                reg_write = 1;
                                alu_src   = 1;
                                alu_ctrl  = 4'b1001; // LUI
                        end

                        4'b1110: begin // JR
                                jr       = 1;
                                alu_ctrl = 4'b1010; // PASS (ALU unused)
                        end

                        4'b1111: begin // NOP
                                // all signals stay 0
                                alu_ctrl = 4'b1010; // PASS
                        end

                        default: begin
                                alu_ctrl = 4'b1010; // PASS
                        end
                endcase
        end

endmodule
`endif
