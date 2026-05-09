
	class read_sequence extends uvm_sequence #(fifo_txn);
		`uvm_object_utils(read_sequence)

		fifo_txn req;

		env_config m_cfg;

		fifo_reg_block rg_blk;

		extern function new(string name="read_sequence");
		extern task body();
	endclass

	function read_sequence :: new(string name="read_sequence");
		super.new(name);
	endfunction

	task read_sequence :: body();

		if(!uvm_config_db #(env_config) :: get(null, get_full_name(), "env_config", m_cfg))
			`uvm_fatal(get_type_name(), "Cannot get m_cfg from uvm_config_db")

		this.rg_blk = m_cfg.rg_blk;

		req = fifo_txn :: type_id :: create("req");
	endtask

	class read_reset_sequence extends read_sequence;
		`uvm_object_utils(read_reset_sequence)

		fifo_txn req;

		extern function new(string name="read_reset_sequence");
		extern task body();
	endclass

	function read_reset_sequence :: new(string name="read_reset_sequence");
		super.new(name);
	endfunction

	task read_reset_sequence :: body();
		super.body();

		start_item(req);
		finish_item(req);
	endtask

	
	class read_random_sequence extends read_sequence;
		`uvm_object_utils(read_random_sequence)

		fifo_txn req;

		extern function new(string name="read_random_sequence");
		extern task body();
	endclass

	function read_random_sequence :: new(string name="read_random_sequence");
		super.new(name);
	endfunction

	task read_random_sequence :: body();
		super.body();

		start_item(req);
		finish_item(req);
	endtask
	
	class read_default_sequence extends read_sequence;
		`uvm_object_utils(read_default_sequence)

		fifo_txn req;

		extern function new(string name="read_default_sequence");
		extern task body();
	endclass

	function read_default_sequence :: new(string name="read_default_sequence");
		super.new(name);
	endfunction

	task read_default_sequence :: body();
		super.body();
		repeat(50)
			`uvm_do_with( req, {read_enb == 1'b1;})
	endtask
	
