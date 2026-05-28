
typedef enum reg[2:0]{
	IDLE = 3'b000,
	PLAY,
	STOP,
	FAST_FORWARD,
	REWIND,
	RECORD,
	PAUSE
} commands;
// This is the enum that holds the 
// Operation codes for states and commands

module camera_recorder_fsm(
	input reg clk,
	input reg rst,
	input reg [2:0] command,
	output reg playback,
	output reg [1:0] scroll, // 00 – idle | 01 – Rewind | 11 – Fast Forward
	output reg [3:0] camera_state
);

	reg has_recorded = 0;

	reg [2:0] fsm_pstate; // Previous state
	reg [2:0] fsm_cstate; // Current state
	reg [2:0] fsm_nstate; // Next state

	// Block that handles FSMs reset
	always@(posedge clk) begin
		if(rst) begin
			fsm_cstate <= IDLE;
			has_recorded <= 0;
		end
		else
			fsm_cstate <= fsm_nstate;
	end

	// Handles the "has_recorded" register logic
	always@(posedge clk) begin
		if (rst)
			has_recorded = 0;
		else 
			if(fsm_cstate == RECORD)
				has_recorded = 1;
	end

	// Handles the "previous state" register logic
	always@(posedge clk) begin
		if (fsm_cstate == IDLE || fsm_cstate == PAUSE) fsm_pstate <= fsm_pstate;
		else fsm_pstate <= fsm_cstate;
	end

	// Block that handles FSM state transitions
	always@(*) begin
		case(fsm_cstate)
			IDLE: begin
				if (command == RECORD) begin  
					fsm_nstate = RECORD;
				end
				else if (command == PLAY && has_recorded == 1) begin
					fsm_nstate = PLAY;
				end
				else if (command == FAST_FORWARD && has_recorded == 1) begin
					fsm_nstate = FAST_FORWARD;
				end
				else if (command == REWIND && has_recorded == 1) begin
					fsm_nstate = REWIND;
				end
				else begin
					fsm_nstate = IDLE;
				end
			end

			RECORD: begin
				if (command == STOP) begin
					fsm_nstate = IDLE;
				end
				else if (command == PLAY) begin
					fsm_nstate = PLAY;
				end
				else if (command == FAST_FORWARD) begin
					fsm_nstate = FAST_FORWARD;
				end
				else if (command == REWIND) begin
					fsm_nstate = REWIND;
				end
				else if (command == PAUSE) begin
					fsm_nstate = PAUSE;
				end
				else begin
					fsm_nstate = RECORD;
				end
			end

			PLAY: begin	
				if (command == STOP) begin
					fsm_nstate = IDLE;
				end
				else if (command == RECORD) begin
					fsm_nstate = RECORD;
				end
				else if (command == FAST_FORWARD) begin
					fsm_nstate = FAST_FORWARD;
				end
				else if (command == REWIND) begin
					fsm_nstate = REWIND;	
				end
				else if (command == PAUSE) begin
					fsm_nstate = PAUSE;
				end
				else begin
					fsm_nstate = PLAY;
				end
			end

			FAST_FORWARD: begin
				if (command == STOP)
					fsm_nstate = IDLE;
				else if (command == RECORD)
					fsm_nstate = RECORD;
				else if (command == PLAY)
					fsm_nstate = PLAY;
				else if (command == REWIND)
					fsm_nstate = REWIND;
				else if (command == PAUSE) begin
					fsm_nstate = PAUSE;
				end
			end

			REWIND: begin
				if (command == STOP)
					fsm_nstate = IDLE;
				else if (command == RECORD)
					fsm_nstate = RECORD;
				else if (command == PLAY)
					fsm_nstate = PLAY;
				else if (command == FAST_FORWARD)
					fsm_nstate = FAST_FORWARD;
				else if (command == PAUSE) begin
					fsm_nstate = PAUSE;
				end
				else begin
					fsm_nstate = REWIND;
				end
			end
			PAUSE: begin
				if (command == PLAY) begin
					fsm_nstate = fsm_pstate;
				end
				else begin
					fsm_nstate = fsm_cstate;
				end
			end
			default: begin
				fsm_nstate = fsm_cstate; 
				// If we get an invalid operation code
				// we remain in the same state
			end
		endcase
	end

	// Ouput block for the FSM
	always @(posedge clk) begin
		if(rst) begin
			 playback <= '0;
			 scroll <= '0; 
			 camera_state <= '0;
		end
		else begin
			if (fsm_cstate == IDLE) begin
				playback <= '0;
				scroll <= '0; 
				camera_state[2:0] <= IDLE;
				camera_state[3] <= 0;
			end
					
			else if (fsm_cstate == RECORD) begin
				playback <= '0;
				scroll <= '0; 
				camera_state[2:0] <= RECORD;
				camera_state[3] <= 0;
			end

			else if (fsm_cstate == PLAY) begin
				playback <= 1;
				scroll <= '0; 
				camera_state[2:0] <= PLAY;
				camera_state[3] <= 0;
			end

			else if (fsm_cstate == FAST_FORWARD) begin
				playback <= 1;
				scroll <= 2'b11; 
				camera_state[2:0] <= FAST_FORWARD;
				camera_state[3] <= 0;
			end

			else if (fsm_cstate == REWIND) begin
				playback <= 1;
				scroll <= 2'b01; 
				camera_state[2:0] <= REWIND;
				camera_state[3] <= 0;
			end

			else if (fsm_cstate == PAUSE) begin
				playback <= '0;
				scroll <= '0; 
				camera_state[3] <= 1'b1;
			end
		end
	end
endmodule