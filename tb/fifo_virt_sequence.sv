
	class fifo_virtual_sequence extends uvm_sequence #(uvm_sequence_item);
		`uvm_object_utils(fifo_virtual_sequence)

		env_config m_cfgh;
		write_sequencer wr_seqrh[];
		read_sequencer rd_seqrh[];
		fifo_virtual_sequencer v_seqrh;

		extern function new(string name="fifo_virtual_sequence");
		extern task body();
	endclass

	function fifo_virtual_sequence :: new(string name="fifo_virtual_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_sequence :: body();
		super.body();
		if(!uvm_config_db #(env_config)::get(null, "", "env_config", m_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get the env_config from uvm_config_db")

		wr_seqrh = new[m_cfgh.no_of_write_agent];
		rd_seqrh = new[m_cfgh.no_of_read_agent];

		assert($cast(m_sequencer, v_seqrh))
		else
			`uvm_fatal(get_type_name(), "m_sequencer casting failed")

		foreach(wr_seqrh[i])
			this.wr_seqrh[i] = v_seqrh.wr_seqrh[i];

		foreach(rd_seqrh[i])
			this.rd_seqrh[i] = v_seqrh.rd_seqrh[i];
	endtask
