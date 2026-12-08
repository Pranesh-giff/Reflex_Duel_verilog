module lfsr_random (
    input clk, rst,
    output reg [15:0] rnd
);
    wire fb = rnd[15] ^ rnd[14] ^ rnd[12] ^ rnd[3];
    always @(posedge clk or posedge rst) begin
        if (rst) rnd <= 16'hACE1;
        else     rnd <= {rnd[14:0], fb};
    end
endmodule
