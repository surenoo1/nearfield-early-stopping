function o = p8_hier(h,p,oS,Eh,test)
% Hierarchical training by aperture doubling (N/4, N/2, N active elements, equal
% total power), then the 3x3 refinement. test: stop at full aperture if passed.
as=((0:p.L-1)-(p.L-1)/2)/p.L; N=p.N; kmax=(p.S-1)*p.dk; nb=double(test)*p.cal; nr=0; best=-inf; pass=false; n=(0:N-1).'-N/2;
for l=1:4
 Na=N*2^min(l-3,0); dk=2/Na^2;
 if l==1, Ns=Na/p.L; g=[]; for i=1:3, g=[g,as(oS(i))+((0:Ns-1)-(Ns-1)/2)/Na]; end
  [A,K]=ndgrid(g,0:dk:max(kmax,dk/2));
 elseif l<4, [A,K]=ndgrid(a0+(-2:2)/Na,max(0,k0+(-2:2)*dk));
 else, [A,K]=ndgrid(a0+p.ga/N,k0+p.gk*p.dk); end
 W=p8_cw(A(:),K(:),N,p.B); W=W.*(n>=-Na/2&n<Na/2)*sqrt(N/Na);
 [q,R]=p8_report(h,W,p); nb=nb+numel(A); nr=nr+1; a0=A(q(1)); k0=K(q(1));
 if l>=3 && R(1)>best, best=R(1); wb=W(:,q(1)); end
 if test && l>=3, pass=best>=Eh-p.tau; if pass, break; end, end
end
o=[nb nr p8_loss(h,wb,p) pass];
end
