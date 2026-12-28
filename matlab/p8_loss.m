function L = p8_loss(h,w,p)
% Loss of beam w against the channel energy over the data band (dB).
h=h(:,p.jd); L=-10*log10(mean(abs(h.'*w).^2,1)/mean(sum(abs(h).^2,1)));
end
