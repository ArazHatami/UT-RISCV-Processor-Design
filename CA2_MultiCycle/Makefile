TOP_TB      ?= tb_MultiCycleCPU
SRC_FILES    = $(wildcard src/*.v)
TB_FILES     = $(wildcard tb/*.v)
SIM_OUT      = sim.vvp

.PHONY: all sim modelsim clean

all: sim

sim:
	iverilog -g2012 -s $(TOP_TB) -o $(SIM_OUT) $(SRC_FILES) $(TB_FILES)
	vvp $(SIM_OUT)

modelsim:
	vsim -c -do "do run.do; quit -f"

clean:
	rm -rf work $(SIM_OUT) *.vcd transcript vsim.wlf modelsim.ini
