IVERILOG = iverilog
VVP      = vvp

RTL = rtl/mod_n_counter.v rtl/traffic_light_controller.v

.PHONY: test wave clean

test: sim_counter sim_traffic
	$(VVP) sim_counter
	$(VVP) sim_traffic

sim_counter: rtl/mod_n_counter.v tb/tb_mod_n_counter.v
	$(IVERILOG) -g2012 -o $@ $^

sim_traffic: $(RTL) tb/tb_traffic_light_controller.v
	$(IVERILOG) -g2012 -o $@ $^

wave: test
	gtkwave traffic.vcd

clean:
	rm -f sim_counter sim_traffic traffic.vcd
