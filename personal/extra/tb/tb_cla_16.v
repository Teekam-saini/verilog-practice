
`timescale 1ns/1ps

module tb_cla_16;

    // DUT signals
    reg  [15:0] a, b;
    reg         cin;

    wire [15:0] sum;
    wire        cout;

    cla_16 dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    // Verification variables
    integer pass_count;
    integer fail_count;
    integer i;

    reg [16:0] expected;

    // Waveform
    initial begin
        $dumpfile("sim/cla_16.vcd");
        $dumpvars(0, tb_cla_16);
    end

    // Check task
    task check;
        input [8*30-1:0] test_name;
        input test_cin;
        input [15:0] test_a, test_b;

        begin
            a = test_a;
            b = test_b;
            cin = test_cin;

            #5;

            expected = {1'b0, a} + {1'b0, b} + cin;

            if ({cout, sum} === expected) begin
                pass_count = pass_count + 1;

                $display(
                    "PASS: %0s | A=%h B=%h Cin=%b | Sum=%h Cout=%b",
                    test_name, a, b, cin, sum, cout
                );
            end
            else begin
                fail_count = fail_count + 1;

                $display(
                    "FAIL: %0s | A=%h B=%h Cin=%b",
                    test_name, a, b, cin
                );

                $display(
                    "Expected=%h Actual=%h",
                    expected, {cout, sum}
                );
            end
        end
    endtask

    // Main test sequence
    initial begin

        pass_count = 0;
        fail_count = 0;

        $display("================================");
        $display("       16-BIT CLA TESTBENCH");
        $display("================================");

        // Directed tests

        check("Zero addition",          0, 16'h0000, 16'h0000);
        check("Cin only",               1, 16'h0000, 16'h0000);
        check("Simple addition",        0, 16'h1234, 16'h4321);
        check("Maximum addition",       0, 16'hFFFF, 16'hFFFF);
        check("Maximum with cin",       1, 16'hFFFF, 16'hFFFF);
        check("Full carry generation",  0, 16'hFFFF, 16'h0001);
        check("Full carry propagation",1, 16'hFFFE, 16'h0001);
        check("Alternating bits",       0, 16'hAAAA, 16'h5555);
        check("Alternating with cin",   1, 16'hAAAA, 16'h5555);
        check("Lower block carry",      0, 16'h000F, 16'h0001);
        check("Second block carry",     0, 16'h00F0, 16'h0010);
        check("Third block carry",      0, 16'h0F00, 16'h0100);
        check("Fourth block carry",     0, 16'hF000, 16'h1000);
        check("Cross-block addition",   0, 16'h0FFF, 16'h0001);
        check("Mixed addition",         1, 16'h789A, 16'h8765);

        $display("");
        $display("Directed tests completed.");
        $display("");

        // Randomized verification

        $display("Starting 100,000 randomized tests...");

        for (i = 0; i < 100000; i = i + 1) begin

            a = $random;
            b = $random;
            cin = $random;

            #5;

            expected = {1'b0, a} + {1'b0, b} + cin;

            if ({cout, sum} !== expected) begin
                fail_count = fail_count + 1;

                $display(
                    "RANDOM FAIL: A=%h B=%h Cin=%b Expected=%h Got=%h",
                    a, b, cin, expected, {cout, sum}
                );
            end
            else begin
                pass_count = pass_count + 1;
            end

        end

        // Final report

        $display("");
        $display("================================");
        $display("       FINAL TEST REPORT");
        $display("================================");

        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: FAILURE DETECTED");

        $display("================================");

        $finish;

    end

endmodule

