function o = p8_twophase(h,p,c,oS,Eh,test,full)
% Two-phase training: far-field sweep of the three strongest sectors, range sweep
% at three adjacent angles, 3x3 refinement. The angles sit at the middle of the
% strong region: midway between the outer two of the four reported beams, or (full)
% the median angle of all beams within 3 dB of the
% strongest, which needs every beam power. test: stop when the energy test passes.
as=((0:p.L-1)-(p.L-1)/2)/p.L; Ns=p.N/p.L; a=[]; nb=double(test)*p.cal; pass=false;
for i=1:3, a=[a, as(oS(i))+((0:Ns-1)-Ns/2)/p.N]; end
W=p8_cw(a,0*a,p.N,p.B); pp=p; if full, pp.K=numel(a); end
[q,R]=p8_report(h,W,pp); nb=nb+numel(a); nr=1; best=R(1); wb=W(:,q(1));
if test, pass=best>=Eh-p.tau; end
if ~pass
 if full, g=a(q(R>=R(1)-3)); else, g=[min(a(q)) max(a(q))]; end
 ac=round(median(g)*p.N)/p.N+(-1:1)/p.N;
 [A,K]=ndgrid(ac,(0:p.S-1)*p.dk); W=p8_cw(A(:),K(:),p.N,p.B); [q,R]=p8_report(h,W,p);
 nb=nb+numel(A); nr=2; i=q(1); if R(1)>best, best=R(1); wb=W(:,i); end
 if test, pass=best>=Eh-p.tau; end
 if ~pass
  [da,dk]=ndgrid(p.ga/p.N,p.gk*p.dk); W=p8_cw(A(i)+da(:),K(i)+dk(:),p.N,p.B); [q,R]=p8_report(h,W,p);
  nb=nb+numel(da); nr=3; if R(1)>best, best=R(1); wb=W(:,q(1)); end
  if test, pass=best>=Eh-p.tau; end
 end
end
o=[nb nr p8_loss(h,wb,p) pass];
end
