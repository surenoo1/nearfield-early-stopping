function sc = p8_update(sc,ia,is,o,R,Eh,c,p)
% Re-ranking of the 3000 best candidates from one batch report: reported beams o
% with powers R, all other beams of the batch known to be below R(end). The beam
% responses come from the table c.R, indexed by the differences in angle (1/8N) and
% curvature (dk/8) between swept beam (ia,is) and candidate.
[~,q]=sort(sc,'descend'); q=q(1:min(3000,end)); s=-inf(size(sc));
G=c.R(mod(ia(:)-c.ia(q).',8*p.N)+1+8*p.N*(abs(is(:)-c.is(q).'))); G=reshape(G,numel(ia),[]);
neg=(is(:)-c.is(q).')<0; if any(neg(:)), H=c.R(mod(c.ia(q).'-ia(:),8*p.N)+1+8*p.N*(abs(is(:)-c.is(q).'))); G(neg)=H(neg); end
G=G+Eh; f=10*log10(p.flo)+Eh-3; u=true(numel(ia),1); u(o)=false;
D=max(R,f)-G(o,:); cen=max(0,G(u,:)-max(R(end),f));
s(q)=sc(q)-double(sum(min(D.^2,p.clp),1)+sum(min(cen.^2,p.clp),1))/(2*p.sg2^2); sc=s;
end
