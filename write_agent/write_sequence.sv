
	class write_sequence extends uvm_sequence #(fifo_txn);
		`uvm_object_utils(write_sequence)

		fifo_txn req;

		env_config m_cfg;

		uvm_status_e status;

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

			req = fifo_txn :: type_id :: create("req");
	endtask

	class write_reset_sequence extends write_sequence;
		`uvm_object_utils(write_reset_sequence)

		fifo_txn req;

		logic ctrl_reg;
		logic [5:0] status_reg ;
		logic [3:0] af_reg, ae_reg;
		logic [7:0] d_reg;
		logic [4:0] cnt_reg;
		logic [7:0] mem_data[16];

		extern function new(string name ="write_reset_sequence");
		extern task body();
	endclass

	function write_reset_sequence :: new(string name="write_reset_sequence");
		super.new(name);
	endfunction

	task write_reset_sequence :: body();
		super.body();
		
		this.rg_blk.ctrl_rg.write(status, 1'h1, .path(UVM_BACKDOOR));
		this.rg_blk.status_rg.write(status, 6'h35, .path(UVM_BACKDOOR));
		this.rg_blk.full_lvl_rg.write(status, 4'h3, .path(UVM_BACKDOOR));
		this.rg_blk.empty_lvl_rg.write(status, 4'hB, .path(UVM_BACKDOOR));
		this.rg_blk.data_rg.write(status, 8'hFF, .path(UVM_BACKDOOR));
		this.rg_blk.count_rg.write(status, 5'h1F, .path(UVM_BACKDOOR));

		for(int i=0; i<16; i++)
			this.rg_blk.mem.write(status, i, 8'hFF, .path(UVM_BACKDOOR), .map(rg_blk.reg_write_map));


		for(int i=0; i<16; i++)
			begin
				this.rg_blk.mem.read(status, i, mem_data[i], .path(UVM_BACKDOOR));
			end
			
		`uvm_info(get_type_name(), $sformatf("The Values of memory are %p", mem_data), UVM_LOW)

		start_item(req);
		finish_item(req);

		#2000;

		this.rg_blk.ctrl_rg.read(status, ctrl_reg, .path(UVM_BACKDOOR));
		this.rg_blk.status_rg.read(status, status_reg, .path(UVM_BACKDOOR));
		this.rg_blk.full_lvl_rg.read(status, af_reg, .path(UVM_BACKDOOR));
		this.rg_blk.empty_lvl_rg.read(status, ae_reg, .path(UVM_BACKDOOR));
		this.rg_blk.data_rg.read(status, d_reg, .path(UVM_BACKDOOR));
		this.rg_blk.count_rg.read(status, cnt_reg, .path(UVM_BACKDOOR));

		for(int i=0; i<16; i++)
			begin
				this.rg_blk.mem.read(status, i, mem_data[i], .path(UVM_BACKDOOR));
			end

		`uvm_info(get_type_name(), $sformatf("\nThe Values of the register are \n Ctrl_reg -- %0h \n Status_reg --%0h \n Full_level_reg --%0h \n Empty_Level_reg--%0h \n Data_Reg --%0h \n Fifo_count_Reg -- %0h\n", ctrl_reg, status_reg, af_reg, ae_reg, d_reg, cnt_reg), UVM_LOW)

		`uvm_info(get_type_name(), $sformatf("The Values of memory are %p", mem_data), UVM_LOW)

	endtask

	
	class write_random_sequence extends write_sequence;
		`uvm_object_utils(write_random_sequence)

		fifo_txn req;

		extern function new(string name="write_random_sequence");
		extern task body();
	endclass

	function write_random_sequence :: new(string name="write_random_sequence");
		super.new(name);
	endfunction

	task write_random_sequence :: body();
		super.body();

		start_item(req);
		finish_item(req);

	endtask
	

	class write_default_sequence extends write_sequence;
		`uvm_object_utils(write_default_sequence)

		fifo_txn req;

		int no_of_trans=0;

		extern function new(string name="write_default_sequence");
		extern task body();
	endclass

	function write_default_sequence :: new(string name="write_default_sequence");
		super.new(name);
	endfunction

	task write_default_sequence :: body();
		super.body();

		repeat(50)
			begin
				`uvm_do_with( req, { if (no_of_trans == 0)
													rst_n == 0;
												else
													{ rst_n ==1;
														req.chip_sel ==1;}
														})
				no_of_trans++;
			end
	endtask
	

