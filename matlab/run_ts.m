function run_ts(ch,m,nd,seed)
% Thompson-sampling baseline: loss after each of four reports, batches of m beams.
p=p8_params(); p.ch=ch; c=p8_setup(p); nr=4; X=zeros(nr,3,nd);
for t=1:nd, p8_seed(seed,t); X(:,:,t)=p8_ts(p8_channel(p),c,p,m,nr); end
save('-v7',sprintf('../res/ts_%s_%d_%d.mat',ch,m,seed),'X','p','m');
end
