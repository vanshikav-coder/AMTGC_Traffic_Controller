module junction_controller #(
    parameter COUNTER_WIDTH = 8,
    parameter GREEN_TIME = 10,
    parameter YELLOW_TIME = 3,
    parameter RED_TIME = 2,
    parameter PED_TIME = 5,
parameter WAIT_FOR_GREEN_WAVE = 0
)(
    input clk,
    input rst_n,
    input ped_req,
	 input ped_grant,
	 input emergency_override,
	 input green_wave_enable,
	 
	 output ped_request,
    output ped_done,
    output reg ns_green,
    output reg ns_yellow,
    output reg ew_green,
    output reg ew_yellow,
    output reg all_red,
    output reg ped_walk
);
localparam NS_GREEN  = 3'd0;
localparam NS_YELLOW = 3'd1;
localparam ALL_RED_1 = 3'd2;
localparam EW_GREEN  = 3'd3;
localparam EW_YELLOW = 3'd4;
localparam ALL_RED_2 = 3'd5;
localparam PED_PHASE = 3'd6;
localparam EMERGENCY = 3'd7;
localparam WAIT_GREEN_STATE = 4'd8;
reg [3:0] state;
reg ped_pending;
assign ped_request = ped_pending;
assign ped_done = (state == PED_PHASE) && timer_done;
reg timer_start;
reg [COUNTER_WIDTH-1:0] timer_target;

wire timer_done;
// Reusable generic timer
generic_timer #(
    .COUNTER_WIDTH(COUNTER_WIDTH)
) TIMER (
    .clk(clk),
    .rst_n(rst_n),
    .start(timer_start),
    .count_target(timer_target),
    .done(timer_done)
);
// Timer target selection
always @(*) begin
    case (state)
        NS_GREEN:  timer_target = GREEN_TIME;
        NS_YELLOW: timer_target = YELLOW_TIME;
        ALL_RED_1: timer_target = RED_TIME;
        EW_GREEN:  timer_target = GREEN_TIME;
        EW_YELLOW: timer_target = YELLOW_TIME;
        ALL_RED_2: timer_target = RED_TIME;
        PED_PHASE: timer_target = PED_TIME;
        default:   timer_target = RED_TIME;
    endcase
end
// FSM operation
always @(posedge clk) begin
    if (!rst_n) begin
       state <= WAIT_FOR_GREEN_WAVE ? WAIT_GREEN_STATE : NS_GREEN;
        ped_pending <= 0;
        timer_start <= WAIT_FOR_GREEN_WAVE ? 0 : 1;
    end
    else begin
        timer_start <= 0;

        if (ped_req)
            ped_pending <= 1;
				if (emergency_override) begin
    state <= EMERGENCY;
    timer_start <= 0;
    ped_pending <= 0;
end
else begin

        case (state)

            NS_GREEN: begin
                if (timer_done) begin
                    state <= NS_YELLOW;
                    timer_start <= 1;
                end
            end
 NS_YELLOW: begin
                if (timer_done) begin
                    state <= ALL_RED_1;
                    timer_start <= 1;
                end
            end
				ALL_RED_1: begin
                if (timer_done) begin
                    if ((ped_pending || ped_req) && ped_grant) begin
                        state <= PED_PHASE;
                        ped_pending <= 0;
                    end
                    else begin
                        state <= EW_GREEN;
                    end
                    timer_start <= 1;
                end
            end
PED_PHASE: begin
                if (timer_done) begin
                    state <= EW_GREEN;
                    timer_start <= 1;
                end
            end

            EW_GREEN: begin
                if (timer_done) begin
                    state <= EW_YELLOW;
                    timer_start <= 1;
                end
            end
EW_YELLOW: begin
                if (timer_done) begin
                    state <= ALL_RED_2;
                    timer_start <= 1;
                end
            end
 ALL_RED_2: begin
                if (timer_done) begin
                    if ((ped_pending || ped_req) && ped_grant) begin
                        state <= PED_PHASE;
                        ped_pending <= 0;
                    end
                    else begin
                        state <= NS_GREEN;
                    end
                    timer_start <= 1;
                end
            end
				EMERGENCY: begin
    if (!emergency_override) begin
        state <= NS_GREEN;
        timer_start <= 1;
    end
    else begin
        state <= EMERGENCY;
        timer_start <= 0;
    end
end
WAIT_GREEN_STATE: begin
    if (green_wave_enable) begin
        state <= NS_GREEN;
        timer_start <= 1;
    end
    else begin
        state <= WAIT_GREEN_STATE;
        timer_start <= 0;
    end
end
                default: begin
                state <= NS_GREEN;
                timer_start <= 1;
                ped_pending <= 0;
            end

        endcase
		  end
    end
end
// Traffic signal outputs
always @(*) begin
    ns_green  = 0;
    ns_yellow = 0;
    ew_green  = 0;
    ew_yellow = 0;
    all_red   = 0;
    ped_walk  = 0;
case (state)
        NS_GREEN:  ns_green = 1;
        NS_YELLOW: ns_yellow = 1;
        ALL_RED_1: all_red = 1;
        EW_GREEN:  ew_green = 1;
        EW_YELLOW: ew_yellow = 1;
        ALL_RED_2: all_red = 1;
        PED_PHASE: begin
            all_red = 1;
            ped_walk = 1;
        end
        default: all_red = 1;
    endcase
	 if (emergency_override || state == EMERGENCY) begin
    ns_green = 0;
    ns_yellow = 0;
    ew_green = 0;
    ew_yellow = 0;
    all_red = 1;
    ped_walk = 0;
end
end

endmodule