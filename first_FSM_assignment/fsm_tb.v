module fsm_tb();

	parameter CNTR_WIDTH = 4;
	parameter DATA_WIDTH = 7;

	reg data_in;	
	reg clk;
	reg fsm_rst;
	reg shift_rst;
	reg [CNTR_WIDTH-1:0] fsm_counter;
	reg [DATA_WIDTH-1:0] shift_reg_counter;
	reg [DATA_WIDTH-1:0] reg_out;
	reg err_flag;

	finite_state_machine #(
		.CNTR_WIDTH(CNTR_WIDTH)
	) my_fsm (
		.clk(clk),
		.rst(fsm_rst),
		.in(data_in),
		.counter(fsm_counter)
	);

	shift_register #(
		.CNTR_WIDTH(CNTR_WIDTH),
		.DATA_WIDTH(DATA_WIDTH)
	)
	my_shift_reg(
		.data_in(data_in),
		.clk(clk),
		.rst(shift_rst),
		.counter(shift_reg_counter),
		.data_out(reg_out)
	); 


	initial begin
		fsm_rst <= 1'b0;
		shift_rst <= 1'b0;
		err_flag <= 1'b0;
		data_in <= 1'b0;
		clk <= 1'b0;
	end

	always begin
		#5;
		clk = ~clk; 
	end

	initial begin
		@(posedge clk);
		fsm_rst <= 1'b1;
		shift_rst <= 1'b1;
		@(posedge clk);
		fsm_rst <= 1'b0;
		shift_rst <= 1'b0;

		// This offsets the FSM counter and the Shift register counter.
		// This should raise the "err_flag"
		// repeat(2)@(posedge clk)
		// @(posedge clk);
		// shift_rst <= 1'b0;
		// @(posedge clk);
		// shift_rst <= 1'b1;
		// @(posedge clk);
		// shift_rst <= 1'b0;
	end

	initial begin
			// Pattern is 1001110

			// This always provides the pattern as input.
			// Can be used to varify that the Shift Reg and FSM work.

			// repeat(3)@(posedge clk);
			// @(posedge clk);
			// data_in <= 1; 
			// @(posedge clk);
			// data_in <= 0; 
			// @(posedge clk);
			// data_in <= 0; 
			// @(posedge clk);
			// data_in <= 1; 
			// @(posedge clk);
			// data_in <= 1; 
			// @(posedge clk);
			// data_in <= 1; 
			// @(posedge clk);
			// data_in <= 0; 

			repeat(1000) begin
			@(posedge clk);
			data_in <= $random;
			end

			@(posedge clk);
			shift_rst <= 1'b1;
			fsm_rst <= 1'b1;

			repeat(5)@(posedge clk);

			@(posedge clk);
			fsm_rst <= 1'b0;
			shift_rst <= 1'b0;	

			repeat(1000) begin
			@(posedge clk);
			data_in <= $random;
			end

		end
	
	always@(posedge clk) begin
		if (shift_reg_counter != fsm_counter)
			err_flag <= 1;
	end

	initial begin 
		#12000;
		$finish;
	end


endmodule
