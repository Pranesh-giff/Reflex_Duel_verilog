module top #(
    parameter TICK_DIV    = 100_000,
    parameter DEB_MAX     = 1_000_000,
    parameter MIN_DELAY   = 2000,
    parameter REFRESH_DIV = 100_000
)(
    input clk, rst,
    input start_btn, btn1_raw, btn2_raw,
    input sw_show_best,
    output go_led, p1_led, p2_led, fs_led,
    output [6:0] seg,
    output [3:0] an
);
    wire tick_1ms, start_p, b1_p, b2_p, tie;
    wire [15:0] rnd, react_bcd, best_bcd;
    wire [13:0] reaction_ms, best_ms;
    wire [1:0]  state;

    tick_gen #(.DIV(TICK_DIV)) u_tick (.clk(clk), .rst(rst), .tick(tick_1ms));
    lfsr_random u_lfsr (.clk(clk), .rst(rst), .rnd(rnd));

    debouncer #(.DEB_MAX(DEB_MAX)) u_db_s (.clk(clk), .rst(rst), .noisy_in(start_btn), .clean(), .pulse(start_p));
    debouncer #(.DEB_MAX(DEB_MAX)) u_db_1 (.clk(clk), .rst(rst), .noisy_in(btn1_raw),  .clean(), .pulse(b1_p));
    debouncer #(.DEB_MAX(DEB_MAX)) u_db_2 (.clk(clk), .rst(rst), .noisy_in(btn2_raw),  .clean(), .pulse(b2_p));

    game_fsm #(.MIN_DELAY(MIN_DELAY)) u_fsm (
        .clk(clk), .rst(rst), .tick_1ms(tick_1ms),
        .start(start_p), .btn1(b1_p), .btn2(b2_p), .rnd(rnd),
        .go_led(go_led), .p1_win(p1_led), .p2_win(p2_led),
        .false_start(fs_led), .tie(tie),
        .reaction_ms(reaction_ms), .best_ms(best_ms), .state_out(state)
    );

    bin2bcd u_bcd_r (.bin(reaction_ms), .bcd(react_bcd));
    bin2bcd u_bcd_b (.bin(best_ms),     .bcd(best_bcd));

    wire [15:0] disp = fs_led ? 16'hFFFF : (sw_show_best ? best_bcd : react_bcd);

    seven_seg_driver #(.REFRESH_DIV(REFRESH_DIV)) u_seg (
        .clk(clk), .rst(rst), .value(disp), .seg(seg), .an(an)
    );
endmodule