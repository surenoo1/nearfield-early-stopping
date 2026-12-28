function [h,los] = p8_channel_umi(p)
% UMi street-canyon drop ('umi': LoS, 'nlos', 'mix': LoS probability) after 3GPP TR 38.901 v19.6.0 (Table 7.5-6 and the
% Release 19 near-field model, clause 7.6.13), reduced to the horizontal plane
% and one polarization; large-scale parameters are drawn independently.
fg=p.fc/1e9; M=20;
r=sqrt(p.rmin^2+rand*(p.rmax^2-p.rmin^2)); u=(2*rand-1)*p.umax; th=asind(u);
los=strcmp(p.ch,'umi')||(strcmp(p.ch,'mix')&&rand<min(1,18/r+exp(-r/36)*(1-18/r)));
y=((0:p.N-1).'-p.N/2)*p.d;
f=p.f;
sph=@(d,s) exp(-2i*pi/3e8*(sqrt(d.^2+y.^2-2*d.*y.*s)-d)*f);
if los
 Nc=12; rt=3; cA=3; KdB=9+5*randn; K=10^(KdB/10); C=1.146*(1.1035-0.028*KdB-0.002*KdB^2+0.0001*KdB^3);
 DS=10^(-0.18*log10(1+fg)-7.28+0.39*randn);
 ASD=min(104,10^(-0.05*log10(1+fg)+1.21+(0.08*log10(1+fg)+0.29)*randn));
 PL=32.4+21*log10(r)+20*log10(fg)+4*randn;
else
 Nc=19; rt=2.1; cA=10; K=0; C=1.273;
 DS=10^(-0.22*log10(1+fg)-6.87+(0.19*log10(1+fg)+0.22)*randn);
 ASD=min(104,10^(-0.24*log10(1+fg)+1.54+(0.10*log10(1+fg)+0.33)*randn));
 PL=max(32.4+21*log10(r)+20*log10(fg),35.3*log10(r)+22.4+21.3*log10(fg))+7.82*randn;
end
tau=-rt*DS*log(rand(1,Nc)); tau=sort(tau-min(tau));
P=exp(-tau*(rt-1)/(rt*DS)).*10.^(-3*randn(1,Nc)/10); P=P/sum(P);
Pk=P/(1+K); Pk(1)=Pk(1)+K/(1+K);
ph=2*(ASD/1.4)*sqrt(-log(Pk/max(Pk)))/C;
X=2*(rand(1,Nc)>.5)-1; Y=ASD/7*randn(1,Nc);
ph=X.*ph+Y+th; if los, ph=ph-ph(1)+th; end
al=[.0447 .1413 .2492 .3715 .5129 .6797 .8844 1.1481 1.5195 2.1551]; al=[al -al];
[~,o]=sort(P,'descend'); s=betarnd2(1.53,1.42,Nc); s(o(1:2))=1;
h=sqrt(K/(1+K))*sph(r,u);
for n=1:Nc
 if P(n)<max(P)*10^-2.5, continue; end
 d1=s(n)*r+tau(n)*3e8;
 for m=1:M
  h=h+sqrt(P(n)/M/(1+K))*exp(2i*pi*rand)*sph(d1,sind(ph(n)+cA*al(m))).*exp(-2i*pi*f*tau(n));
 end
end
h=conj(h)*10^(-PL/20);
end
function x=betarnd2(a,b,n)
% Beta variates by rejection from a uniform (a,b>1).
md=(a-1)/(a+b-2); c=md^(a-1)*(1-md)^(b-1); x=zeros(1,n);
for i=1:n, while true, v=rand; if rand*c<=v^(a-1)*(1-v)^(b-1), x(i)=v; break; end, end, end
end
