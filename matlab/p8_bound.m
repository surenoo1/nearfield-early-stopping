function [Pb,Ps] = p8_bound(p,mu,npos,nmc)
% Bound of Theorem 1 and Monte Carlo for Pr{e > mu}, Rician channel with p.nsc point
% scatterers. e compares the energy over the data band with the sector sum over the
% SSB band. For fixed positions the scatter is B*c with c ~ CN(0,I), the same c at all
% frequencies, so Y = c'Qc + 2Re(b'c) + a and the bound needs nsc x nsc matrices only.
W=p8_sectors(p); N=p.N; K=10^(p.KdB/10); ns=p.nsc; y=((0:N-1).'-N/2)*p.d; f=p.f; nd=numel(p.jd); nf=numel(f);
g=@(r,u) exp(-2i*pi/3e8*(sqrt(r^2+y.^2-2*r*y*u)-r)*f); pos=@() deal(sqrt(p.rmin^2+rand*(p.rmax^2-p.rmin^2)),(2*rand-1)*p.umax);
Pb=zeros(size(mu)); Ps=Pb; tg=logspace(-5,0,120);
for q=1:npos, if isnan(p.KdB), K=10^((9+5*randn)/10); end
 [r,u]=pos(); m=sqrt(K/(1+K))*g(r,u); G=zeros(N,nf,ns);
 for l=1:ns, [r,u]=pos(); G(:,:,l)=sqrt(1/(1+K)/ns)*g(r,u).*exp(-2i*pi*f*rand*100e-9); end
 % quadratic forms split into the energy part (E) and the sector part (S)
 HE=[reshape(m(:,p.jd),[],1) reshape(G(:,p.jd,:),[],ns)]/sqrt(nd); E=HE'*HE;
 SW=zeros(p.L*numel(p.js),ns+1); for k=0:ns, if k==0, z=m(:,p.js); else, z=G(:,p.js,k); end, z=W.'*conj(z); SW(:,k+1)=conj(z(:)); end
 SS=SW'*SW/numel(p.js)*N/p.L;
 c=[ones(1,nmc);(randn(ns,nmc)+1i*randn(ns,nmc))/sqrt(2)]; eE=real(sum(conj(c).*(E*c),1)); eS=real(sum(conj(c).*(SS*c),1)); e=10*log10(eE./eS);
 for i=1:numel(mu)
  Q=E-10^(mu(i)/10)*SS; Q=(Q+Q')/2; a=real(Q(1,1)); b=Q(2:end,1); [V,D]=eig(Q(2:end,2:end)); d=real(diag(D)); bb=abs(V'*b).^2;
  tm=0.999/max([d;1e-9]); t=tg*min(tm,1e3); lM=t*a+sum(bb.*t.^2./(1-d*t),1)-sum(log(1-d*t),1); Pb(i)=Pb(i)+min(1,min(exp(lM)))/npos; Ps(i)=Ps(i)+mean(e>mu(i))/npos;
 end
end
end
