`timescale 1ns/1ps
module tb_top;
    reg clk = 0, rst = 1, start = 0, b1 = 0, b2 = 0, sw = 0;
    wire go, p1, p2, fs;
    wire [6:0] seg; wire [3:0] an;

    top #(.TICK_DIV(10), .DEB_MAX(3), .MIN_DELAY(20), .REFRESH_DIV(50)) dut (
        .clk(clk), .rst(rst), .start_btn(start), .btn1_raw(b1), .btn2_raw(b2),
        .sw_show_best(sw), .go_led(go), .p1_led(p1), .p2_led(p2), .fs_led(fs),
        .seg(seg), .an(an));

    always #5 clk = ~clk;

    integer errors = 0, tests = 0, prev_best;

    task check(input cond, input [8*44-1:0] msg);
        begin
            tests = tests + 1;
            if (cond) $display("  [PASS] %0s", msg);
            else begin $display("  [FAIL] %0s", msg); errors = errors + 1; end
        end
    endtask

    task press(input s, input x1, input x2);
        begin
            @(negedge clk); start = s; b1 = x1; b2 = x2;
            repeat (15) @(negedge clk);
            start = 0; b1 = 0; b2 = 0;
            repeat (15) @(negedge clk);
        end
    endtask

    task wait_go; integer n;
        begin
            n = 0;
            while (!go && n < 500000) begin @(negedge clk); n = n + 1; end
            check(go, "GO LED turned on after random delay");
        end
    endtask

    task wait_ms(input integer ms); begin repeat (ms * 10) @(negedge clk); end endtask

    initial begin
        $dumpfile("dump.vcd"); $dumpvars(0, tb_top);
        repeat (5) @(negedge clk); rst = 0; repeat (5) @(negedge clk);

        $display("TEST 1: Player 1 wins (~25 ms reaction)");
        press(1,0,0); wait_go; wait_ms(25); press(0,1,0);
        check(p1 && !p2 && !fs && !go, "P1 declared winner");
        check(dut.reaction_ms >= 24 && dut.reaction_ms <= 27, "reaction time ~25 ms");
        check(dut.best_ms == dut.reaction_ms, "first result stored as best");

        $display("TEST 2: Player 2 wins with faster time -> new best");
        prev_best = dut.best_ms;
        press(1,0,0); wait_go; wait_ms(10); press(0,0,1);
        check(p2 && !p1 && !fs, "P2 declared winner");
        check(dut.reaction_ms >= 9 && dut.reaction_ms <= 12, "reaction time ~10 ms");
        check(dut.best_ms < prev_best && dut.best_ms == dut.reaction_ms, "best score updated");

        $display("TEST 3: Slower result does not overwrite best");
        prev_best = dut.best_ms;
        press(1,0,0); wait_go; wait_ms(40); press(0,1,0);
        check(p1 && dut.best_ms == prev_best, "best score unchanged");

        $display("TEST 4: Player 1 false start -> P2 wins");
        press(1,0,0); wait_ms(3);
        check(!go, "GO LED still off during wait");
        press(0,1,0);
        check(fs && p2 && !p1 && !go, "false start penalised, P2 wins");
        check(dut.best_ms == prev_best, "false start does not touch best");

        $display("TEST 5: Player 2 false start -> P1 wins");
        press(1,0,0); wait_ms(3); press(0,0,1);
        check(fs && p1 && !p2, "false start penalised, P1 wins");

        $display("TEST 6: Simultaneous press -> tie");
        press(1,0,0); wait_go; wait_ms(8); press(0,1,1);
        check(dut.u_fsm.tie && !p1 && !p2, "tie detected, no winner");

        $display("TEST 7: Display shows best score / FFFF");
        sw = 1; repeat (300) @(negedge clk);
        check(dut.disp == dut.best_bcd, "display mux selects best score");
        press(1,0,0); wait_ms(3); press(0,1,0);
        check(dut.disp == 16'hFFFF, "display shows FFFF on false start");

        $display("\n=== %0d checks, %0d failed ===", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("SOME TESTS FAILED");
        $finish;
    end
endmodule