function run_one(tag,nd,seed,mode,varargin)
% run_one(tag,drops,seed,mode,'field',value,...): one operating point.
N=512; for i=1:2:numel(varargin), if strcmp(varargin{i},'N'), N=varargin{i+1}; end, end
p=p8_params(N); for i=1:2:numel(varargin), p.(varargin{i})=varargin{i+1}; end
p=p8_freq(p); r=p8_mc4(p,nd,seed,mode); save('-v7',['../res/' tag '.mat'],'r');
end
