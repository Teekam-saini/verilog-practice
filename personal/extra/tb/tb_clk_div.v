
`timescale 1ns/1ps

module tb_clk_div;

    parameter integer DIV = 4;

    reg clk;
    reg rst;

    wire clk_out;
    wire tick;

    integer cycle;
    integer errors;
    integer expected_clk;
    integer expected_tick;

    // DUT
    clk_div #(
        .div(DIV)
    ) dut (
        .clk(clk),
        .rst(rst),
        .clk_out(clk_out),
        .tick(tick)
    );

    // Clock: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test
    initial begin
        rst = 1;
        errors = 0;

        $dumpfile("sim/clk_div.vcd");
        $dumpvars(0, tb_clk_div);

        // Check reset
        #1;
        if (clk_out !== 0 || tick !== 0) begin
            $display("FAIL: Reset check");
            errors = errors + 1;
        end

        // Release reset
        #11;
        rst = 0;

        // Test 16 clock cycles
        for (cycle = 1; cycle <= 16; cycle = cycle + 1) begin

            @(posedge clk);
            #1;

            expected_clk = (cycle / (DIV/2)) % 2;
            expected_tick = (cycle % DIV == 0);

            if (clk_out !== expected_clk ||
                tick !== expected_tick) begin

                $display("FAIL: Cycle=%0d | clk_out=%b (expected %b) | tick=%b (expected %b)",
                         cycle, clk_out, expected_clk,
                         tick, expected_tick);

                errors = errors + 1;
            end
            else begin
                $display("PASS: Cycle=%0d | clk_out=%b | tick=%b",
                         cycle, clk_out, tick);
            end
        end

        // Final result
        $display("--------------------------------");
        $display("Total errors: %0d", errors);

        if (errors == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $finish;
    end

endmodule

