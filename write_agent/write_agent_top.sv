
	class write_agent_top extends uvm_env;
		`uvm_component_utils(write_agent_top)

		env_config m_cfg;
		write_agent wr_agnth[];

		extern function new(string name="write_agent_top", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void start_of_simulation_phase(uvm_phase phase);
	endclass

	function write_agent_top :: new(string name ="write_agent_top", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void write_agent_top :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_config)::get(this, "", "env_config", m_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the env_cfg from uvm_config_db")

		wr_agnth = new[m_cfg.no_of_write_agent];

		foreach(wr_agnth[i])
			begin
				wr_agnth[i] = write_agent :: type_id :: create($sformatf("wr_agnth[%0d]", i), this);
				uvm_config_db #(write_agent_config)::set(this, $sformatf("*wr_agnth[%0d]*", i), "write_agent_config", m_cfg.wr_cfg[i]);
			end
		
	endfunction

	function void write_agent_top :: start_of_simulation_phase(uvm_phase phase);
		uvm_top.print_topology();
	endfunction

