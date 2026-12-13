module fa (
    input wire a,b,
    input wire cin,
    output wire sum , cout
);

assign sum = a^b^cin;
assign cout = (a&b)|(cin&(a^b));

    

endmodule
