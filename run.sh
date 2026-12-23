#!/bin/sh
# Requires Icarus Verilog. Run from the repository root: sh run.sh
set -e
mkdir -p results
iverilog -g2012 -Wall -o results/sim.vvp rtl/controller.v tb/tb_controller.v
run() { vvp results/sim.vvp +DATA=data/$1.csv +OUT=results/$2-results.csv $3 | tee results/$2.log; }
run practice-data practice +VCD=results/wave.vcd
run synthetic-missing missing
run synthetic-violation violation
run synthetic-wrong-expected wrong-expected
run synthetic-empty empty
rm results/sim.vvp
