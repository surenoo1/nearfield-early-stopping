// Baseline: phase = n*(ka*2^SA - kc*n), two multipliers per lane, 8 lanes.
module nf_cwmul2 #(parameter LN=9, W=2*LN+2, SA=LN-1, B=3, KA=LN+3, KC=LN+3)(
  input clk, input rst, input start, input signed [KA-1:0] ka, input signed [KC-1:0] kc,
  output reg valid, output reg last, output [8*B-1:0] ph);
  reg run; reg [LN-4:0] t; reg signed [KA-1:0] a; reg signed [KC-1:0] c; reg [3:0] v,l;
  always @(posedge clk) begin
    if (rst) begin run<=0; t<=0; v<=0; l<=0; end
    else begin
      if (start) begin run<=1; t<=0; a<=ka; c<=kc; end else if (run) begin t<=t+1'b1; if (&t) run<=0; end
      v<={v[2:0],run}; l<={l[2:0],run&(&t)};
    end
    valid<=v[3]&~rst; last<=l[3];
  end
  localparam [W-1:0] H=1<<(W-B-1);
  genvar p; generate for (p=0;p<8;p=p+1) begin: g
    wire [2:0] pi=p; reg signed [LN-1:0] n,n1,n2; reg signed [LN+KC-1:0] cn; reg signed [W+1:0] s; reg signed [W+LN+1:0] m; reg [W-1:0] f;
    wire signed [W+1:0] ax=a;
    always @(posedge clk) begin
      n<={~t[LN-4],t[LN-5:0],pi}; cn<=c*n; n1<=n; s<=(ax<<<SA)-cn; n2<=n1; m<=s*n2; f<=m[W-1:0]+H;
    end
    assign ph[p*B+:B]=f[W-1-:B];
  end endgenerate
endmodule
