module game_fsm #(
    parameter MIN_DELAY  = 2000,
    parameter TIMEOUT_MS = 9999
)(
    input clk, rst, tick_1ms,
    input start, btn1, btn2,
    input [15:0] rnd,
    output reg go_led, p1_win, p2_win, false_start, tie,
    output reg [13:0] reaction_ms, best_ms,
    output [1:0] state_out
);
    localparam IDLE = 2'd0, WAIT = 2'd1, GO = 2'd2, DONE = 2'd3;
    reg [1:0]  state;
    reg [13:0] timer, delay_ms, react_cnt;
    assign state_out = state;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE; timer <= 0; delay_ms <= 0; react_cnt <= 0;
            reaction_ms <= 0; best_ms <= 14'd9999;
            {go_led, p1_win, p2_win, false_start, tie} <= 0;
        end else begin
            case (state)
                IDLE, DONE: if (start) begin
                    {go_led, p1_win, p2_win, false_start, tie} <= 0;
                    reaction_ms <= 0;
                    timer       <= 0;
                    delay_ms    <= MIN_DELAY + rnd[11:0];
                    state       <= WAIT;
                end

                WAIT: begin
                    if (btn1 | btn2) begin
                        false_start <= 1;
                        tie         <= btn1 & btn2;
                        p1_win      <= btn2 & ~btn1;
                        p2_win      <= btn1 & ~btn2;
                        state       <= DONE;
                    end else begin
                        if (tick_1ms) timer <= timer + 1;
                        if (timer >= delay_ms) begin
                            go_led <= 1; react_cnt <= 0; state <= GO;
                        end
                    end
                end

                GO: begin
                    if (btn1 | btn2) begin
                        go_led      <= 0;
                        reaction_ms <= react_cnt;
                        tie         <= btn1 & btn2;
                        p1_win      <= btn1 & ~btn2;
                        p2_win      <= btn2 & ~btn1;
                        if (~(btn1 & btn2) && react_cnt < best_ms)
                            best_ms <= react_cnt;
                        state <= DONE;
                    end else if (tick_1ms) begin
                        if (react_cnt >= TIMEOUT_MS) begin
                            go_led <= 0; reaction_ms <= TIMEOUT_MS; state <= DONE;
                        end else
                            react_cnt <= react_cnt + 1;
                    end
                end
            endcase
        end
    end
endmodule