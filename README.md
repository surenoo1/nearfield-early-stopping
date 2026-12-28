# Early-Stopping Near-Field Beam Training Under 5G Report Delay

Simulation and hardware code for the paper of the same name by Juhi Priyani, Surender Kumar, and Manisha Mittal (submitted for publication).

The code simulates beam training for a 512-element array at 15 GHz when every beam report costs a delay. Training stops early when a beam captures a set fraction of the channel energy.

## Folders
| Folder | Content |
|---|---|
| `matlab/` | Simulation, error bound, and figures (MATLAB or GNU Octave) |
| `c/` | Run time of the scoring and re-ranking steps |
| `rtl/` | Three codeword generators in Verilog, a testbench, and the Vivado script |
| `results/` | All numbers quoted in the paper (`paper_values.txt`) and the place-and-route summary |

## Quick check (a few minutes)
```matlab
cd matlab
run_pc        % 2000 users per channel, writes res/pc_check.txt
```
The mean time of the proposed scheme (`p4`) should be about 186 symbols in the Rician channel and 205 in the 3GPP UMi channel.

## Full reproduction
```matlab
cd matlab
run_all       % all runs in jobs.txt; takes about an hour with four processes
vals          % numbers of the paper, writes res/vals.txt
make_figs     % figures, writes to figs/
```
To use four processes, start four sessions with `K=4; I=0; run_all` up to `I=3`. Each user drop has its own random seed.

## Main files
- `p8_params.m`: all parameters
- `p8_channel.m`, `p8_channel_umi.m`: Rician channel and 3GPP TR 38.901 near-field UMi channel
- `p8_report.m`: beam report in the TS 38.214 format
- `p8_score.m`, `p8_update.m`: search order, energy estimate, and re-ranking
- `p8_seq.m`: the proposed protocol
- `p8_twophase.m`, `p8_hier.m`, `p8_ts.m`: baselines (own implementations of the cited ideas)
- `p8_bound.m`: Theorem 1 and its simulation

Scheme names in the results: `p4` proposed, `p3` three reports, `nr` no re-ranking, `gs` ideal stop, `tp` and `tf` two-phase (NR and full), `h` hierarchical; a final `t` means the baseline uses our stopping test.

## C and Verilog
```
gcc -O3 -ffast-math -march=native -o timing c/timing.c -lm && ./timing
cd rtl && python3 chk.py                         # needs Icarus Verilog
vivado -mode batch -source run_pnr.tcl            # in rtl/
```

## Tested with
GNU Octave 8.4, MATLAB R2026b, and Vivado 2026.2.

## License
MIT, see `LICENSE`.
