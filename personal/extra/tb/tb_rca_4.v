
`timescale 1ns/1ps

module tb_rca_4;

    reg [3:0] a, b;
    reg cin;

    wire [3:0] sum;
    wire cout;

    rca_4 dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer i;
    reg [4:0] expected;
    integer errors;

    initial begin
        $dumpfile("sim/rca_4.vcd");
        $dumpvars(0, tb_rca_4);
    end

    initial begin
        errors = 0;

        for (i = 0; i < 512; i = i + 1) begin
            {a, b, cin} = i;
            #5;

            expected = {1'b0, a} + {1'b0, b} + cin;

            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL: A=%b B=%b Cin=%b Expected=%b Got=%b",
                         a, b, cin, expected, {cout, sum});
            end
        end

        $display("-----------------------------");
        $display("Total tests: 512");
        $display("Total errors: %0d", errors);

        if (errors == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $display("-----------------------------");

        $finish;
    end

endmodule
