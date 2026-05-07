
	class write_agent extends uvm_agent;
		`uvm_component_utils(write_agent)

		write_agent_config wr_cfgh;
		write_driver drvh;
		write_monitor monh;
		write_sequencer seqrh;
		write_subscriber subh; 

		extern function new(string name="write_agent", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
	endclass	

	function write_agent :: new(string name ="write_agent", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void write_agent :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(write_agent_config)::get(this, "", "write_agent_config", wr_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get the write agent config from config_db")

		monh = write_monitor::type_id ::create("monh", this);
	  subh = write_subscriber :: type_id :: create("subh", this);

		if(wr_cfgh.is_active == UVM_ACTIVE)
			begin
				drvh = write_driver :: type_id :: create("drvh", this);
				seqrh = write_sequencer :: type_id :: create("seqrh", this);
			end	
	endfunction

	function void write_agent :: connect_phase(uvm_phase phase);
		super.connect_phase (phase);

		monh.wr_mon_ap.connect(subh.analysis_export);
		//monh.wr_mon_ap.connect(subh.wr_sub_imp);
		if(wr_cfgh.is_active == UVM_ACTIVE)
			begin
				drvh.seq_item_port.connect(seqrh.seq_item_export);
			end
	endfunction



