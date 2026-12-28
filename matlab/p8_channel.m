function h = p8_channel(p)
% Spherical-wave channel at the frequencies p.f: columns p.jd cover the data band,
% columns p.js the SSB band. Beam gain: mean over the band of |h.'*w|^2.
if any(strcmp(p.ch,{'umi','nlos','mix'})), h=p8_channel_umi(p); return; end
r=sqrt(p.rmin^2+rand*(p.rmax^2-p.rmin^2)); u=(2*rand-1)*p.umax;
y=((0:p.N-1).'-p.N/2)*p.d;
f=p.f; nf=numel(f);
g=@(r,u) exp(-2i*pi/3e8*(sqrt(r^2+y.^2-2*r*y*u)-r)*f);
h=g(r,u); kk=10^(p.KdB/10);
if isfinite(p.KdB)
 if strcmp(p.ch,'diffuse')
  hs=repmat((randn(p.N,1)+1i*randn(p.N,1))/sqrt(2),1,nf);
 else
  hs=zeros(p.N,nf);
  for l=1:p.nsc
   rs=sqrt(p.rmin^2+rand*(p.rmax^2-p.rmin^2)); us=(2*rand-1)*p.umax;
   hs=hs+(randn+1i*randn)/sqrt(2*p.nsc)*g(rs,us).*exp(-2i*pi*f*rand*100e-9);
  end
 end
 h=sqrt(kk/(1+kk))*h*exp(2i*pi*rand)+sqrt(1/(1+kk))*hs;
end
h=conj(h)*p.lam/(4*pi*r);
end
