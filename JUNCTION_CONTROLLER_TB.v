module junction_controller_tb;

reg clk;
reg rst_n;
reg ped_req;

wire ns_green;
wire ns_yellow;
wire ew_green;
wire ew_yellow;
wire all_red;
wire ped_walk;

junction_controller #(
    .COUNTER_WIDTH(8),
    .GREEN_TIME(10),
    .YELLOW_TIME(3),
    .RED_TIME(2),
    .PED_TIME(5)
) DUT (
 .clk(clk),
    .rst_n(rst_n),
    .ped_req(ped_req),
    .ns_green(ns_green),
    .ns_yellow(ns_yellow),
    .ew_green(ew_green),
    .ew_yellow(ew_yellow),
    .all_red(all_red),
    .ped_walk(ped_walk)
);

always #5 clk = ~clk;
initial begin
    clk = 0;
    rst_n = 0;
    ped_req = 0;

    #20 rst_n = 1;

    // Pedestrian request
    #100 ped_req = 1;
    #10 ped_req = 0;

    #300 $finish;
end

initial begin
    $monitor("Time=%0t | NS_G=%b NS_Y=%b ALL_RED=%b EW_G=%b EW_Y=%b PED=%b",
    $time, ns_green, ns_yellow, all_red, ew_green, ew_yellow, ped_walk);
end

endmodule