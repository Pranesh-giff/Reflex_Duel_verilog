module seven_seg_driver #(parameter REFRESH_DIV = 100_000)
(
    input clk, rst,
    input [15:0] value,
    output reg [6:0] seg,
    output [3:0] an
);
    reg [31:0] cnt;
    reg [1:0]  sel;
    reg [3:0]  nib;

    always @(posedge clk or posedge rst) begin
        if (rst) begin cnt <= 0; sel <= 0; end
        else if (cnt == REFRESH_DIV - 1) begin cnt <= 0; sel <= sel + 1; end
        else cnt <= cnt + 1;
    end

    always @* case (sel)
        2'd0: nib = value[3:0];
        2'd1: nib = value[7:4];
        2'd2: nib = value[11:8];
        default: nib = value[15:12];
    endcase

    always @* case (nib)
        4'h0: seg = 7'b1000000;  4'h1: seg = 7'b1111001;
        4'h2: seg = 7'b0100100;  4'h3: seg = 7'b0110000;
        4'h4: seg = 7'b0011001;  4'h5: seg = 7'b0010010;
        4'h6: seg = 7'b0000010;  4'h7: seg = 7'b1111000;
        4'h8: seg = 7'b0000000;  4'h9: seg = 7'b0010000;
        4'hA: seg = 7'b0001000;  4'hB: seg = 7'b0000011;
        4'hC: seg = 7'b1000110;  4'hD: seg = 7'b0100001;
        4'hE: seg = 7'b0000110;  default: seg = 7'b0001110;
    endcase

    assign an = ~(4'b0001 << sel);
endmodule