module debouncer #(parameter DEB_MAX = 1_000_000)   // 10 ms @ 100 MHz
(
    input  clk, rst, noisy_in,
    output reg clean,
    output     pulse
);
    reg s0, s1, clean_d;
    reg [31:0] cnt;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            s0 <= 0; s1 <= 0; clean <= 0; clean_d <= 0; cnt <= 0;
        end else begin
            s0 <= noisy_in;
            s1 <= s0;
            clean_d <= clean;
            if (s1 == clean)
                cnt <= 0;
            else if (cnt == DEB_MAX - 1) begin
                clean <= s1;
                cnt   <= 0;
            end else
                cnt <= cnt + 1;
        end
    end

    assign pulse = clean & ~clean_d;
endmodule