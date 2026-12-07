module generic_timer_tb;

reg clk;
reg rst_n;
reg start;

wire done1;
wire done2;
wire done3;

always #5 clk = ~clk;
// Timer 1
generic_timer #(.COUNTER_WIDTH(4)) T1 (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .count_target(4'd3),
    .done(done1)
);
// Timer 2
generic_timer #(.COUNTER_WIDTH(5)) T2 (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .count_target(5'd5),
    .done(done2)
);
// Timer 3
generic_timer #(.COUNTER_WIDTH(6)) T3 (
    .clk(clk),
    .rst_n(rst_n),
    .start(start),
    .count_target(6'd7),
    .done(done3)
);
initial begin
    clk = 0;
    rst_n = 0;
    start = 0;

    #20 rst_n = 1;
    #10 start = 1;
    #10 start = 0;

    #100 $finish;
end

always @(posedge clk) begin
    if (done1) $display("Timer 1 DONE");
    if (done2) $display("Timer 2 DONE");
    if (done3) $display("Timer 3 DONE");
end

endmodule