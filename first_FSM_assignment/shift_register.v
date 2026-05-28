module shift_register #( 
	parameter CNTR_WIDTH = 8,
	parameter DATA_WIDTH = 7
)(
	input data_in,
	input reg clk,
	input reg rst,
	output reg [CNTR_WIDTH-1:0] counter,
	output reg [DATA_WIDTH-1:0] data_out
);

	parameter PATTERN = 7'b1001110;
	parameter CAN_MATCH = 0;

	reg [2:0] count;
	reg can_match;

	always@(posedge clk) begin
		if(rst) begin
			count <= 0;
			can_match <= 0;
		end
		else begin
			count <= count + 1'b1;
			if(count == DATA_WIDTH)
				can_match <= 1;
		end
	end

	always@(posedge clk) begin
		if (rst) begin
			data_out <= '0;
			counter <= '0;
		end
		else begin
			data_out <= {data_out[DATA_WIDTH-2:0], data_in};
			if (&counter) counter <= counter;
			else if (data_out == PATTERN && can_match == 1) counter <= counter + 1'b1;
		end
	end
endmodule
