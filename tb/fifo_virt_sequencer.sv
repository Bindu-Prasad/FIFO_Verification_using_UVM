
	class fifo_virtual_sequencer extends uvm_sequencer #(uvm_sequence_item);
		`uvm_component_utils(fifo_virtual_sequencer)

		read_sequencer rd_seqrh[];
		write_sequencer wr_seqrh[];

		env_config m_cfgh;

		extern function new(string name="fifo_virtual_sequencer", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
	endclass

	function fifo_virtual_sequencer :: new(string name="fifo_virtual_sequencer", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_virtual_sequencer :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_config) :: get(this, "", "env_config", m_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get the env_config from uvm_config_db")

		rd_seqrh = new[m_cfgh.no_of_read_agent];
		wr_seqrh = new[m_cfgh.no_of_write_agent];
	endfunction
