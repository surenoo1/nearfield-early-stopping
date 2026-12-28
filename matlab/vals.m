% Numbers quoted in the paper, written as key=value lines to ../res/vals.txt.
fid=fopen('../res/vals.txt','w'); w=@(k,f,v) fprintf(fid,['%s=' f '\n'],k,v); q=@(x,a) quantile(x,a); rand('twister',3);
for ch={'rice','umi'}
 X=struct(); k1=[]; for s=1:5, load(sprintf('../res/main_%s_%d.mat',ch{1},s)); f=fieldnames(r.X); for i=1:numel(f), if s==1, X.(f{i})=[]; end, X.(f{i})=[X.(f{i});r.X.(f{i})]; end, k1=[k1;r.k1]; end
 save('-v7',['../res/all_' ch{1} '.mat'],'X','k1'); c=ch{1}(1); n=numel(k1); lb=arrayfun(@(m) m+56+mean(k1>m)*57,1:200); [v,m]=min(lb); w([c '_lb'],'%.0f',v); w([c '_lbm'],'%d',m);
 for i=1:numel(f), y=X.(f{i}); k=[c '_' f{i} '_']; T=y*[1;56;0;0]; L=y(:,3); ps=y(:,4)>0;
  w([k 'b'],'%.0f',mean(y(:,1))); w([k 'rep'],'%.2f',mean(y(:,2))); w([k 'T'],'%.0f',mean(T)); w([k 'T1'],'%.1f',mean(T)); w([k 'Tci'],'%.1f',1.96*std(T)/sqrt(n)); w([k 'max'],'%.0f',max(T)); w([k 'L'],'%.2f',mean(L)); w([k 'tot'],'%.0f',168+mean(T));
  for a=[95 99], B=zeros(1,200); if any(strcmp(f{i},{'p4','p3','tp','tf','h'})), for b=1:200, B(b)=q(L(ceil(rand(n,1)*n)),a/100); end, end
   w(sprintf('%sp%d',k,a),'%.2f',q(L,a/100)); w(sprintf('%sp%dlo',k,a),'%.2f',q(B,.025)); w(sprintf('%sp%dhi',k,a),'%.2f',q(B,.975)); end
  w([k 'ps'],'%.0f',100*mean(ps)); g=0; if any(ps), g=100*mean(L(ps)>3.5); end, w([k 'fr'],'%.1f',g); w([k 'maxfl'],'%.2f',max([0;L(ps)])); w([k 'n65'],'%d',sum(ps&L>6.5));
  for g=1:4, w(sprintf('%sg%d',k,g),'%.0f',100*mean(y(:,2)==g)); end
  for F=[14 28 56 112 224], w(sprintf('%sF%d',k,F),'%.0f',mean(y*[1;F;0;0])); end
 end
 Y=[]; for s=301:304, load(sprintf('../res/ts_%s_32_%d.mat',ch{1},s)); Y=cat(3,Y,X); end
 for j=2:4, x=squeeze(Y(j,:,:)); w(sprintf('%s_ts%d_T',c,j),'%.0f',mean(x(1,:))+56*j); w(sprintf('%s_ts%d_L',c,j),'%.2f',mean(x(3,:))); w(sprintf('%s_ts%d_p95',c,j),'%.2f',q(x(3,:).',.95)); w(sprintf('%s_ts%d_p99',c,j),'%.2f',q(x(3,:).',.99)); end
 X=Y; save('-v7',['../res/ts_all_' ch{1} '.mat'],'X');
end
d=dir('../res/*.mat');
for j=1:numel(d), t=d(j).name(1:end-4); if isempty(regexp(t,'^(base|K_|P_|N_|B_|nb|mix|nlos|ab_|os)')), continue; end
 load(['../res/' d(j).name]); f=fieldnames(r.X);
 for i=1:numel(f), y=r.X.(f{i}); k=[t '_' f{i} '_']; ps=y(:,4)>0; w([k 'T'],'%.0f',mean(y*[1;56;0;0])); w([k 'max'],'%.0f',max(y*[1;56;0;0])); w([k 'L'],'%.1f',mean(y(:,3))); w([k 'p95'],'%.2f',q(y(:,3),.95)); w([k 'ps'],'%.0f',100*mean(ps)); g=0; if any(ps), g=100*mean(y(ps,3)>r.p.tau); end, w([k 'fr'],'%.1f',g); w([k 'np'],'%.0f',sum(ps)); end
end
% reporting-offset rows on the 10,000 drops of the main comparison (seeds 101 to 105)
for t={'os_0','os_1','os_2','os_3','osu_3'}, y=[]; for s=101:105, load(sprintf('../res/big_%s_%d.mat',t{1},s)); y=[y;r.X.p4]; end
 k=[t{1} 'L_p4_']; T=y*[1;56;0;0]; ps=y(:,4)>0; w([k 'T'],'%.0f',mean(T)); w([k 'T1'],'%.1f',mean(T)); w([k 'p95'],'%.2f',q(y(:,3),.95)); w([k 'ps'],'%.0f',100*mean(ps)); w([k 'fr'],'%.1f',100*mean(y(ps,3)>3.5)); end
% noise at 0 dBm: noise-free calibration beam, and calibration beam in four symbols
for t={'q0_cal','q0_cal4'}, load(['../res/' t{1} '.mat']); y=r.X.p4; ps=y(:,4)>0; w([t{1} '_fr'],'%.1f',100*mean(y(ps,3)>3.5)); w([t{1} '_T'],'%.0f',mean(y*[1;56;0;0])); end
fclose(fid);
