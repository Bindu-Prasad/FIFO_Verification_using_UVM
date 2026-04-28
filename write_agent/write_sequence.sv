
	class write_sequence extends uvm_sequence #(fifo_txn);
		`uvm_object_utils(write_sequence)

//		fifo_txn req;

		env_config m_cfg;

		fifo_reg_block rg_blk;

		extern function new(string name="write_sequence");
		extern  task body();
	endclass

	function write_sequence :: new(string name="write_sequence");
		super.new(name);
	endfunction

	task write_sequence :: body();
		if(!uvm_config_db #(env_config) :: get(null, get_full_name(), "env_config", m_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the uvm_config_db from uvm_config_db")

			this.rg_blk = m_cfg.rg_blk;

//			req = fifo_txn :: type_id :: create("req");
	endtask

	class write_reset_sequence extends write_sequence;
		`uvm_object_utils(write_reset_sequence)

		fifo_txn req;

		extern function new(string name ="write_reset_sequence");
		extern task body();
	endclass

	function write_reset_sequence :: new(string name="write_reset_sequence");
		super.new(name);
	endfunction

	task write_reset_sequence :: body();
		super.body();

		req = fifo_txn :: type_id :: create("req");

		start_item(req);
		if(!req.randomize())
			`uvm_fatal(get_type_name(), "Cannot Randomize the write txn")
		finish_item(req);
	endtask

	/*
	class write_random_sequence extends write_sequence;
		`uvm_object_utils(write_random_sequence)

		extern function new(string name="write_random_sequence");
		extern task body();
	endclass

	function write_random_sequence :: new(string name="write_random_sequence");
		super.new(name);
	endfunction

	task write_random_sequence :: body();
		super.body();

	endtask
	*/

