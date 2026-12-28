function o = p8_ts(h,c,p,m,nr)
% Batched Thompson sampling after [Liu, Wang, Zhang 2026] (Scheme I: Gaussian
% posterior with an RBF prior on the DFT-domain channel; each sampled channel is
% mapped to the best polar codeword). The method gets complex observations at the
% centre frequency and the exact channel norm, neither of which NR reports.
% Codewords already sent are excluded, so every batch adds new beams.
% Rows of o: beams, reports, loss after each of nr reports.
persistent Q key; N=p.N; n=(0:N-1).'-N/2; sg=1e-3;
if isempty(key)||key~=N
 g=n/N*2; Kz=exp(-(g-g.').^2/(2*(2/N)^2)); F=exp(2i*pi*n*n.'/N)/sqrt(N); Q=F*chol(Kz+1e-6*eye(N))'; key=N;
end
hc=h(:,ceil(p.nf/2)); h=h(:,p.jd); x=conj(hc)*sqrt(N)/norm(hc); W=c.Wssb; o=zeros(nr,3); nb=0;
used=false(1,c.M); obs=@(W) W'*x+sqrt(sg/2)*(randn(size(W,2),1)+1i*randn(size(W,2),1)); y=obs(W);
for j=1:nr+1
 V=Q'*W; G=V'*V+sg*eye(size(W,2)); al=G\y; mu=Q*(V*al);
 if j>1, [~,i]=max(abs(mu'*c.W));   % final beam: off-grid focus from the posterior mean, no extra pilots
  [da,dk]=ndgrid((-4:4)/8/N,(-4:4)/8*p.dk); Wf=p8_cw(c.a(i)+da(:),c.k(i)+dk(:),N,p.B); [~,i]=max(abs(mu'*Wf));
  o(j-1,:)=[nb,j-1,p8_loss(h,Wf(:,i),struct('jd',1:size(h,2)))];
 end
 if j>nr, break; end
 z=(randn(N,m)+1i*randn(N,m))/sqrt(2); ns=sqrt(sg/2)*(randn(size(W,2),m)+1i*randn(size(W,2),m));
 X=Q*(z+V*(G\(y-V'*z-ns)));
 P=abs(single(X)'*c.Ws); P(:,used)=0; i=zeros(1,m);
 for q=1:m, [~,i(q)]=max(P(q,:)); P(:,i(q))=0; end
 used(i)=true; W=[W,c.W(:,i)]; y=[y;obs(c.W(:,i))]; nb=nb+numel(i);
end
end
