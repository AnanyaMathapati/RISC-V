#!/bin/bash
set -e

mkdir -p output/baseline_sim

iverilog -o output/baseline_sim/baseline_sim.out \
    src/module/baseline_testbench.v \
    -I src/include \
    -I src/module \
    -I output/compiled_tlv

cd output/baseline_sim
./baseline_sim.out
