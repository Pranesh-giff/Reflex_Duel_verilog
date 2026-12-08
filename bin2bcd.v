module bin2bcd (
    input  [13:0] bin,
    output reg [15:0] bcd
);
    integer i;
    reg [29:0] sh;
    always @* begin
        sh = 30'd0;
        sh[13:0] = bin;
        for (i = 0; i < 14; i = i + 1) begin
            if (sh[17:14] >= 5) sh[17:14] = sh[17:14] + 4'd3;
            if (sh[21:18] >= 5) sh[21:18] = sh[21:18] + 4'd3;
            if (sh[25:22] >= 5) sh[25:22] = sh[25:22] + 4'd3;
            if (sh[29:26] >= 5) sh[29:26] = sh[29:26] + 4'd3;
            sh = sh << 1;
        end
        bcd = sh[29:14];
    end
endmodule