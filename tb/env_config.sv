
	class env_config extends uvm_object;
		`uvm_object_utils(env_config)

		bit has_scoreboard;
		bit has_virtual_sequencer;
		bit has_reference_model;
		bit has_reg_model;

		bit has_read_agent;
		bit has_write_agent;

		int no_of_read_agent;
		int no_of_write_agent;

		fifo_reg_block rg_blk;

		fifo_txn xtn;

		write_agent_config wr_cfg[];
		read_agent_config rd_cfg[];

		extern function new(string name ="env_config");
	endclass

	function env_config :: new(string name="env_config");
		super.new(name);
	endfunction
