module tick_gen #(parameter DIV = 100_000)
(
    input clk, rst,
    output reg tick
);
    reg [31:0] cnt;
    always @(posedge clk or posedge rst) begin
        if (rst) begin cnt <= 0; tick <= 0; end
        else if (cnt == DIV - 1) begin cnt <= 0; tick <= 1; end
        else begin cnt <= cnt + 1; tick <= 0; end
    end
endmodule