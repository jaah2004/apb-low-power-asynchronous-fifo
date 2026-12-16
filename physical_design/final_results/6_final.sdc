###############################################################################
# Created by write_sdc
###############################################################################
current_design apb_async_fifo
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name PCLK -period 10000.0000 [get_ports {PCLK}]
set_clock_uncertainty 100.0000 PCLK
set_propagated_clock [get_clocks {PCLK}]
create_clock -name RCLK -period 30000.0000 [get_ports {rclk}]
set_clock_uncertainty 100.0000 RCLK
set_propagated_clock [get_clocks {RCLK}]
set_clock_groups -name group1 -asynchronous \
-allow_paths \
 -group [get_clocks {PCLK}]\
 -group [get_clocks {RCLK}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[0]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[1]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[2]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[3]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[4]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[5]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[6]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PADDR[7]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PENABLE}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PSEL}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[0]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[10]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[11]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[12]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[13]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[14]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[15]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[16]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[17]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[18]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[19]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[1]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[20]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[21]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[22]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[23]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[24]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[25]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[26]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[27]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[28]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[29]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[2]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[30]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[31]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[3]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[4]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[5]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[6]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[7]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[8]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWDATA[9]}]
set_input_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PWRITE}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[0]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[10]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[11]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[12]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[13]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[14]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[15]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[16]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[17]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[18]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[19]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[1]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[20]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[21]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[22]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[23]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[24]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[25]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[26]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[27]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[28]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[29]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[2]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[30]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[31]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[3]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[4]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[5]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[6]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[7]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[8]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PRDATA[9]}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PREADY}]
set_output_delay 1000.0000 -clock [get_clocks {PCLK}] -add_delay [get_ports {PSLVERR}]
set_max_delay -ignore_clock_latency\
    -from [get_clocks {PCLK}]\
    -to [get_clocks {RCLK}] 10000.0000
set_max_delay -ignore_clock_latency\
    -from [get_clocks {RCLK}]\
    -to [get_clocks {PCLK}] 30000.0000
set_false_path -hold\
    -from [get_clocks {PCLK}]\
    -to [get_clocks {RCLK}]
set_false_path -hold\
    -from [get_clocks {RCLK}]\
    -to [get_clocks {PCLK}]
set_false_path\
    -from [get_ports {PRESETn}]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
