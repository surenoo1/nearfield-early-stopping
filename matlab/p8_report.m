function [id,R] = p8_report(h,W,p,j,Nre)
% L1-RSRP report in the TS 38.214 format: the p.K strongest beams, the strongest in
% 1 dB steps (rounded down), the others as 4-bit differentials in 2 dB steps.
% j: channel columns (band) of the reference signal; Nre: resource elements.
if nargin<4, j=p.jd; Nre=p.Nre; end
s=10^(p.Pt/10)*mean(abs(h(:,j).'*W).^2,1).'; n=numel(s); k=min(p.K,n);
z=sqrt(p.noise/(2*Nre))*(randn(n,1)+1i*randn(n,1));
[x,o]=sort(10*log10(abs(sqrt(s)+z).^2+1e-30),'descend'); id=o(1:k);
R=floor(x(1))-2*min(15,floor((x(1)-x(1:k))/2));
end
