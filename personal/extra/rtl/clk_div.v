
module clk_div #(
    parameter integer div = 4
)(
    input wire clk,
    input wire rst,
    output reg clk_out,
    output reg tick
);

    localparam integer width = $clog2(div);
    localparam integer half = div / 2;

    reg [width-1:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count   <= 0;
            clk_out <= 0;
            tick    <= 0;
        end
        else begin
            tick <= 0;

            if (count == div - 1) begin
                count <= 0;
                tick  <= 1;
            end
            else begin
                count <= count + 1'b1;
            end

            if (count == half - 1 || count == div -1) begin
                clk_out <= ~clk_out;
            end
        end
    end

endmodule

