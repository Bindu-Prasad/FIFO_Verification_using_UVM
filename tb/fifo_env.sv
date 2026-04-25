
	class fifo_env extends uvm_env;
		`uvm_component_utils(fifo_env)

		env_config m_cfg;
		write_agent_top wr_agt_toph;
		read_agent_top rd_agt_toph;
		
		fifo_virtual_sequencer v_seqrh;

		fifo_scoreboard fifo_sbh;
		fifo_reference_model fifo_refh;

		extern function new(string name="fifo_env", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
	endclass

	function fifo_env :: new(string name="fifo_env", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_env :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_config) :: get(this, "", "env_config", m_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the env_config from uvm_config_db")

		if(m_cfg.has_write_agent)
			wr_agt_toph = write_agent_top :: type_id :: create("wr_agt_toph", this);

		if(m_cfg.has_read_agent)
			rd_agt_toph = read_agent_top :: type_id :: create("rd_agt_toph", this);

		if(m_cfg.has_virtual_sequencer)
			v_seqrh = fifo_virtual_sequencer :: type_id :: create("v_seqrh", this);

		if(m_cfg.has_scoreboard)
			fifo_sbh = fifo_scoreboard :: type_id :: create("fifo_sbh", this);

		if(m_cfg.has_reference_model)
			fifo_refh = fifo_reference_model :: type_id :: create("fifo_refh", this);
	endfunction

	function void fifo_env :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		if(m_cfg.has_virtual_sequencer)
			begin
				
				if(m_cfg.has_write_agent)
					begin
						for(int i=0; i<m_cfg.no_of_write_agent;i++)
							v_seqrh.wr_seqrh[i] = wr_agt_toph.wr_agnth[i].seqrh;
					end

				if(m_cfg.has_read_agent)
					begin
						for(int i=0; i<m_cfg.no_of_read_agent;i++)
							v_seqrh.rd_seqrh[i] = rd_agt_toph.rd_agnth[i].seqrh;
					end

			end

		if(m_cfg.has_scoreboard)
			begin
				if(m_cfg.has_write_agent)
					begin
						for(int i=0; i<m_cfg.no_of_write_agent;i++)
							wr_agt_toph.wr_agnth[i].monh.wr_mon_ap.connect(fifo_sbh.wr_af[i].analysis_export);	
					end

				if(m_cfg.has_read_agent)
					begin
						for(int i=0; i<m_cfg.no_of_read_agent;i++)
							rd_agt_toph.rd_agnth[i].monh.rd_mon_ap.connect(fifo_sbh.rd_af[i].analysis_export);	
					end

				if(m_cfg.has_reference_model)
					begin
						if(m_cfg.has_write_agent)
							begin
								for(int i=0; i<m_cfg.no_of_write_agent;i++)
									wr_agt_toph.wr_agnth[i].monh.wr_mon_ap.connect(fifo_refh.wr_af[i].analysis_export);	
								end

						if(m_cfg.has_read_agent)
							begin
								for(int i=0; i<m_cfg.no_of_read_agent;i++)
									rd_agt_toph.rd_agnth[i].monh.rd_mon_ap.connect(fifo_refh.rd_af[i].analysis_export);	
								end

						fifo_refh.ref2sb_ap.connect(fifo_sbh.ref_sb_imp);

					end

			end
	endfunction 
