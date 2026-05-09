
	class fifo_base_test extends uvm_test;
		`uvm_component_utils(fifo_base_test)

		bit has_scoreboard =1;
		bit has_virtual_sequencer=1;
		bit has_reference_model=1;
		bit has_reg_model =1;

		bit has_read_agent=1;
		bit has_write_agent=1;

		int no_of_read_agent=1;
		int no_of_write_agent=1;

		write_agent_config wr_cfg[];
		read_agent_config rd_cfg[];

		fifo_env env_h;
		env_config m_cfg;

		fifo_reg_block rg_blk;

		//callbacks
		fifo_monitor_callback rd_mon_cb;
		fifo_monitor_callback wr_mon_cb;

		extern function new(string name="fifo_base_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void config_tb();
		extern function void connect_phase(uvm_phase phase);
	endclass

	function fifo_base_test :: new(string name="fifo_base_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_base_test :: config_tb();
		if(has_write_agent)
			begin
				wr_cfg = new[no_of_write_agent];
				m_cfg.wr_cfg = new[no_of_write_agent];

				foreach(wr_cfg[i])
					begin
						wr_cfg[i] = write_agent_config :: type_id :: create($sformatf("wr_cfg[%0d]", i));

						if(!uvm_config_db #(virtual write_interface)::get(this, "", "write_interface", wr_cfg[i].write_intf))
							`uvm_fatal(get_type_name(), "Cannot get the write_interface from uvm_config db")
						wr_cfg[i].is_active = UVM_ACTIVE;
						m_cfg.wr_cfg[i] = wr_cfg[i];
					end
			end

		if(has_read_agent)
			begin
				rd_cfg = new[no_of_read_agent];
				m_cfg.rd_cfg = new[no_of_read_agent];

				foreach(rd_cfg[i])
					begin
						rd_cfg[i] = read_agent_config :: type_id :: create($sformatf("rd_cfg[%0d]", i));

						if(!uvm_config_db #(virtual read_interface)::get(this, "", "read_interface", rd_cfg[i].read_intf))
							`uvm_fatal(get_type_name(), "Cannot get the read_interface from uvm_config db")
						rd_cfg[i].is_active = UVM_ACTIVE;
						m_cfg.rd_cfg[i] = rd_cfg[i];
					end
			end

		m_cfg.has_scoreboard =has_scoreboard;
		m_cfg.has_virtual_sequencer=has_virtual_sequencer;
		m_cfg.has_reference_model=has_reference_model;
		m_cfg.has_reg_model = has_reg_model;

		m_cfg.has_read_agent=has_read_agent;
		m_cfg.has_write_agent=has_write_agent;

		m_cfg.no_of_read_agent=no_of_read_agent;
		m_cfg.no_of_write_agent=no_of_write_agent;

	endfunction

	function void  fifo_base_test :: build_phase(uvm_phase phase);

		m_cfg = env_config :: type_id :: create("m_cfg");

		if(has_reg_model)
			begin
				uvm_reg :: include_coverage("*", UVM_CVR_ALL);

				rg_blk = fifo_reg_block :: type_id :: create("rg_blk");
				rg_blk.build();

				m_cfg.rg_blk = this.rg_blk;
			end

		config_tb();

		super.build_phase(phase);

		env_h = fifo_env :: type_id :: create("env_h", this);
		
		uvm_config_db #(env_config) :: set(this, "*", "env_config", m_cfg);
	endfunction

	function void fifo_base_test :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		wr_mon_cb = new("wr_mon_cb");
		rd_mon_cb = new("rd_mon_cb");

		uvm_callbacks#(write_monitor, fifo_monitor_callback)::add(env_h.wr_agt_toph.wr_agnth[0].monh, wr_mon_cb);
	  uvm_callbacks#(read_monitor, fifo_monitor_callback) :: add(env_h.rd_agt_toph.rd_agnth[0].monh, rd_mon_cb);

		uvm_callbacks #(write_monitor, monitor_callback)::display;
	  uvm_callbacks #(read_monitor, monitor_callback)::display;	
	endfunction

	class reset_test extends fifo_base_test;
		`uvm_component_utils(reset_test)

		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="reset_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function reset_test :: new(string name ="reset_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void reset_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task reset_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");
			rst_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask

	class random_test extends fifo_base_test;
		`uvm_component_utils(random_test)

		fifo_virtual_random_sequence v_seqs;
		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="random_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function random_test :: new(string name ="random_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void random_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task random_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");
			v_seqs = fifo_virtual_random_sequence :: type_id :: create("v_seqs");

			rst_seqs.start(env_h.v_seqrh);
			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask

	class fifo_write_read_test extends fifo_base_test;
		`uvm_component_utils(fifo_write_read_test)

		fifo_virtual_write_read_sequence v_seqs;
		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="fifo_write_read_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function fifo_write_read_test :: new(string name ="fifo_write_read_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_write_read_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task fifo_write_read_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");
			v_seqs = fifo_virtual_write_read_sequence :: type_id :: create("v_seqs");

			rst_seqs.start(env_h.v_seqrh);
			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask


	class fifo_register_read_test extends fifo_base_test;
		`uvm_component_utils(fifo_register_read_test)

		fifo_virtual_register_read_sequence v_seqs;
		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="fifo_register_read_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function fifo_register_read_test :: new(string name ="fifo_register_read_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_register_read_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task fifo_register_read_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");
			v_seqs = fifo_virtual_register_read_sequence :: type_id :: create("v_seqs");

			rst_seqs.start(env_h.v_seqrh);
			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask


	class fifo_disable_test extends fifo_base_test;
		`uvm_component_utils(fifo_disable_test)

		fifo_disable_sequence v_seqs;
		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="fifo_disable_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function fifo_disable_test :: new(string name ="fifo_disable_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_disable_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task fifo_disable_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");
			v_seqs = fifo_disable_sequence :: type_id :: create("v_seqs");

			rst_seqs.start(env_h.v_seqrh);
			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask


	class fifo_builtin_seq_test extends fifo_base_test;
		`uvm_component_utils(fifo_builtin_seq_test)

		fifo_builtin_sequence v_seqs;
		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="fifo_builtin_seq_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function fifo_builtin_seq_test :: new(string name ="fifo_builtin_seq_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_builtin_seq_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task fifo_builtin_seq_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			v_seqs = fifo_builtin_sequence :: type_id :: create("v_seqs");
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");

			rst_seqs.start(env_h.v_seqrh);
			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask


	class fifo_ral_frontdoor_test extends fifo_base_test;
		`uvm_component_utils(fifo_ral_frontdoor_test)

		fifo_default_sequence v_seqs;
		fifo_virtual_reset_sequence rst_seqs;

		extern function new(string name ="fifo_ral_frontdoor_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function fifo_ral_frontdoor_test :: new(string name ="fifo_ral_frontdoor_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_ral_frontdoor_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	task fifo_ral_frontdoor_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			v_seqs = fifo_default_sequence :: type_id :: create("v_seqs");
			rst_seqs = fifo_virtual_reset_sequence :: type_id :: create("rst_seqs");

			rst_seqs.start(env_h.v_seqrh);
			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask


	class fifo_default_sequence_test extends fifo_base_test;
		`uvm_component_utils(fifo_default_sequence_test)

		fifo_default_sequence v_seqs;

		extern function new(string name ="fifo_default_sequence_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void end_of_elaboration_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
	endclass

	function fifo_default_sequence_test :: new(string name ="fifo_default_sequence_test", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_default_sequence_test :: build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction 

	function void fifo_default_sequence_test :: end_of_elaboration_phase(uvm_phase phase);
		uvm_config_db #(uvm_object_wrapper)::set(null, "uvm_test_top.env_h.rd_agt_toph.rd_agnth[0].seqrh.run_phase", "default_sequence", read_default_sequence::get_type());
	endfunction

	task fifo_default_sequence_test :: run_phase(uvm_phase phase);
		phase.raise_objection(this);
			begin
			v_seqs = fifo_default_sequence :: type_id :: create("v_seqs");

			v_seqs.start(env_h.v_seqrh);
			end
			#100000;
		phase.drop_objection(this);
	endtask
