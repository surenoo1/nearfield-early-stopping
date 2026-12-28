function W = p8_cw(a,k,N,B)
% Codewords with phase a*n+k*n^2 cycles, n centred; B-bit phases (B=inf: none).
% The channel is conj-matched: W has unit-norm columns, gain = |h.'*W|^2.
n=(0:N-1).'-N/2;
ph=n*a(:).'-(n.^2)*k(:).';
if isfinite(B), ph=floor(ph*2^B+0.5)/2^B; end
W=exp(2i*pi*ph)/sqrt(N);
end
