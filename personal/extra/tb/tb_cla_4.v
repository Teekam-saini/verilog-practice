`timescale 1ns/1ps

module tb_cla_4;

    // ==============================
    // DUT signals
    // ==============================
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum;
    wire       cout, p_grp, g_grp;

    cla_4 dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout),
        .p_grp(p_grp),
        .g_grp(g_grp)
    );

    // ==============================
    // Counters and exhaustive-test variables
    // ==============================
    integer pass_count;
    integer fail_count;
    integer total_fail;
    integer ia, ib, ic;
    reg [4:0] exp_full;

    // ==============================
    // Waveform (independent block, safe to keep separate)
    // ==============================
    initial begin
        $dumpfile("sim/cla_4.vcd");
        $dumpvars(0, tb_cla_4);
    end

    // ==============================
    // Directed check task
    // ==============================
    task check;
        input [8*30-1:0] test_name;
        input            test_cin;
        input [3:0]      test_a, test_b;
        input [3:0]      exp_sum;
        input            test_cout;
        input            test_pgrp, test_ggrp;
        begin
            a   = test_a;
            b   = test_b;
            cin = test_cin;
            #1;

            if ({cout, sum, p_grp, g_grp} === {test_cout, exp_sum, test_pgrp, test_ggrp}) begin
                pass_count = pass_count + 1;
                $display("PASS: %0s | cin=%b a=%h b=%h | sum=%h cout=%b p_grp=%b g_grp=%b",
                         test_name, cin, a, b, sum, cout, p_grp, g_grp);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL: %0s | cin=%b a=%h b=%h", test_name, cin, a, b);
                $display("  Expected: sum=%h cout=%b p_grp=%b g_grp=%b",
                         exp_sum, test_cout, test_pgrp, test_ggrp);
                $display("  Actual:   sum=%h cout=%b p_grp=%b g_grp=%b",
                         sum, cout, p_grp, g_grp);
            end
        end
    endtask

    // ==============================
    // Single sequential test flow
    // ==============================
    initial begin
        pass_count = 0;
        fail_count = 0;
        total_fail = 0;

        $display("CLA directed tests");
        $display("------------------------");

        check("zero addition",             1'b0, 4'h0, 4'h0, 4'h0, 1'b0, 1'b0, 1'b0);
        check("simple addition",           1'b0, 4'h3, 4'h5, 4'h8, 1'b0, 1'b0, 1'b0);
        check("addition with cin",         1'b1, 4'h3, 4'h4, 4'h8, 1'b0, 1'b0, 1'b0);
        check("maximum addition",          1'b0, 4'hF, 4'hF, 4'hE, 1'b1, 1'b0, 1'b1);
        check("maximum addition with cin", 1'b1, 4'hF, 4'hF, 4'hF, 1'b1, 1'b0, 1'b1);
        check("carry generation",          1'b0, 4'hF, 4'h1, 4'h0, 1'b1, 1'b0, 1'b1);
        check("carry propagation",         1'b1, 4'h7, 4'h0, 4'h8, 1'b0, 1'b0, 1'b0);
        check("alternating bits",          1'b0, 4'hA, 4'h5, 4'hF, 1'b0, 1'b1, 1'b0);
        check("all ones + cin",            1'b1, 4'hF, 4'h0, 4'h0, 1'b1, 1'b1, 1'b0);

        $display("");
        $display("Directed: %0d passed, %0d failed", pass_count, fail_count);
        $display("");

        // ---- exhaustive: all 512 combinations ----
        $display("CLA exhaustive test");
        $display("------------------------");

        for (ia = 0; ia < 16; ia = ia + 1)
            for (ib = 0; ib < 16; ib = ib + 1)
                for (ic = 0; ic < 2; ic = ic + 1) begin
                    a   = ia;
                    b   = ib;
                    cin = ic;
                    #1;
                    exp_full = a + b + cin;
                    if (({cout, sum} !== exp_full) ||
                        (cout !== (g_grp | (p_grp & cin)))) begin
                        total_fail = total_fail + 1;
                        $display("FAIL a=%h b=%h cin=%b -> {cout,sum}=%b%h (exp %h)",
                                 a, b, cin, cout, sum, exp_full);
                    end
                end

        $display("EXHAUSTIVE: %0d failures out of 512", total_fail);

        $display("");
        $display("==============================");
        if (fail_count == 0 && total_fail == 0)
            $display("ALL TESTS PASSED");
        else
            $display("FAILURE DETECTED");
        $display("==============================");

        $finish;
    end

endmodule