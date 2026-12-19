# Usage:  make        -> compile + run the testbench
#         make waves  -> open the waveform in GTKWave
#         make clean  -> delete build files
TOP   ?= asu
SRC    = rtl/$(TOP).v
TB     = tb/tb_$(TOP).v

sim: build
	iverilog -g2012 -Wall -o build/$(TOP).out $(TB) $(SRC)
	vvp build/$(TOP).out | tee build/$(TOP).log
	@grep -q "RESULT: PASS" build/$(TOP).log

waves: sim
	gtkwave build/$(TOP).vcd &

build:
	mkdir -p build

clean:
	rm -rf build

.PHONY: sim waves clean
