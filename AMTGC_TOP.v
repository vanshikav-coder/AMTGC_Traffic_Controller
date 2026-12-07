module amtgc_top(
    input clk,
    input rst_n,
    input ped_req_a,
    input ped_req_b,
    input emergency_override,

    output ns_green_a,
    output ns_yellow_a,
    output ew_green_a,
    output ew_yellow_a,
    output all_red_a,
    output ped_walk_a,

    output ns_green_b,
    output ns_yellow_b,
    output ew_green_b,
    output ew_yellow_b,
    output all_red_b,
    output ped_walk_b
);
wire ped_request_a;
wire ped_request_b;
wire ped_grant_a;
wire ped_grant_b;
wire ped_done_a;
wire ped_done_b;
wire grant_done;
wire green_wave_enable;

assign grant_done = ped_done_a | ped_done_b;
assign green_wave_enable = ~ns_green_a;
ped_arbiter PED_CONTROL (
    .clk(clk),
    .rst_n(rst_n),
    .req_a(ped_request_a),
    .req_b(ped_request_b),
    .grant_done(grant_done),
    .grant_a(ped_grant_a),
    .grant_b(ped_grant_b)
);
junction_controller #(
    .GREEN_TIME(10),
    .YELLOW_TIME(3),
    .RED_TIME(2),
    .PED_TIME(5),
	 .WAIT_FOR_GREEN_WAVE(1)
) JUNCTION_A (
    .clk(clk),
    .rst_n(rst_n),
    .ped_req(ped_req_a),
    .ped_grant(ped_grant_a),
    .emergency_override(emergency_override),
	 .green_wave_enable(green_wave_enable),
    .ped_request(ped_request_a),
    .ped_done(ped_done_a),
    .ns_green(ns_green_a),
    .ns_yellow(ns_yellow_a),
    .ew_green(ew_green_a),
    .ew_yellow(ew_yellow_a),
    .all_red(all_red_a),
    .ped_walk(ped_walk_a)
);
junction_controller #(
    .GREEN_TIME(12),
    .YELLOW_TIME(3),
    .RED_TIME(2),
    .PED_TIME(5),
.WAIT_FOR_GREEN_WAVE(1)
) JUNCTION_B (
    .clk(clk),
    .rst_n(rst_n),
    .ped_req(ped_req_b),
    .ped_grant(ped_grant_b),
    .emergency_override(emergency_override),
	 .green_wave_enable(green_wave_enable),
    .ped_request(ped_request_b),
    .ped_done(ped_done_b),
    .ns_green(ns_green_b),
    .ns_yellow(ns_yellow_b),
    .ew_green(ew_green_b),
    .ew_yellow(ew_yellow_b),
    .all_red(all_red_b),
    .ped_walk(ped_walk_b)
);
endmodule