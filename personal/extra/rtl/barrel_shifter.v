module barrel_shifter #(
    parameter width = 8
) (
    input wire [width-1:0] in,
    input wire [((width > 1) ? $clog2(width) : 1)-1:0] shamt,
    input wire [2:0] op,
    output reg [width-1:0] out
);

    localparam lsl = 3'b000;
    localparam lsr = 3'b001;
    localparam asr = 3'b010;
    localparam rol = 3'b011;
    localparam ror = 3'b100;

    always @(*) begin
        out = {width{1'b0}};

        case (op)
            lsl: out = in << shamt;
            lsr: out = in >> shamt;
            asr: out = $signed(in) >>> shamt;

            rol: begin
                if (shamt == 0)
                    out = in;
                else
                    out = (in << shamt) |
                          (in >> (width - shamt));
            end

            ror: begin
                if (shamt == 0)
                    out = in;
                else
                    out = (in >> shamt) |
                          (in << (width - shamt));
            end

            default: out = {width{1'b0}};
        endcase
    end

endmodule 