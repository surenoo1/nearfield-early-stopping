// Table-free near-field codeword generator (adders and shifts only).
// phase(n) = ka*(n-N/2)*2^SA - kc*(n-N/2)^2  (mod 2^W), rounded to B bits.
// One accumulator pair per codeword; P=8 lanes expand base + p*slope - p^2*kc.
module nf_cwgen #(parameter LN=9, W=2*LN+2, SA=LN-1, B=3, KA=LN+3, KC=LN+3)(
  input clk, input rst, input start,
  input signed [KA-1:0] ka, input signed [KC-1:0] kc,
  output reg valid, output reg last, output reg [8*B-1:0] ph);
  localparam TW=LN-3;
  reg [W-1:0] base, slope, k1, d2;
  reg [W-1:0] q2,q3,q5,q6,q7;           // p^2*kc for p=2,3,5,6,7 (registered)
  reg run; reg [TW-1:0] t;
  wire [W-1:0] a = {{(W-KA){ka[KA-1]}},ka} << SA;
  wire [W-1:0] c = {{(W-KC){kc[KC-1]}},kc};
  // stage 0: accumulators
  always @(posedge clk) begin
    if (rst) begin run<=0; t<=0; end
    else if (start) begin
      run<=1; t<=0; k1<=c; d2<=c<<4;
      base  <= (~(a<<(LN-1)))+1'b1 - (c<<(2*LN-2));
      slope <= a + (c<<LN);
    end else if (run) begin
      base  <= base + (slope<<3) - (k1<<6);
      slope <= slope - d2;
      t <= t+1'b1; if (&t) run<=0;
    end
  end
  // stage 1: lane multiples of the slope and the curvature
  reg v1,l1; reg [W-1:0] b1,s1,s3,s5,s7,m3;
  always @(posedge clk) begin
    v1<=run & ~rst; l1<=&t; b1<=base; s1<=slope;
    s3<=slope+(slope<<1); s5<=slope+(slope<<2); s7<=(slope<<3)-slope;
    if (start) begin
      q2<=c<<2; q3<=(c<<3)+c; q6<=(c<<5)+(c<<2); q5<=(c<<4)+(c<<3)+c; q7<=(c<<5)+(c<<4)+c;
    end
  end
  // stage 2: lane sums
  reg v2,l2; reg [W-1:0] f0,f1,f2,f3,f4,f5,f6,f7;
  localparam [W-1:0] H = 1<<(W-B-1);
  always @(posedge clk) begin
    v2<=v1 & ~rst; l2<=l1;
    f0<=b1+H;              f1<=b1+s1-k1+H;        f2<=b1+(s1<<1)-q2+H;
    f3<=b1+s3-q3+H;        f4<=b1+(s1<<2)-(k1<<4)+H; f5<=b1+s5-q5+H;
    f6<=b1+(s3<<1)-q6+H;   f7<=b1+s7-q7+H;
  end
  always @(posedge clk) begin
    valid<=v2 & ~rst; last<=l2 & v2;
    ph<={f7[W-1-:B],f6[W-1-:B],f5[W-1-:B],f4[W-1-:B],f3[W-1-:B],f2[W-1-:B],f1[W-1-:B],f0[W-1-:B]};
  end
endmodule
