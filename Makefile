# Usage:  make TOP=asu     -> compile + run one block (asu, johnson, counter4, fsm_id, fifo)
#         make TOP=asu TB=tb/tb_asu_mine.v -> run a block with a different testbench
#         make test        -> run every block listed in DONE
#         make waves  -> open the waveform in GTKWave
#         make clean  -> delete build files
TOP   ?= asu
DONE   = asu counter4 johnson fsm_id fifo uart_tx
SRC    = rtl/$(TOP).v
TB    ?= tb/tb_$(TOP).v

sim: build
	iverilog -g2012 -Wall -o build/$(TOP).out $(TB) $(SRC)
	vvp build/$(TOP).out | tee build/$(TOP).log
	@grep -q "RESULT: PASS" build/$(TOP).log

waves: sim
	gtkwave build/$(TOP).vcd &

test:
	@for t in $(DONE); do $(MAKE) -s sim TOP=$$t || exit 1; done

build:
	mkdir -p build

clean:
	rm -rf build

.PHONY: sim waves clean test
