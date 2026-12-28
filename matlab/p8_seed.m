function p8_seed(s,t)
% Independent random stream for drop t of run s (same drop for every setting).
if exist('OCTAVE_VERSION','builtin'), rand('twister',[s t 1]); randn('twister',[s t 2]); else, rng(s*1e5+t); end
end
