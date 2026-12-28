% MATLAB check: 2000 drops per channel of the main schemes.
d=fileparts(mfilename('fullpath')); cd(d); if ~exist('../res','dir'), mkdir('../res'); end
ch={'rice','umi'}; fid=fopen('../res/pc_check.txt','w');
for k=1:2
 run_one(['pc_' ch{k}],2000,900,'','ch',ch{k}); a=load(['../res/pc_' ch{k} '.mat']); f=fieldnames(a.r.X);
 for i=1:numel(f), x=a.r.X.(f{i}); T=x*[1;56;0;0]; ps=x(:,4)>0;
  fprintf(fid,'%s %s: time %.1f +- %.1f, loss mean %.2f p95 %.2f, pass %.1f %%, miss %.2f %%\n',ch{k},f{i},mean(T),2*std(T)/sqrt(numel(T)),mean(x(:,3)),quantile(x(:,3),.95),100*mean(ps),100*mean(x(ps,3)>3.5)); end
end
fclose(fid); type('../res/pc_check.txt');
