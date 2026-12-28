function r = p8_mc4(p,nd,seed,mode)
% Paired Monte Carlo at one operating point; time for any F is beams + F*reports.
% r.X.(scheme): beams, reports, loss, pass for each drop. Schemes: p4 proposed (four
% reports), p3 three reports, nr p4 without re-ranking, gs genie stopping, tp / tf
% two-phase from the reported beams / the full region, h hierarchical, suffix t with
% our test. mode 'main' adds first-batch sizes m1_* and test levels, 'tune' only sizes,
% 'p4' only the proposed scheme.
if nargin<4, mode=''; end
c=p8_setup(p); r.p=p; r.M=c.M; r.e=zeros(nd,1); r.k1=zeros(nd,1);
q3=p; q3.nmax=3; q3.m2=64; qg=p; qg.gen=true; ms=[8 16 24 32 48 64]; ts=[2.5 3 4 5];
X=struct();
for t=1:nd
 p8_seed(seed,t); h=p8_channel(p); [sc,Eh,oS]=p8_score(h,c,p); hd=h(:,p.jd); E=mean(sum(abs(hd).^2,1));
 r.e(t)=10*log10(E)+p.Pt-Eh; y=struct();
 y.p4=p8_seq(h,p,c,sc,Eh,p.m1,true);
 if any(strcmp(mode,{'main','tune'}))
  for m=ms, y.(sprintf('m1_%d',m))=p8_seq(h,p,c,sc,Eh,m,true); end
 end
 if ~any(strcmp(mode,{'tune','p4'}))
  y.p3=p8_seq(h,q3,c,sc,Eh,p.m1,true); y.nr=p8_seq(h,p,c,sc,Eh,p.m1,false); y.gs=p8_seq(h,qg,c,sc,Eh,p.m1,true);
  y.tp=p8_twophase(h,p,c,oS,Eh,false,false); y.tf=p8_twophase(h,p,c,oS,Eh,false,true); y.tft=p8_twophase(h,p,c,oS,Eh,true,true);
  y.h=p8_hier(h,p,oS,Eh,false); y.ht=p8_hier(h,p,oS,Eh,true);
  % position of the first good codeword in the initial order (inf: none in 1000)
  [~,o]=sort(sc,'descend'); g=mean(abs(hd.'*c.W(:,o(1:min(1000,end)))).^2,1); i=find(-10*log10(g/E)<=p.tau,1); if isempty(i), i=inf; end, r.k1(t)=i;
 end
 if strcmp(mode,'main')
  for i=1:4, z=p; z.tau=ts(i); z3=q3; z3.tau=ts(i); n=sprintf('%d',10*ts(i));
   y.(['p4_' n])=p8_seq(h,z,c,sc,Eh,p.m1,true); y.(['p3_' n])=p8_seq(h,z3,c,sc,Eh,p.m1,true);
   y.(['tft_' n])=p8_twophase(h,z,c,oS,Eh,true,true); y.(['ht_' n])=p8_hier(h,z,oS,Eh,true); end
 end
 f=fieldnames(y); for i=1:numel(f), if t==1, X.(f{i})=zeros(nd,4); end, X.(f{i})(t,:)=y.(f{i}); end
end
r.X=X;
end
