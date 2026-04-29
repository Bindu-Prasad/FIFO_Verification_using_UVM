
	class fifo_virtual_sequence extends uvm_sequence #(uvm_sequence_item);
		`uvm_object_utils(fifo_virtual_sequence)

		env_config m_cfgh;
		write_sequencer wr_seqrh[];
		read_sequencer rd_seqrh[];
		fifo_virtual_sequencer v_seqrh;

		fifo_txn xtn, wr_xtn, rd_xtn;

		extern function new(string name="fifo_virtual_sequence");
		extern task body();
	endclass

	function fifo_virtual_sequence :: new(string name="fifo_virtual_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_sequence :: body();
		if(!uvm_config_db #(env_config)::get(null, get_full_name(), "env_config", m_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get the env_config from uvm_config_db")

		wr_seqrh = new[m_cfgh.no_of_write_agent];
		rd_seqrh = new[m_cfgh.no_of_read_agent];

		assert($cast(v_seqrh, m_sequencer))
		else
			`uvm_fatal(get_type_name(), "m_sequencer casting failed")

		foreach(wr_seqrh[i])
			this.wr_seqrh[i] = v_seqrh.wr_seqrh[i];

		foreach(rd_seqrh[i])
			this.rd_seqrh[i] = v_seqrh.rd_seqrh[i];

		xtn = fifo_txn :: type_id :: create("xtn");

	endtask

	class fifo_virtual_reset_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_virtual_reset_sequence)

		 write_reset_sequence wr_seqs;
		 read_reset_sequence rd_seqs;

		extern function new(string name ="fifo_virtual_reset_sequence");
		extern task body();
	endclass

	function fifo_virtual_reset_sequence :: new(string name ="fifo_virtual_reset_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_reset_sequence :: body();
		super.body();

		wr_seqs = write_reset_sequence :: type_id :: create("wr_seqs");
		rd_seqs = read_reset_sequence :: type_id :: create("rd_seqs");

		repeat(1)
			begin
				assert(xtn.randomize() with {rst_n == 0;});
				
				//wr_xtn = xtn;
				$cast(rd_xtn, xtn.clone());
				$cast(wr_xtn, xtn.clone());

				fork
					begin
						wr_seqs.req = wr_xtn;
						for(int i=0; i<m_cfgh.no_of_write_agent; i++)
							wr_seqs.start(wr_seqrh[i]);
					end
					begin
						rd_seqs.req = rd_xtn;
						for(int i=0; i<m_cfgh.no_of_read_agent;i++)
							rd_seqs.start(rd_seqrh[i]);
					end	
				join
			end
	endtask


	class fifo_virtual_random_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_virtual_random_sequence)

		 write_random_sequence wr_seqs;
		 read_random_sequence rd_seqs;

		extern function new(string name ="fifo_virtual_random_sequence");
		extern task body();
	endclass

	function fifo_virtual_random_sequence :: new(string name ="fifo_virtual_random_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_random_sequence :: body();
		super.body();

		wr_seqs = write_random_sequence :: type_id :: create("wr_seqs");
		rd_seqs = read_random_sequence :: type_id :: create("rd_seqs");

		repeat(300)
			begin
				assert(xtn.randomize());

				
				$cast(rd_xtn, xtn.clone());
				$cast(wr_xtn, xtn.clone());

				fork
					begin
						wr_seqs.req = wr_xtn;
						for(int i=0; i<m_cfgh.no_of_write_agent; i++)
							wr_seqs.start(wr_seqrh[i]);
					end
					begin
						rd_seqs.req = rd_xtn;
						for(int i=0; i<m_cfgh.no_of_read_agent;i++)
							rd_seqs.start(rd_seqrh[i]);
					end	
				join
			end
	endtask
