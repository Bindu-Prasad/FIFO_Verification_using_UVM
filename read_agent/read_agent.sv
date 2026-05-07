
	class read_agent extends uvm_agent;
		`uvm_component_utils(read_agent)

		read_agent_config rd_cfg;
		read_driver drvh;
		read_monitor monh;
		read_sequencer seqrh;
		read_subscriber subh; 

		extern function new(string name="read_agent", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
	endclass	

	function read_agent :: new(string name ="read_agent", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void read_agent :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(read_agent_config)::get(this, "", "read_agent_config", rd_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the read agent config from config_db")

		monh = read_monitor::type_id ::create("monh", this);
	  subh = read_subscriber :: type_id :: create("subh", this);

		if(rd_cfg.is_active == UVM_ACTIVE)
			begin
				drvh = read_driver :: type_id :: create("drvh", this);
				seqrh = read_sequencer :: type_id :: create("seqrh", this);
			end	
	endfunction

	function void read_agent :: connect_phase(uvm_phase phase);
		super.connect_phase (phase);

		monh.rd_mon_ap.connect(subh.analysis_export);

		if(rd_cfg.is_active == UVM_ACTIVE)
			begin
				drvh.seq_item_port.connect(seqrh.seq_item_export);
			end
	endfunction


