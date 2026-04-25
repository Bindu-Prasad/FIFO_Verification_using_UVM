
	class fifo_base_test extends uvm_test;
		`uvm_component_utils(fifo_base_test)

		bit has_scoreboard =1;
		bit has_virtual_sequencer=1;
		bit has_reference_model=1;

		bit has_read_agent=1;
		bit has_write_agent=1;

		int no_of_read_agent=1;
		int no_of_write_agent=1;

		write_agent_config wr_cfg[];
		read_agent_config rd_cfg[];

		fifo_env env_h;
		env_config m_cfg;

		extern function new(string name="fifo_base_test", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void config_tb();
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

						if(!uvm_config_db #(virtual fifo_interface)::get(this, "", "fifo_interface", wr_cfg[i].fifo_intf))
							`uvm_fatal(get_type_name(), "Cannot get the fifo_interface from uvm_config db")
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

						if(!uvm_config_db #(virtual fifo_interface)::get(this, "", "fifo_interface", rd_cfg[i].fifo_intf))
							`uvm_fatal(get_type_name(), "Cannot get the fifo_interface from uvm_config db")
						rd_cfg[i].is_active = UVM_ACTIVE;
						m_cfg.rd_cfg[i] = rd_cfg[i];
					end
			end

		m_cfg.has_scoreboard =has_scoreboard;
		m_cfg.has_virtual_sequencer=has_virtual_sequencer;
		m_cfg.has_reference_model=has_reference_model;

		m_cfg.has_read_agent=has_read_agent;
		m_cfg.has_write_agent=has_write_agent;

		m_cfg.no_of_read_agent=no_of_read_agent;
		m_cfg.no_of_write_agent=no_of_write_agent;

	endfunction

	function void  fifo_base_test :: build_phase(uvm_phase phase);

		m_cfg = env_config :: type_id :: create("m_cfg");
		config_tb();

		super.build_phase(phase);

		env_h = fifo_env :: type_id :: create("env_h", this);
		
		uvm_config_db #(env_config) :: set(this, "*", "env_config", m_cfg);
	endfunction
