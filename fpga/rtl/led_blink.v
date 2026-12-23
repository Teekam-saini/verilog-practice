module led_blink #(
    parameter width = 25
) (
    input  wire clk,
    output wire [5:0] leds
);

    reg [width-1:0] cnt = 0;

    always @(posedge clk)
        cnt <= cnt + 1;

    assign leds = ~cnt[width-1:width-6];

endmodule
