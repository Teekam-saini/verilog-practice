module cla_16 (
    input wire [15:0] a , b,
    input wire cin,
    output wire cout,
    output wire [15:0] sum
);

wire [3:0] p,g;
wire [4:0] c;

assign c[0]= cin;
assign cout = c[4];

assign   c[1] = g[0]|p[0]&c[0];
assign c[2] = g[1]| p[1]&g[0] |p[1]&p[0]&c[0];
assign c[3] = g[2]| g[1]&p[2]| p[2]&p[1]&g[0]|p[2]&p[1]&p[0]&c[0];
assign c[4] = g[3]| p[3]&g[2] | p[3]&p[2]&g[1] | p[3]&p[2]&p[1]&g[0]|p[3]&p[2]&p[1]&p[0]&c[0];

genvar i;

generate
	for (i=0; i <4; i=i+1) begin : cla_loop
		cla_4 cla_inst (
			.a(a[(4*i+3):4*i]),
			.b(b[(4*i+3):4*i]),
			.cin(c[i]),
			.sum(sum[(4*i+3):4*i]),
			.cout(),
			.p_grp(p[i]),
			.g_grp(g[i])
		);
	end
endgenerate

endmodule
