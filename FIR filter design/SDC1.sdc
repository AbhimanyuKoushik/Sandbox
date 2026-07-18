# Define the 50 MHz hardware clock (20.000 ns period)
# The port name must exactly match the top-level module input
create_clock -name FPGA_CLK1_50 -period 20.000 [get_ports {FPGA_CLK1_50}]

# Automatically calculate intrinsic clock jitter and skew for accurate static timing analysis
derive_clock_uncertainty