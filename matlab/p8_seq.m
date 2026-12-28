function o = p8_seq(h,p,c,sc,Eh,m1,rerank)
% Early-stopping protocol, at most p.nmax reports: batch m1, refinement, re-ranked
% batches of m2. With nmax>3 a second refinement is allowed if the best beam moved.
% Output: beams, reports, loss (dB to ||h||^2), test passed.
nb=p.cal; nr=0; best=-inf; ib=0; wb=[]; pass=false; ok=false; used=false(1,c.M);
refd=false; ir=0; bt=0; mb=p.nmax-1; mm=[m1 repmat(p.m2,1,mb)];
while nr<p.nmax && ~ok
 if p.nmax>3 && refd && ib~=ir, refd=false; end
 if ib>0 && ~refd && best>=Eh-p.tau-p.dg, act=2;
 elseif bt<mb && ~(p.nmax>3 && nr==p.nmax-1 && ~refd), act=1;
 elseif ~refd, act=2; else, break; end
 if act==1
  bt=bt+1; s=sc; s(used)=-inf; [~,q]=sort(s,'descend'); id=q(1:mm(bt)); used(id)=true;
  W=c.W(:,id); ia=c.ia(id); is=c.is(id);
 else
  refd=true; ir=ib; [da,dk]=ndgrid(p.ga,p.gk); W=p8_cw(c.a(ib)+da(:)/p.N,c.k(ib)+dk(:)*p.dk,p.N,p.B);
  ia=c.ia(ib)+8*da(:); is=c.is(ib)+8*dk(:);
 end
 [q,R]=p8_report(h,W,p); nb=nb+size(W,2); nr=nr+1;
 if R(1)>best, best=R(1); wb=W(:,q(1)); if act==1, ib=id(q(1)); end, end
 if rerank && bt<mb && nr<p.nmax, sc=p8_update(sc,ia,is,q,R,Eh,c,p); end
 if p.gen, pass=p8_loss(h,wb,p)<=p.tau; ok=pass;
 else, pass=best>=Eh-p.tau; ok=pass||(act==2&&best>=Eh-p.tau-p.dd); end
end
o=[nb nr p8_loss(h,wb,p) pass];
end
