# vivado -mode batch -source run_pnr.tcl      (out-of-context place and route, 250 MHz)
# Curvature table for nf_ring: 32 rings x 64 words, eight 6-bit phases per word.
set f [open ring.hex w]
for {set s 0} {$s<32} {incr s} { for {set t 0} {$t<64} {incr t} {
  set w 0
  for {set p 0} {$p<8} {incr p} {
    set n [expr {8*$t+$p-256}]
    set q [expr {(((($s*8*$n*$n)%1048576)+8192)/16384)%64}]
    set w [expr {$w|($q<<(6*$p))}]
  }
  puts $f [format %012llx $w]
} }
close $f
if {[info commands synth_design] eq ""} {return}
file mkdir rpt
foreach top {nf_cwgen nf_cwmul2 nf_ring} {
  read_verilog $top.v
  synth_design -top $top -part xczu7ev-ffvc1156-2-e -mode out_of_context
  create_clock -name clk -period 4.0 [get_ports clk]
  opt_design; place_design; phys_opt_design; route_design
  report_utilization -file rpt/${top}_util.txt
  report_timing_summary -file rpt/${top}_timing.txt
  report_power -file rpt/${top}_power.txt
  report_route_status -file rpt/${top}_route.txt
  close_project
}
