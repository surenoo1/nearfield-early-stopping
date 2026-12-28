function run_bound(KdB)
% Fig. 1 data for one Rician factor.
rand('twister',9); randn('twister',9); p=p8_params(); p.KdB=KdB; mu=0:.25:3.5;
[Pb,Ps]=p8_bound(p,mu,20000,1000); save('-v7',sprintf('../res/bound_%g.mat',KdB),'mu','Pb','Ps','KdB');
fprintf('K=%d\n',KdB); disp([mu;Pb;Ps]')
end
