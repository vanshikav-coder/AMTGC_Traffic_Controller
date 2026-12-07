module generic_timer #(
    parameter COUNTER_WIDTH = 8
)(
    input clk,
    input rst_n,
    input start,
    input [COUNTER_WIDTH-1:0] count_target,
    output reg done
);
reg [COUNTER_WIDTH-1:0] counter;
reg active;

always @(posedge clk) begin
    if (!rst_n) begin
        counter <= 0;
        active  <= 0;
        done    <= 0;
    end
	  else begin
        done <= 0;

        if (start && !active) begin
            counter <= 0;

            if (count_target == 0)
                done <= 1;
            else
                active <= 1;
        end
		  else if (active) begin
            if (counter == count_target - 1'b1) begin
                counter <= 0;
                active <= 0;
                done <= 1;
            end
            else begin
                counter <= counter + 1'b1;
            end
        end
    end
end
endmodule