function p = p8_params(N)
% System parameters, early-stopping near-field beam training under report delay.
if nargin<1, N=512; end
p.fc=15e9; p.lam=3e8/p.fc; p.d=p.lam/2; p.N=N;
p.rmin=max(15,4*N*p.d); p.rmax=200; p.umax=sin(pi/3);   % r_min: four apertures
p.L=16; p.xc=-2;              % sector beams; chirp curvature xc/(2LN)
p.B=3;                        % phase-shifter bits
p.dk=2/N^2;                   % curvature step of the grid (cycles)
p.S=ceil(p.lam/(8*p.rmin)/p.dk)+1;
p.K=4;                        % beams per report (TS 38.214)
p.ch='rice'; p.KdB=10; p.nsc=3;   % 'rice', 'diffuse', 'umi' (LoS), 'nlos', 'mix'
p.Pt=20; p.Nre=264; p.Nss=127; p.Ncal=72; p.BW=100e6; p.Bss=7.2e6; p.NF=9;  % REs per CSI-RS / SSB / calibration beam, bands
p.nf=8; p.ns=2;               % frequency samples in the data band and in the SSB band
p.noise=10^((-174+10*log10(p.BW)+p.NF)/10);
p.F=56;                       % report delay (symbols)
p.osd=0; p.cal=1;             % SSB to CSI-RS reporting offset (dB rms); calibration beam on/off
p.tau=3.5; p.dg=3; p.dd=1;    % test level, detection offset, acceptance offset (dB)
p.ga=(-1:1)*3/8; p.gk=(-1:1)*3/8;
p.sig=5; p.flo=0.003; p.sg2=3; p.clp=64;  % score constants
p.nmax=4; p.m1=16; p.m2=32;   % most reports, first and later batches
p.gen=false;                  % genie: stop on the true loss
p=p8_freq(p);
end
