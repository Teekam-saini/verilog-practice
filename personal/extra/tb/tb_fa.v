`timescale 1ns/1ps

module tb_fa;

    reg a, b, cin;
    wire sum, cout;

    fa dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $dumpfile("sim/fa.vcd");
        $dumpvars(0, tb_fa);
        $monitor("a=%b b=%b cin=%b | sum=%b cout=%b",
                  a, b, cin, sum, cout);
    end

    initial begin
        a = 0; b = 0; cin = 0; #5;
        a = 0; b = 0; cin = 1; #5;
        a = 0; b = 1; cin = 0; #5;
        a = 0; b = 1; cin = 1; #5;
        a = 1; b = 0; cin = 0; #5;
        a = 1; b = 0; cin = 1; #5;
        a = 1; b = 1; cin = 0; #5;
        a = 1; b = 1; cin = 1; #5;

        $finish;
    end

endmodule
