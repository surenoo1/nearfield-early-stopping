import subprocess,random,math,cmath
LN=9;N=512;W=20
random.seed(1); S=17
rom=[]
for s in range(32):
  for t in range(64):
    w=0
    for p in range(8): n=8*t+p-256; w|=(int(math.floor(((s*8*n*n)%(1<<W))/2**(W-6)+.5))%64)<<(6*p)
    rom.append('%012x'%w)
open('ring.hex','w').write('\n'.join(rom))
v=[(random.randint(-1773,1773),8*random.randint(0,S-1)) for _ in range(300)]
open('in.txt','w').write(''.join('%d %d\n'%x for x in v))
tb='''module tb; reg clk=0; always #2 clk=~clk; reg rst=1,st=0; reg signed [11:0] a,c; wire v1,l1,v2,l2,v3,l3; wire [23:0] p1,p2,p3; integer fi,f1,f2,f3,x,y;
nf_cwgen g(clk,rst,st,a,c,v1,l1,p1); nf_cwmul2 m(clk,rst,st,a,c,v2,l2,p2); nf_ring r(clk,rst,st,a,c[7:3],v3,l3,p3);
always @(posedge clk) begin if(v1)$fwrite(f1,"%06x\\n",p1); if(v2)$fwrite(f2,"%06x\\n",p2); if(v3)$fwrite(f3,"%06x\\n",p3); end
initial begin fi=$fopen("in.txt","r");f1=$fopen("o1","w");f2=$fopen("o2","w");f3=$fopen("o3","w"); repeat(4)@(negedge clk); rst=0;
while($fscanf(fi,"%d %d",x,y)==2) begin @(negedge clk);a=x;c=y;st=1;@(negedge clk);st=0;repeat(72)@(negedge clk);end $finish;end endmodule'''
open('tb.v','w').write(tb)
subprocess.check_call('iverilog -g2005 -o tb.vvp tb.v nf_cwgen.v nf_cwmul2.v nf_ring.v && vvp -n tb.vvp >/dev/null',shell=True)
ls=[]
for fn in('o1','o2','o3'):
  o=[int(x,16) for x in open(fn)]; bad=0; i=0; worst=0;tot=0
  for a,c in v:
    z=0
    for t in range(64):
      for p in range(8):
        n=8*t+p-256; f=(a*n*256-c*n*n)%(1<<W); q=((f+(1<<16))%(1<<W))>>17; r=(o[i]>>(3*p))&7; bad+=q!=r; z+=cmath.exp(2j*math.pi*(r/8-f/2**W))
      i+=1
    tot+=-20*math.log10(abs(z)/512)
  print(fn,len(o),'phase mismatches',bad,'mean loss vs ideal phase %.3f dB'%(tot/300))
