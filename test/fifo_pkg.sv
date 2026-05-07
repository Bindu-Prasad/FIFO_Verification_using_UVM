
	package fifo_pkg;

		import uvm_pkg::*;

		`include "uvm_macros.svh"

		`include "fifo_txn.sv"

		`include "reg_int_file.sv"
		`include "reg_block.sv"
		`include "adapter.sv"
		
		`include "read_agent_config.sv"
		`include "write_agent_config.sv"
		`include "env_config.sv"

		`include "monitor_callback.sv"

		`include "read_sequence.sv"
		`include "read_subscriber.sv"
		`include "read_sequencer.sv"
		`include "read_monitor.sv"
		`include "read_driver.sv"
		`include "read_agent.sv"
		`include "read_agent_top.sv"

		`include "write_sequence.sv"
		`include "write_subscriber.sv"
		`include "write_sequencer.sv"
		`include "write_monitor.sv"
		`include "write_driver.sv"
		`include "write_agent.sv"
		`include "write_agent_top.sv"

		`include "fifo_virt_sequencer.sv"

		`include "fifo_ref_mod.sv"
		`include "fifo_sb.sv"
		`include "fifo_env.sv"

		`include "fifo_virt_sequence.sv"
		`include "fifo_test.sv"

	endpackage
