
`timescale 1ns/1ps

module tb_debouncer;

    parameter limit = 5;

    // DUT signals
    reg clk, rst, btn_raw;
    wire btn_out, press_pulse;

    // DUT
    debouncer #(
        .limit(limit)
    ) dut (
        .clk(clk),
        .rst(rst),
        .btn_raw(btn_raw),
        .btn_out(btn_out),
        .press_pulse(press_pulse)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test counters
    integer pass_count;
    integer fail_count;

    // Waveform
    initial begin
        $dumpfile("sim/debouncer.vcd");
        $dumpvars(0, tb_debouncer);
    end

    // Check task
    task check;
        input expected_btn_out;
        input expected_pulse;
        input [8*30-1:0] test_name;

        begin
            #1;

            if ((btn_out === expected_btn_out) &&
                (press_pulse === expected_pulse)) begin

                pass_count = pass_count + 1;
                $display("PASS: %0s | btn_out=%b | pulse=%b",
                         test_name, btn_out, press_pulse);
            end
            else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | Expected=%b,%b | Got=%b,%b",
                         test_name, expected_btn_out, expected_pulse,
                         btn_out, press_pulse);
            end
        end
    endtask

    // Test cases
    initial begin

        pass_count = 0;
        fail_count = 0;

        // TC1: Reset
        rst = 1;
        btn_raw = 1;

        #20;
        rst = 0;

        repeat (1) @(posedge clk);
        check(1'b1, 1'b0, "TC1 Reset");

        // TC2: Valid button press
        btn_raw = 0;

        repeat (7) @(posedge clk);
        check(1'b0, 1'b0, "TC2 Button pressed");

        // TC3: Press pulse
        @(posedge clk);
        check(1'b0, 1'b1, "TC3 Press pulse");

        // TC4: Pulse clears and button held
        @(posedge clk);
        check(1'b0, 1'b0, "TC4 Pulse cleared");

        repeat (10) @(posedge clk);
        check(1'b0, 1'b0, "TC4 Button held");

        // TC5: Button released
        btn_raw = 1;
        repeat (8) @(posedge clk);
        check(1'b1, 1'b0, "TC5 Button released");

        // TC6: Short LOW bounce
        btn_raw = 0;
        repeat (2) @(posedge clk);

        btn_raw = 1;
        repeat (8) @(posedge clk);
        check(1'b1, 1'b0, "TC6 Bounce rejected");

        // TC7: Short HIGH bounce during release
        btn_raw = 0;
        repeat (8) @(posedge clk);
        check(1'b0, 1'b1, "TC7 New press pulse");

        @(posedge clk);
        check(1'b0, 1'b0, "TC7 Pulse cleared");

        btn_raw = 1;
        repeat (2) @(posedge clk);

        btn_raw = 0;
        repeat (8) @(posedge clk);
        check(1'b0, 1'b0, "TC7 Release bounce rejected");

        // TC8: Release and press again
        btn_raw = 1;
        repeat (8) @(posedge clk);
        check(1'b1, 1'b0, "TC8 Released");

        btn_raw = 0;
        repeat (7) @(posedge clk);
        check(1'b0, 1'b0, "TC8 Second press");

        @(posedge clk);
        check(1'b0, 1'b1, "TC8 Second pulse");

        @(posedge clk);
        check(1'b0, 1'b0, "TC8 Pulse cleared");

        // Summary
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

