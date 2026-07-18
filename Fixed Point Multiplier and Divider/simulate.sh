#!/bin/bash

python3 build_env.py
iverilog -Wall -o sim_divider.vvp testbench.v config.vh fixedPointDivider.v fixedPointInverse.v fixedPointMultiplier.v initializer.v
vvp sim_divider.vvp
python3 verify.py