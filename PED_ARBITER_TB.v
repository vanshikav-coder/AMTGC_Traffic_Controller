module ped_arbiter_tb;

reg clk;
reg rst_n;
reg req_a;
reg req_b;
reg grant_done;

wire grant_a;
wire grant_b;

ped_arbiter DUT (
    .clk(clk),
    .rst_n(rst_n),
    .req_a(req_a),
    .req_b(req_b),
    .grant_done(grant_done),
    .grant_a(grant_a),
    .grant_b(grant_b)
);
always #5 clk = ~clk;

initial begin
    clk = 0;
    rst_n = 0;
    req_a = 0;
    req_b = 0;
    grant_done = 0;

    #20 rst_n = 1;

    // Request A
    #10 req_a = 1;
    #20 grant_done = 1;
    #10 grant_done = 0;
    req_a = 0;
	 // Request B
    #10 req_b = 1;
    #20 grant_done = 1;
    #10 grant_done = 0;
    req_b = 0;

    // Simultaneous requests
    #10 req_a = 1;
    req_b = 1;

    #20 grant_done = 1;
    #10 grant_done = 0;

    #20 grant_done = 1;
    #10 grant_done = 0;

    #30 $finish;
end
initial begin
    $monitor("Time=%0t A_REQ=%b B_REQ=%b A_GRANT=%b B_GRANT=%b",
    $time, req_a, req_b, grant_a, grant_b);
end

endmodule
