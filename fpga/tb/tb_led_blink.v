`timescale 1ns/1ps

module tb_led_blink;

    parameter width = 8;

    // ==============================
    // DUT signals
    // ==============================

    reg clk;
    wire [5:0] leds;

    // ==============================
    // DUT
    // ==============================

    led_blink #(
        .width(width)
    ) dut (
        .clk(clk),
        .leds(leds)
    );

    // ==============================
    // Clock
    // ==============================

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ==============================
    // Reference model
    // ==============================

    reg [width-1:0] model_cnt = 0;

    always @(posedge clk)
        model_cnt <= model_cnt + 1;

    // ==============================
    // Test counters
    // ==============================

    integer pass_count;
    integer fail_count;
    integer wrap_count;

    // ==============================
    // Waveform
    // ==============================

    initial begin
        $dumpfile("sim/led_blink.vcd");
        $dumpvars(0, tb_led_blink);
    end

    // ==============================
    // Check task
    // ==============================

    task check;
        input [5:0] exp_val;
        input [8*30-1:0] test_name;

        begin
            if (leds === exp_val)
                pass_count = pass_count + 1;
            else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | t=%0t | Expected=%b | Got=%b",
                         test_name, $time, exp_val, leds);
            end
        end
    endtask

    // ==============================
    // Test cases
    // ==============================

    initial begin
        pass_count = 0;
        fail_count = 0;
        wrap_count = 0;

        // Test 1: power-up value, before the first clock edge
        #1;
        check(~model_cnt[width-1:width-6], "Power-up value");

        // Test 2: counting and wrapping over 3 full cycles of the counter
        repeat (3 * (1 << width)) begin
            @(posedge clk);
            #1;
            check(~model_cnt[width-1:width-6], "Counting");
            if (model_cnt == 0) wrap_count = wrap_count + 1;
        end

        // Test 3: the run must have been long enough to see wraps
        if (wrap_count >= 2) pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("FAIL: counter did not wrap twice");
        end

        $display("");
        $display("==============================");
        $display("       TEST SUMMARY");
        $display("==============================");
        $display("Passed : %0d", pass_count);
        $display("Failed : %0d", fail_count);
        $display("Total  : %0d", pass_count + fail_count);
        $display("==============================");

        $finish;
    end

endmodule
