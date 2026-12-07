`timescale 1ns / 1ps

module AMTGC_TOP_TB;

    reg clk;
    reg rst_n;
    reg ped_req_a;
    reg ped_req_b;
    reg emergency_override;
	 wire ns_green_a;
    wire ns_yellow_a;
    wire ew_green_a;
    wire ew_yellow_a;
    wire all_red_a;
    wire ped_walk_a;

    wire ns_green_b;
    wire ns_yellow_b;
    wire ew_green_b;
    wire ew_yellow_b;
    wire all_red_b;
    wire ped_walk_b;
	 // DUT Instantiation
    amtgc_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .ped_req_a(ped_req_a),
        .ped_req_b(ped_req_b),
        .emergency_override(emergency_override),
 .ns_green_a(ns_green_a),
        .ns_yellow_a(ns_yellow_a),
        .ew_green_a(ew_green_a),
        .ew_yellow_a(ew_yellow_a),
        .all_red_a(all_red_a),
        .ped_walk_a(ped_walk_a),

        .ns_green_b(ns_green_b),
        .ns_yellow_b(ns_yellow_b),
        .ew_green_b(ew_green_b),
        .ew_yellow_b(ew_yellow_b),
        .all_red_b(all_red_b),
        .ped_walk_b(ped_walk_b)
    );
	 // Clock Generation
    always #5 clk = ~clk;

    // Test Stimulus
    initial begin

        clk = 0;
        rst_n = 0;
        ped_req_a = 0;
        ped_req_b = 0;
        emergency_override = 0;
		   // Reset
        #20;
        rst_n = 1;

        // Simultaneous pedestrian requests
        #100;
        ped_req_a = 1;
        ped_req_b = 1;

        #20;
        ped_req_a = 0;
        ped_req_b = 0;
// Emergency override
        #300;
        emergency_override = 1;

        #50;
        emergency_override = 0;

        // Continue simulation
        #500;
        $finish;

    end

endmodule