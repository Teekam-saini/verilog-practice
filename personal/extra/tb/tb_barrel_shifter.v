module tb_barrel_shifter;

    parameter width = 8;
    localparam shamt_width = (width>1 ? $clog2(width):1);

    // ==============================
    // DUT signals
    // ==============================
    localparam lsl = 3'b000;
    localparam lsr = 3'b001;
    localparam asr = 3'b010;
    localparam rol = 3'b011;
    localparam ror = 3'b100;

    reg [width-1:0] in;
    reg [shamt_width-1:0] shamt;
    reg [2:0] op;
    wire [width-1:0] out;

    // ==============================
    // DUT
    // ==============================

    barrel_shifter #(
        .width(width)
    ) dut (
        .in(in),
        .out(out),
        .shamt(shamt),
        .op(op)
    );

    // ==============================
    // Test counters
    // ==============================

    integer pass_count;
    integer fail_count;

    // ==============================
    // Waveform
    // ==============================

    initial begin
        $dumpfile("sim/barrel_shifter.vcd");
        $dumpvars(0, tb_barrel_shifter);
    end

    // ==============================
    // Check task
    // ==============================

    task check;
        input [8*30-1:0] test_name;
        input [2:0] test_op;
        input [shamt_width-1:0 ] test_shamt;
        input [width-1:0] test_in;
        input [width-1:0] exp_result;

        

        begin 
            op = test_op;
            shamt = test_shamt;
            in = test_in;


            #1;

            if (out === exp_result) begin
                pass_count = pass_count + 1;

                $display(
                    "PASS: %0s | op=%b | in=%b | shamt=%b | exp=%b | out=%b",
                    test_name, op, in,shamt,exp_result,out
                );
            end
            else begin
                fail_count = fail_count + 1;

                $display(
                    "FAIL: %0s | op=%b | in=%b | shamt=%b | Expected=%b | out=%b",
                    test_name, op, in,shamt,
                    exp_result, out
                );
            end
        end
    endtask

    // ==============================
    // Test cases
    // ==============================

    initial begin
        pass_count = 0;
        fail_count = 0;

        // Test cases here

        $display("barrel shifter tests");
        $display("---------------------");
        $display("test           |op       | in         | shamt     | exp          | out           |");

        check("lsl by 3",lsl,3,8'b11101100,8'b01100000);

        check("lsr by 3",lsr,3,8'b11101100,8'b00011101);

        check("asr negative by 2",asr,2,8'b11101100,8'b11111011);

        check("asr positive by 2",asr,2,8'b01110110,8'b00011101);
        
        check("rol by 3 ",rol , 3,8'b11101100,8'b01100111);

        check("ror by 3",ror,3,8'b11101100,8'b10011101);

        check("lsl by 0",lsl,0,8'b11101100,8'b11101100);

        check("lsr by 0",lsr,0,8'b11101100,8'b11101100);

        check("asr by 0",asr,0,8'b11101100,8'b11101100);

        check("rol by 0",rol,0,8'b11101100,8'b11101100);

        check("ror by 0",ror,0,8'b11101100,8'b11101100);

        

        // ==============================
        // TEST SUMMARY
        // ==============================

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