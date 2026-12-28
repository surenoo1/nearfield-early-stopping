% Runs every line of jobs.txt in turn and skips runs whose result file already exists.
% Several MATLAB/Octave processes can share the work: set K (processes) and I (index, 0..K-1) first.
if ~exist('K','var'), K=1; I=0; end
[ok,msg]=mkdir('../res'); [ok,msg]=mkdir('../figs');
jobs=strsplit(strtrim(fileread('jobs.txt')),char(10));
for job_no=1+I:K:numel(jobs)
 t=regexp(jobs{job_no},'^run_one\(''([^'']+)''','tokens','once');
 if ~isempty(t) && exist(['../res/' t{1} '.mat'],'file'), continue; end
 fprintf('%d/%d  %s\n',job_no,numel(jobs),strtrim(jobs{job_no})); eval([strtrim(jobs{job_no}) ';']);
end
