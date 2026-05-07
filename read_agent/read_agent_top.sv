
	class read_agent_top extends uvm_env;
		`uvm_component_utils(read_agent_top)

		env_config m_cfg;
		read_agent rd_agnth[];

		extern function new(string name="read_agent_top", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
	endclass

	function read_agent_top :: new(string name ="read_agent_top", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void read_agent_top :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_config)::get(this, "", "env_config", m_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the env_cfg from uvm_config_db")

		rd_agnth = new[m_cfg.no_of_read_agent];

		foreach(rd_agnth[i])
			begin
				rd_agnth[i] = read_agent :: type_id :: create($sformatf("rd_agnth[%0d]", i), this);
				uvm_config_db #(read_agent_config)::set(this, $sformatf("*rd_agnth[%0d]*", i), "read_agent_config", m_cfg.rd_cfg[i]);
			end
		
	endfunction
