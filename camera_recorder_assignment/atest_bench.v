
module test_bench();

	parameter IDLE = 3'b000; 
	parameter PLAY = 3'b001; 
	parameter STOP = 3'b010; 
	parameter FAST_FORWARD = 3'b011; 
	parameter REWIND = 3'b100; 
	parameter RECORD = 3'b101; 
	parameter PAUSE = 3'b110; 

	reg clk;
	reg rst;
	reg [2:0] command;
	reg playback;
	reg [1:0] scroll;
	reg [3:0] camera_state;

	reg [2:0] command_delay1;
	reg [2:0] command_delay2;
	reg [2:0] last_valid_state;
	reg [2:0] pcommand_delay2;

	reg expected_playback;
	reg [1:0] expected_scroll;
	reg [3:0] expected_camera_state;

	reg has_footage;
	reg is_paused;

	camera_recorder_fsm my_fsm(
		.clk(clk),
		.rst(rst),
		.command(command),
		.playback(playback),
		.scroll(scroll),
		.camera_state(camera_state)
	);

	initial begin
		clk <= 0;
		rst <= 0;
		command <= 0;
	end

	always begin
		#5;
		clk = ~clk;
	end

	initial begin
		repeat(1)@(posedge clk);
		rst <= 1;
		repeat(2)@(posedge clk);
		rst <= 0;
	end

	// This block is used to drive the command, and delay the command signal
	// Since our outputs are delayed by 2 clocks we need to keep track of the signal 2 clocks ago. 
	always@(posedge clk) begin
		if(rst) begin
			command <= 0;
			command_delay1 <= 0;
			command_delay2 <= 0;
			last_valid_state <= 0;
		end
		else begin
			command <= $random;
			command_delay1 <= command;
			command_delay2 <= command_delay1;
		end
	end

	always@(command_delay1) begin
		if (rst) last_valid_state <= 0;
		else if (command_delay2 == PLAY || command_delay2 == RECORD || command_delay2 == FAST_FORWARD || command_delay2 == REWIND || command_delay2 == IDLE)
			last_valid_state <= command_delay2;
		else if (command_delay2 == STOP)
			last_valid_state <= IDLE;
	end

	always@(*) begin
		if (rst || (command == PLAY && is_paused == 1)) begin
			repeat(2)@(posedge clk);
			is_paused <= 0;
			command_delay2 <= pcommand_delay2;
		end
		else begin
			if (command_delay2 == PAUSE && last_valid_state != IDLE)
				is_paused <= 1;
		end
	end

	always@(command_delay1) begin
		if(rst) pcommand_delay2 <= 0;
		else begin
			if(command_delay1 == PAUSE && command_delay2 != PAUSE && !is_paused && command_delay2 != STOP) begin
				pcommand_delay2 <= command_delay2;
			end
		end
	end

	always@(posedge clk) begin
		if (rst)
			has_footage <= 0;
		else
			if(command_delay2 == RECORD)
			has_footage <= 1;
	end


	// Checker for outputs
	// We use the output state and check the outputs against their expected values.
	// The expected values are taken from the camera recorder FSM module
	// We need to check if those are the values we get and each 
	// bit of the comparrison_arr will highlight a specific check to see if that check passed.

	always@(command_delay2) begin
		case(command_delay2)
			IDLE: begin
				if(last_valid_state == PLAY && !is_paused) begin
					expected_playback <= 1;
					expected_scroll <= 0;
				end
				else if (last_valid_state == FAST_FORWARD && !is_paused) begin
					expected_playback <= 1;
					expected_scroll <= 2'b11;
				end
				else if (last_valid_state == REWIND && !is_paused) begin
					expected_playback <= 1;
					expected_scroll <= 2'b01;
				end
				else begin
				expected_playback <= 0;
				expected_scroll <= 0;
				end
			end

			STOP: begin
				expected_playback <= 0;
				expected_scroll <= 0;
			end

			RECORD: begin
					expected_playback <= 0;
					expected_scroll <= 0;
			end

			PLAY: begin
				if(has_footage && !is_paused) begin
					expected_playback <= 1;
					expected_scroll <= 2'b00;
				end
				else begin
					expected_playback <= 0;
					expected_scroll <= 0;
				end
			end

			FAST_FORWARD: begin
				if(has_footage && !is_paused) begin
					expected_playback <= 1;
					expected_scroll <= 2'b11;
				end
				else begin
					expected_playback <= 0;
					expected_scroll <= 0;
				end
			end

			REWIND: begin
				if(has_footage && !is_paused) begin
					expected_playback <= 1;
					expected_scroll <= 2'b01;
				end
				else begin
					expected_playback <= 0;
					expected_scroll <= 0;
				end
			end
			
			PAUSE: begin
				if(last_valid_state == IDLE) begin
					expected_playback <= expected_playback;
					expected_scroll <= expected_scroll;
				end
				else begin
					expected_playback <= 0;
					expected_scroll <= 0;
				end
			end

			default: begin
				expected_playback <= expected_playback;
				expected_scroll <= expected_scroll;
			end

		endcase
	end

	always@(command_delay2) begin
		#1;
		if (playback != expected_playback) begin
			$display("Playback check failed at time %t expected %b, got %b", $time, expected_playback, playback);
		end
		else begin
			$display("Playback check passed");
		end	
		if (scroll != expected_scroll) begin
			$display("Scroll check failed at time %t expected %b, got %b", $time, expected_scroll, scroll);
		end
		else begin
			$display("Scroll check passed");
		end
	end

	initial begin
		#1500;
		$finish;
	end
endmodule
