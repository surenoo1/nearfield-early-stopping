function c = p8_setup(p)
% Codebook (cells inside the service area only), sector beams, report tables.
N=p.N; amax=ceil(p.umax*N/2)+1;
[A,S]=ndgrid(-amax:amax,0:p.S-1);
a=A(:)/N; k=S(:)*p.dk; ok=k<=p.lam*max(0,1-(2*a).^2)/(8*p.rmin)+p.dk;
c.a=a(ok); c.k=k(ok); c.M=nnz(ok); s=S(:); c.s=s(ok); A=A(:); c.ia=8*A(ok); c.is=8*c.s;
c.Wssb=p8_sectors(p);
% ideal response of each candidate focus to each sector beam (dB)
c.T=zeros(p.L,c.M);
for i=1:2000:c.M
 j=i:min(i+1999,c.M);
 c.T(:,j)=10*log10(N*abs(c.Wssb'*p8_cw(c.a(j),c.k(j),N,inf)).^2+1e-3);
end
c.W=p8_cw(c.a,c.k,N,p.B); c.Ws=single(c.W);
% beam response against angle difference (1/8N steps) and curvature difference (dk/8)
n=(0:N-1).'-N/2; nk=8*p.S+8; c.R=zeros(8*N,nk,'single');
for i=0:nk-1, x=zeros(8*N,1); x(mod(n,8*N)+1)=exp(2i*pi*n.^2*i*p.dk/8)/N; c.R(:,i+1)=10*log10(abs(fft(x)).^2+p.flo); end
% log prior of each cell: users uniform over the sector area, by Monte Carlo
Q=4e5; r=sqrt(p.rmin^2+rand(Q,1)*(p.rmax^2-p.rmin^2)); u=(2*rand(Q,1)-1)*p.umax;
is=min(round(p.lam*(1-u.^2)./(8*r)/p.dk),p.S-1); ps=accumarray(is+1,1,[p.S 1])/Q;
nc=accumarray(c.s+1,1,[p.S 1]); c.lp=log(ps(c.s+1)./nc(c.s+1)+1e-9);
end
