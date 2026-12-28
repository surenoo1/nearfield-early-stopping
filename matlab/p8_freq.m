function p = p8_freq(p)
% Frequency list: data band (columns jd) followed by the SSB band (columns js).
g=@(n,B) (n>1)*B*(((1:n)-0.5)/n-0.5); p.jd=1:p.nf; p.js=p.nf+(1:p.ns);
p.f=p.fc+[g(p.nf,p.BW) g(p.ns,p.Bss)];
end
