// Baseline: ring table (curvature phases of S rings, 6 bits, symmetric half) in
// block RAM, plus an exact angle accumulator. No curvature refinement.
module nf_ring #(parameter LN=9, B=3, Q=6, RB=5)(
  input clk, input rst, input start, input signed [LN+2:0] ka, input [RB-1:0] ring,
  output reg valid, output reg last, output reg [8*B-1:0] ph);
  localparam WA=LN+3;            // angle phase in 2^-WA cycles
  (* ram_style="block" *) reg [8*Q-1:0] rom [0:(1<<(RB+LN-3))-1];
  initial $readmemh("ring.hex",rom);
  reg run,r1,l1; reg [LN-4:0] t; reg [RB-1:0] s; reg [WA-1:0] b,b1,k; reg [8*Q-1:0] c;
  always @(posedge clk) begin
    if (rst) begin run<=0; t<=0; end
    else if (start) begin run<=1; t<=0; s<=ring; k<=ka; b<=(~(ka<<<(LN-1)))+1'b1; end
    else if (run) begin b<=b+(k<<3); t<=t+1'b1; if (&t) run<=0; end
    c<=rom[{s,t}]; b1<=b; r1<=run&~rst; l1<=&t; valid<=r1; last<=l1&r1;
  end
  wire [WA-1:0] m[0:7];
  assign m[0]=0; assign m[1]=k; assign m[2]=k<<1; assign m[3]=k+(k<<1); assign m[4]=k<<2; assign m[5]=k+(k<<2); assign m[6]=(k<<2)+(k<<1); assign m[7]=(k<<3)-k;
  genvar p; generate for (p=0;p<8;p=p+1) begin: g
    wire [WA-1:0] f=b1+m[p]-{c[p*Q+:Q],{(WA-Q){1'b0}}}+(1<<(WA-B-1));
    always @(posedge clk) ph[p*B+:B]<=f[WA-1-:B];
  end endgenerate
endmodule
