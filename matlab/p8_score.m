function [sc,Eh,o] = p8_score(h,c,p)
% Sector stage: score of each candidate focus and energy estimate Eh (dBm).
% With p.cal the strongest sector beam is sent again on a narrow CSI-RS at the SSB
% frequencies in the first batch; its report replaces the SSB level, so an offset
% between the two signals cancels.
[o,Rs]=p8_report(h,c.Wssb,p,p.js,p.Nss); lin=10.^(Rs/10); u=true(p.L,1); u(o)=false;
Eh=10*log10((sum(lin)+(p.L-p.K)*lin(end))*p.N/p.L);
if p.cal, [~,Rc]=p8_report(h,c.Wssb(:,o(1)),p,p.js,p.Ncal); Eh=Eh-Rs(1)+Rc; else, Eh=Eh+p.osd*randn; end
D=Rs-c.T(o,:); m=mean(D,1); cen=max(0,c.T(u,:)+m-Rs(end));
sc=c.lp.'-(sum((D-m).^2,1)+sum(cen.^2,1))/(2*p.sig^2);
end
