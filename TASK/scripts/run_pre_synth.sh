#!/bin/bash
set -e

mkdir -p output/pre_synth_sim

iverilog -o output/pre_synth_sim/pre_synth_sim.out \
    -DPRE_SYNTH_SIM \
    src/module/testbench.v \
    -I src/include \
    -I src/module \
    -I output/compiled_tlv

cd output/pre_synth_sim
./pre_synth_sim.out
