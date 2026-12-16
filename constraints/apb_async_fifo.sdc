# ============================================================
# APB Asynchronous FIFO - OpenSTA Constraints
# Liberty time unit: 1ps
# PCLK = 100MHz, RCLK = 33.33MHz
# ============================================================

create_clock -name PCLK -period 10000.000 [get_ports PCLK]
create_clock -name RCLK -period 30000.000 [get_ports rclk]

set_clock_groups -asynchronous \
    -group [get_clocks PCLK] \
    -group [get_clocks RCLK]

# APB input delays
set_input_delay 1000.000 -clock PCLK \
    [get_ports {PSEL PENABLE PWRITE PADDR* PWDATA*}]

# Reset: asynchronous, excluded from normal timing analysis
set_input_delay 0.000 -clock PCLK [get_ports PRESETn]
set_false_path -from [get_ports PRESETn]

# Apply output delay to the complete PRDATA bus
set_output_delay 1000.000 -clock PCLK [get_ports PRDATA*]

set_output_delay 1000.000 -clock PCLK \
    [get_ports {PREADY PSLVERR}]

set_clock_uncertainty 100.000 [get_clocks PCLK]
set_clock_uncertainty 100.000 [get_clocks RCLK]
