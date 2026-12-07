module ped_arbiter (
    input clk,
    input rst_n,
    input req_a,
    input req_b,
    input grant_done,
    output reg grant_a,
    output reg grant_b
);
reg last_grant;

// Round-robin grant selection
always @(*) begin
    grant_a = 0;
    grant_b = 0;

    if (req_a && req_b) begin
        if (last_grant == 0)
            grant_b = 1;
        else
            grant_a = 1;
    end
	  else if (req_a)
        grant_a = 1;
    else if (req_b)
        grant_b = 1;
end

// Update priority after service completion
always @(posedge clk) begin
    if (!rst_n)
        last_grant <= 1;
    else if (grant_done && grant_a)
        last_grant <= 0;
    else if (grant_done && grant_b)
        last_grant <= 1;
end
endmodule
