function W = p8_sectors(p)
as=((0:p.L-1)-(p.L-1)/2)/p.L; W=p8_cw(as,p.xc/(2*p.L*p.N)*ones(1,p.L),p.N,p.B);
end
