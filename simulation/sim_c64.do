set current_dir [file normalize [pwd]]
if {[file exists [file join $current_dir sim_c64.do]]} {
    set script_dir $current_dir
} elseif {[file exists [file join $current_dir simulation sim_c64.do]]} {
    set script_dir [file join $current_dir simulation]
} elseif {[file exists [info script]]} {
    set script_dir [file dirname [file normalize [info script]]]
} else {
    error "Run this script from the repository root or simulation directory."
}
set script_dir [file normalize $script_dir]
cd $script_dir
if {![file exists "./sim"]} {
    file mkdir "./sim"
}
cd "./sim"
file copy -force [file join $script_dir .. src misc c64_xml.hex] c64_xml.hex

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

vlog -work work -sv -sv17compat "../../tb/prim_sim.v" \
"../../tb/sdram64_model.sv"

vlog -work work -sv -sv17compat \
"../../src/c1541/mist_sd_card.sv" \
"../../src/gen_uart.v" \
"../../src/gowin_dpb/gowin_dpb_track_buffer_b.v" \
"../../src/gowin_dpb/gowin_dpb_trkbuf.v" \
"../../src/gowin_dpb/sector_dpram.v" \
"../../src/hdmi/audio_clock_regeneration_packet.sv" \
"../../src/hdmi/audio_info_frame.sv" \
"../../src/hdmi/audio_sample_packet.sv" \
"../../src/hdmi/auxiliary_video_information_info_frame.sv" \
"../../src/hdmi/hdmi.sv" \
"../../src/hdmi/packet_assembler.sv" \
"../../src/hdmi/packet_picker.sv" \
"../../src/hdmi/serializer.sv" \
"../../src/hdmi/source_product_description_info_frame.sv" \
"../../src/hdmi/tmds_channel.sv" \
"../../src/misc/flash_dspi.v" \
"../../src/misc/hid.v" \
"../../src/misc/mcu_spi.v" \
"../../src/misc/osd_u8g2.v" \
"../../src/misc/scandoubler.v" \
"../../src/misc/sd_card.v" \
"../../src/misc/sd_rw.v" \
"../../src/misc/sdcmd_ctrl.v" \
"../../src/misc/sysctrl.v" \
"../../src/misc/video.v" \
"../../src/misc/video_analyzer.v" \
"../../src/misc/ws2812.v" \
"../../src/mos6526.v" \
"../../src/sdram8.v" \
"../../src/sid/sid_dac.sv" \
"../../src/sid/sid_envelope.sv" \
"../../src/sid/sid_filter.sv" \
"../../src/sid/sid_tables.sv" \
"../../src/sid/sid_top.sv" \
"../../src/sid/sid_voice.sv" \
"../../src/tang/tn20k/cartridge.sv" \
"../../src/tang/tn20k/loader_sd_card.sv" \
"../../src/tang/tn20k/reu.v" \
"../../src/uart6551/io_fifo.v" \
"../../src/uart6551/uart_6551.v"

vcom -work work -2008 -autoorder -explicit \
"../../src/c1530.vhd" \
"../../src/c1541/c1541_logic.vhd" \
"../../src/c1541/c1541_sd.vhd" \
"../../src/c1541/gcr_floppy.vhd" \
"../../src/c1541/via6522.vhd" \
"../../src/c64_midi.vhd" \
"../../src/cpu_6510.vhd" \
"../../tb/fifo_sc_hs_sim.vhd" \
"../../src/fpga64_buslogic.vhd" \
"../../src/fpga64_keyboard.vhd" \
"../../src/fpga64_rgbcolor.vhd" \
"../../src/fpga64_sid_iec.vhd" \
"../../src/gowin_prom/gowin_prom_basic.vhd" \
"../../src/gowin_prom/gowin_prom_chargen.vhd" \
"../../src/gowin_rpll/gowin_rpll_flash.vhd" \
"../../src/gowin_sdpb/gowin_sdpb_kernal_8k.vhd" \
"../../src/gowin_sp/gowin_sp_2k.vhd" \
"../../src/gowin_sp/gowin_sp_8k.vhd" \
"../../src/gowin_sp/gowin_sp_cram.vhd" \
"../../src/t65/T65.vhd" \
"../../src/t65/T65_ALU.vhd" \
"../../src/t65/T65_MCode.vhd" \
"../../src/t65/T65_Pack.vhd" \
"../../src/tang/tn20k/c64nano.vhd" \
"../../src/uart6551/BaudRate.vhd" \
"../../src/video_vicII_656x.vhd" \
"../../tb/c64_tb.vhd"

vlog -work work -sv -sv17compat "../../tb/c64_tb_top.v"

vsim -voptargs=+acc work.c64_tb_top

if {![batch_mode]} {
    view wave
    add wave -r /*

    quietly WaveActivateNextPane {} 0

    configure wave -namecolwidth 420
    configure wave -valuecolwidth 110
    configure wave -justifyvalue left
    configure wave -signalnamewidth 0
    configure wave -snapdistance 10
    configure wave -datasetprefix 0
    configure wave -rowmargin 4
    configure wave -childrowmargin 2
    configure wave -gridoffset 0
    configure wave -gridperiod 1
    configure wave -griddelta 40
    configure wave -timeline 0
    configure wave -timelineunits ns
    update
    WaveRestoreZoom {0ns} {2000ns}
}

quietly set StdArithNoWarnings 1
quietly set NumericStdNoWarnings 1

run 10 ms
