if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vlog src/*.v tb/*.v
vsim -voptargs=+acc work.tb_SingleCycleCPU
if {![batch_mode]} {
    add wave -r /*
}
run -all
