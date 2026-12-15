# The PAL and NTSC PLLs use 1262.5 MHz and 981.25 MHz VCOs.
create_clock -name clk -period 20 [get_ports {clk}]
create_clock -name spi_io_clk -period 50 [get_ports {spi_sclk}]

create_generated_clock -name clk_pixel_x5_pal -source [get_ports {clk}] -master_clock clk -multiply_by 101 -divide_by 32 [get_nets {clk_pixel_x5_pal}]
create_generated_clock -name clk_pixel_x5_ntsc -source [get_ports {clk}] -master_clock clk -multiply_by 157 -divide_by 48 [get_nets {clk_pixel_x5_ntsc}]
create_generated_clock -name clk64_pal -source [get_ports {clk}] -master_clock clk -multiply_by 101 -divide_by 80 [get_nets {clk64_pal}]
create_generated_clock -name clk64_ntsc -source [get_ports {clk}] -master_clock clk -multiply_by 157 -divide_by 120 [get_nets {clk64_ntsc}]
create_generated_clock -name mspi_clk -source [get_ports {clk}] -master_clock clk -multiply_by 101 -divide_by 80 -phase 135 [get_ports {mspi_clk}]

# The DCS outputs select corresponding PAL or NTSC clocks.
create_generated_clock -name clk_pixel_x5_sel_pal -source [get_nets {clk_pixel_x5_pal}] -master_clock clk_pixel_x5_pal -divide_by 1 [get_nets {clk_pixel_x5}]
create_generated_clock -name clk_pixel_x5_sel_ntsc -source [get_nets {clk_pixel_x5_ntsc}] -master_clock clk_pixel_x5_ntsc -divide_by 1 -add [get_nets {clk_pixel_x5}]
create_generated_clock -name clk64_sel_pal -source [get_nets {clk64_pal}] -master_clock clk64_pal -divide_by 1 [get_nets {clk64}]
create_generated_clock -name clk64_sel_ntsc -source [get_nets {clk64_ntsc}] -master_clock clk64_ntsc -divide_by 1 -add [get_nets {clk64}]
create_generated_clock -name clk_sys_pal -source [get_nets {clk64}] -master_clock clk64_sel_pal -divide_by 2 [get_nets {clk_sys}]
create_generated_clock -name clk_sys_ntsc -source [get_nets {clk64}] -master_clock clk64_sel_ntsc -divide_by 2 -add [get_nets {clk_sys}]

# audio_div is 327 in PAL and 342 in NTSC; clk_audio toggles at each terminal count.
create_generated_clock -name clk_audio_pal -source [get_nets {clk_sys}] -master_clock clk_sys_pal -divide_by 656 [get_nets {video_inst/clk_audio}]
create_generated_clock -name clk_audio_ntsc -source [get_nets {clk_sys}] -master_clock clk_sys_ntsc -divide_by 686 -add [get_nets {video_inst/clk_audio}]

set_clock_groups -exclusive -group [get_clocks {clk_pixel_x5_sel_pal clk64_sel_pal clk_sys_pal clk_audio_pal}] -group [get_clocks {clk_pixel_x5_sel_ntsc clk64_sel_ntsc clk_sys_ntsc clk_audio_ntsc}]
set_clock_groups -asynchronous -group [get_clocks {spi_io_clk}] -group [get_clocks {clk clk_pixel_x5_pal clk_pixel_x5_ntsc clk64_pal clk64_ntsc mspi_clk clk_pixel_x5_sel_pal clk_pixel_x5_sel_ntsc clk64_sel_pal clk64_sel_ntsc clk_sys_pal clk_sys_ntsc clk_audio_pal clk_audio_ntsc}]

report_timing -hold -from_clock [all_clocks] -to_clock [all_clocks] -max_paths 100 -max_common_paths 1
report_timing -setup -from_clock [all_clocks] -to_clock [all_clocks] -max_paths 100 -max_common_paths 1
