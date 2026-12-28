function make_figs()
% Figures of the paper from ../res (Octave and MATLAB); run vals.m first.
R='../res/'; O='../figs/'; c=[0 .35 .7;.85 .33 .1;.1 .55 .3;.45 .2 .6;.4 .4 .4]; q=@(x,a) quantile(x,a); mk='os^'; Ks=[3 10 15];
newf(2.4); for i=1:3, b=load(sprintf('%sbound_%d.mat',R,Ks(i))); semilogy(b.mu,b.Pb,'-','color',c(i,:),'linewidth',1.3); hold on; semilogy(b.mu,b.Ps,[mk(i) '--'],'color',c(i,:),'markersize',4); end
ylim([1e-4 1]); xlim([0 3.5]); grid on; xlabel('Margin \mu (dB)'); ylabel('Probability of e > \mu'); legend({'K=3 dB, bound','K=3 dB, simulation','K=10 dB, bound','K=10 dB, simulation','K=15 dB, bound','K=15 dB, simulation'},'location','southwest','fontsize',6); out('fig_bound');
ch={'rice','umi'}; F=56; sf={'_25','_30','','_40','_50'}; nm={'p4','p3','tft','ht'}; cc=c([1 4 2 3],:);
lab={'Proposed','Proposed, 3 reports','Two-phase, full, with test','Hierarchical with test','Two-phase, NR','Two-phase, full','Hierarchical','Thompson (complex)'};
for k=1:2, A=load([R 'all_' ch{k} '.mat']); X=A.X; newf(2.75); m={'o-','v-','s--','d-.'};
 for s=1:4, P=zeros(5,2); for j=1:5, y=X.([nm{s} sf{j}]); P(j,:)=[q(y(:,3),.95) mean(y*[1;F;0;0])]; end, plot(P(:,1),P(:,2),m{s},'color',cc(s,:),'linewidth',1.2,'markersize',4); hold on; end
 r={'tp','tf','h'}; mm='xph'; ci=[2 2 3]; for s=1:3, y=X.(r{s}); plot(q(y(:,3),.95),mean(y*[1;F;0;0]),mm(s),'color',c(ci(s),:),'markersize',7,'markerfacecolor',c(ci(s),:),'linewidth',1.5); end
 t=load([R 'ts_all_' ch{k} '.mat']); v=zeros(3,2); for j=2:4, x=squeeze(t.X(j,:,:)); v(j-1,:)=[q(x(3,:).',.95) mean(x(1,:))+F*j]; end, plot(v(:,1),v(:,2),'+:','color',c(5,:),'linewidth',1.2);
 grid on; ylim([120 580]); set(gca,'ytick',100:50:400); xlim([2.4+(k==2)*.8 9+2*(k==2)]); xlabel('95th-percentile loss (dB)'); ylabel('Mean time (symbols)'); legend(lab,'location','north','fontsize',5.5); out(['fig_trade_' ch{k}]);
end
Fs=[14 28 56 112 224]; mi=[8 16 16 24 48]; newf(2.4); ls={'-','--'};
for k=1:2, A=load([R 'all_' ch{k} '.mat']); T=arrayfun(@(j) mean(A.X.(sprintf('m1_%d',mi(j)))*[1;Fs(j);0;0]),1:5); loglog(Fs,T,['o' ls{k}],'color',c(1,:),'linewidth',1.3,'markersize',4); hold on; end
loglog(Fs,156+3*Fs,'s-','color',c(2,:),'linewidth',1.2,'markersize',4); loglog(Fs,107+4*Fs,'d-','color',c(3,:),'linewidth',1.2,'markersize',4); loglog(Fs,24+9*Fs,'^:','color',c(5,:),'linewidth',1.2,'markersize',4);
grid on; xlim([14 224]); ylim([60 2500]); set(gca,'xtick',Fs,'xticklabel',{'14','28','56','112','224'},'ytick',[100 200 500 1000 2000],'yticklabel',{'100','200','500','1000','2000'}); xlabel('Report delay F (symbols)'); ylabel('Mean time (symbols)'); legend({'Proposed, Rician','Proposed, UMi','Two-phase','Hierarchical','24 beams, 9 reports'},'location','northwest','fontsize',6); out('fig_delay');
Ks={'K_0','K_3','K_6','base','K_15'}; kx=[0 3 6 10 15]; r={'p4','tp','tf','h'}; m={'o-','x--','s--','d-.'}; cc=c([1 2 2 3],:); Y=zeros(5,4); for j=1:5, z=load([R Ks{j} '.mat']); for s=1:4, Y(j,s)=q(z.r.X.(r{s})(:,3),.95); end, end
newf(2.2); for s=1:4, plot(kx,Y(:,s),m{s},'color',cc(s,:),'linewidth',1.3,'markersize',4); hold on; end, grid on; xlabel('Rician factor K (dB)'); ylabel('95th-percentile loss (dB)'); set(gca,'xtick',kx); legend({'Proposed','Two-phase, NR','Two-phase, full','Hierarchical'},'fontsize',7); out('fig_K');
 function newf(hh), figure('visible','off','paperunits','inches','papersize',[3.45 hh],'paperposition',[0 0 3.45 hh]); end
 function out(f), set(gca,'fontsize',8); print([O f '.pdf'],'-dpdf'); print([O f '.png'],'-dpng','-r200'); close; end
end
