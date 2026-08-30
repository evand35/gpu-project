`timescale 1ns/100ps
module dmem_gpu #(parameter LATENCY = 5)(
	input logic		clk,
	input logic	 	reset,
	input logic		mem_read,
	input logic		mem_write,
	input logic	[15:0] 	addr,
	input logic	[15:0]	write_data,
	output logic		dmem_ready,
	output logic	[15:0]	read_data
);
	logic		[15:0] RAM [0:63];
	integer i;
	initial begin 
		for (i = 0; i < 64; i = i + 1)
			RAM[i] = 16'b0;
	end
	logic [3:0] delay_counter;
	
	always_ff @(posedge clk) begin
		if (reset) begin
			delay_counter <= 0;
			dmem_ready <= 0;
		end else begin
			if(mem_read || mem_write) begin
				if(delay_counter == LATENCY - 1) begin
					dmem_ready <= 1;
					delay_counter <= 0;
					if ( mem_write)
						RAM[addr[6:1]] <= write_data;
				end else begin
					dmem_ready <=0;
					delay_counter <= delay_counter + 1;
				end
			end else begin
				dmem_ready <= 0;
				delay_counter <= 0;
			end
		end
	end
	assign read_data = RAM[addr[6:1]];
endmodule

