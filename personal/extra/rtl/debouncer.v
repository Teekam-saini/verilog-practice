module debouncer #(
parameter limit = 5
)(
    input wire clk,
    input wire rst,
    input wire btn_raw,
    output reg btn_out , press_pulse
);
 localparam integer width = $clog2(limit);
   reg sync1,sync2;
   reg [width-1:0] count;
   reg btn_out_prev;
   always @(posedge clk or posedge rst) begin
       if (rst) begin
           sync1<=1'b1;
	   sync2<=1'b1;

       end else begin
	       sync1 <= btn_raw;
	       sync2 <= sync1;

       end
       end
       always@(posedge clk or posedge rst) begin
	       if(rst) begin 
		       count<=0;
		       btn_out<=1'b1;
	       end
	       else begin 
		       if(sync2==btn_out)begin
		       count<=0;
	       end
	       else if (count== limit-1) begin
		       count<=0;
		       btn_out<=sync2;
	       end
	       else begin
		       count<= count +1;
	       end
       end

   end
        always @(posedge clk or posedge rst) begin
            if (rst) begin
                btn_out_prev<=1'b1;
		press_pulse <=1'b0; 
            end else begin
               btn_out_prev <=btn_out;
	       press_pulse <= btn_out_prev && !btn_out;
            end
        end
         

endmodule
