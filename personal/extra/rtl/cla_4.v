module cla_4 (
    input wire [3:0] a,b,
    input wire cin,
    output reg [3:0] sum,
    output reg cout,p_grp,g_grp
);

reg [3:0] p,g;
reg [4:0] c;
integer i;



always @(*) begin
    c[0] = cin;
    for (i =0 ; i<4 ; i = i+1 ) begin
        g[i] = a[i] & b[i];
        p[i] = a[i] ^ b[i];    
    end

    c[1] = g[0]|p[0]&c[0];
    c[2] = g[1]| p[1]&g[0] |p[1]&p[0]&c[0];
    c[3] = g[2]| g[1]&p[2]| p[2]&p[1]&g[0]|p[2]&p[1]&p[0]&c[0];
    c[4] = g[3]| p[3]&g[2] | p[3]&p[2]&g[1] | p[3]&p[2]&p[1]&g[0]|p[3]&p[2]&p[1]&p[0]&c[0];

    for (i =0 ;i<4 ; i = i+1) begin
         sum[i] = p[i] ^ c[i];
    end

    p_grp = &p[3:0];
    g_grp = g[3] | p[3]&g[2] | p[3]&p[2]&g[1] | p[3]&p[2]&p[1]&g[0];

    cout = c[4];

    
end


    
endmodule