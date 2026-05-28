typedef enum reg[2:0]{
	IDLE = 3'b000,
	STATE1,
	STATE2,
	STATE3,
	STATE4,
	STATE5,
	STATE6,
	STATE7
} state_e;

module finite_state_machine #(
	parameter CNTR_WIDTH = 8,
	parameter DATA_WIDTH = 7 
)(
	input clk,
	input rst,
	input in,
	output reg [CNTR_WIDTH-1:0] counter
);

	reg [2:0] fsm_cstate;
	reg [2:0] fsm_nstate;

	wire input_val;
	assign input_val = in;

	wire pattern_matches;
	assign pattern_matches = 0;

	parameter CAN_MATCH = 0;

	reg [DATA_WIDTH-1:0] count;
	reg can_match;

	always @(posedge clk) begin
		if (rst)
			fsm_cstate <= IDLE;
		else
			fsm_cstate <= fsm_nstate;
	end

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

	always @(*) begin
		
		fsm_nstate = fsm_cstate;	
		
		case (fsm_cstate) 
			IDLE: begin
				if (input_val)
					fsm_nstate = STATE1;
				else
					fsm_nstate = IDLE;
			end
			STATE1: begin
				if (input_val)
					fsm_nstate = STATE1;
				else
					fsm_nstate = STATE2;
			end
			STATE2: begin
				if (input_val)
					fsm_nstate = STATE1;
				else
					fsm_nstate = STATE3;
			end
			STATE3: begin
				if (input_val)
					fsm_nstate = STATE4;
				else
					fsm_nstate = IDLE;
			end
			STATE4: begin
				if (input_val)
					fsm_nstate = STATE5;
				else
					fsm_nstate = STATE2;
			end
			STATE5: begin
				if (input_val)
					fsm_nstate = STATE6;
				else
					fsm_nstate = STATE2;
			end
			STATE6: begin
				if (input_val)
					fsm_nstate = STATE2;
				else
					fsm_nstate = STATE7;
			end
			STATE7: begin
				if (input_val)
					fsm_nstate = STATE1;
				else
					fsm_nstate = IDLE;
			end
			default: begin
				fsm_nstate = IDLE;
			end
		endcase
	end

	always @(posedge clk) begin
			if (rst)
				counter <= {CNTR_WIDTH{1'b0}};
			else
				if (&counter) counter <= counter;
				else if (fsm_cstate == STATE7 && can_match == 1)
					counter <= counter + 1'b1;
	end

endmodule
