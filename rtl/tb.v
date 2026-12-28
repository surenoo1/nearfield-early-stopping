module tb; reg clk=0; always #2 clk=~clk; reg rst=1,st=0; reg signed [11:0] a,c; wire v1,l1,v2,l2,v3,l3; wire [23:0] p1,p2,p3; integer fi,f1,f2,f3,x,y;
nf_cwgen g(clk,rst,st,a,c,v1,l1,p1); nf_cwmul2 m(clk,rst,st,a,c,v2,l2,p2); nf_ring r(clk,rst,st,a,c[7:3],v3,l3,p3);
always @(posedge clk) begin if(v1)$fwrite(f1,"%06x\n",p1); if(v2)$fwrite(f2,"%06x\n",p2); if(v3)$fwrite(f3,"%06x\n",p3); end
initial begin fi=$fopen("in.txt","r");f1=$fopen("o1","w");f2=$fopen("o2","w");f3=$fopen("o3","w"); repeat(4)@(negedge clk); rst=0;
while($fscanf(fi,"%d %d",x,y)==2) begin @(negedge clk);a=x;c=y;st=1;@(negedge clk);st=0;repeat(72)@(negedge clk);end $finish;end endmodule