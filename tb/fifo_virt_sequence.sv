
	class fifo_virtual_sequence extends uvm_sequence #(uvm_sequence_item);
		`uvm_object_utils(fifo_virtual_sequence)

		env_config m_cfgh;
		write_sequencer wr_seqrh[];
		read_sequencer rd_seqrh[];
		fifo_virtual_sequencer v_seqrh;

		fifo_txn xtn, wr_xtn, rd_xtn;

		fifo_reg_block rg_blk;
		uvm_status_e status;	

		extern function new(string name="fifo_virtual_sequence");
		extern task body();
	endclass

	function fifo_virtual_sequence :: new(string name="fifo_virtual_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_sequence :: body();
		if(!uvm_config_db #(env_config)::get(null, get_full_name(), "env_config", m_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get the env_config from uvm_config_db")

		rg_blk = m_cfgh.rg_blk;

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

		repeat(500)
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


	class fifo_virtual_write_read_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_virtual_write_read_sequence)

		 write_random_sequence wr_seqs;
		 read_random_sequence rd_seqs;

		extern function new(string name ="fifo_virtual_write_read_sequence");
		extern task body();
	endclass

	function fifo_virtual_write_read_sequence :: new(string name ="fifo_virtual_write_read_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_write_read_sequence :: body();
		super.body();

		wr_seqs = write_random_sequence :: type_id :: create("wr_seqs");
		rd_seqs = read_random_sequence :: type_id :: create("rd_seqs");

		repeat(500)
			begin
				assert(xtn.randomize() with {
								if(no_of_xtn<20)
								{rst_n == 1'b1;
								chip_sel == 1'b1;
								reg_sel == 1'b0;
								read_enb == 1'b0;
					 			write_enb == 1'b1;}
								else if (no_of_xtn<50)
								{
								write_enb dist { 0:= 85, 1:= 15};
								read_enb == 1'b1;
								chip_sel == 1'b1;
								reg_sel == 1'b0;
								rst_n == 1'b1;}
								else 
								{
								write_enb dist {0:=50, 1:=50};
								read_enb dist {0:=50, 1:= 50};
								chip_sel dist { 0:= 50, 1:=50};
								reg_sel dist {0:= 70, 1:= 30};
								rst_n dist { 0:= 3, 1:=97}; }
								});
				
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


	class fifo_virtual_register_read_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_virtual_register_read_sequence)

		 write_random_sequence wr_seqs;
		 read_random_sequence rd_seqs;

		extern function new(string name ="fifo_virtual_register_read_sequence");
		extern task body();
	endclass

	function fifo_virtual_register_read_sequence :: new(string name ="fifo_virtual_register_read_sequence");
		super.new(name);
	endfunction

	task fifo_virtual_register_read_sequence :: body();
		super.body();

		wr_seqs = write_random_sequence :: type_id :: create("wr_seqs");
		rd_seqs = read_random_sequence :: type_id :: create("rd_seqs");

		repeat(500)
			begin
				assert(xtn.randomize() with {
								if(no_of_xtn<20)
								{rst_n == 1'b1;
								chip_sel == 1'b1;
								reg_sel == 1'b0;
								read_enb == 1'b0;
					 			write_enb == 1'b1;}
								else if (no_of_xtn<300)
								{
								write_enb dist { 0:= 30, 1:= 70};
								read_enb dist { 0:= 15, 1:=85};
								chip_sel == 1'b1;
								reg_sel dist {0:=15, 1:=85};
								reg_addr dist {4:=20,  8:=10, 12:=10, 16:=40, 20:=20, 30:=10};
								rst_n == 1'b1;}
								else if (no_of_xtn <400)
								{
								write_enb dist { 0:= 30, 1:= 70};
								read_enb dist { 0:= 40, 1:=60};
								chip_sel == 1'b1;
								reg_sel dist {0:=35, 1:=65};
								reg_addr dist {4:=20,  8:=10, 12:=10, 16:=40, 30:=20};
								rst_n == 1'b1;}
								else
								{
								write_enb dist {0:=50, 1:=50};
								read_enb dist {0:=50, 1:= 50};
								chip_sel dist { 0:= 50, 1:=50};
								reg_sel dist {0:= 70, 1:= 30};
								rst_n dist { 0:= 50, 1:=50}; }
								});
				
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

	class fifo_disable_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_disable_sequence)

		 write_random_sequence wr_seqs;
		 read_random_sequence rd_seqs;

		extern function new(string name ="fifo_disable_sequence");
		extern task body();
	endclass

	function fifo_disable_sequence :: new(string name ="fifo_disable_sequence");
		super.new(name);
	endfunction

	task fifo_disable_sequence :: body();
		super.body();

		wr_seqs = write_random_sequence :: type_id :: create("wr_seqs");
		rd_seqs = read_random_sequence :: type_id :: create("rd_seqs");

		repeat(300)
			begin
				assert(xtn.randomize() with {
								read_enb dist {0:=90, 1:= 10};
								chip_sel dist { 0:= 90, 1:=10};
								reg_sel dist {0:= 50, 1:= 50};
								rst_n dist { 0:= 90, 1:=10 };
								reg_addr dist {0:= 20, 4:=20,  8:=20, 12:=20, 16:=20, 20:=20};
								});
				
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


	class fifo_builtin_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_builtin_sequence)

		 uvm_reg_hw_reset_seq rst_seq;
		 uvm_reg_bit_bash_seq bash_seq;
		 uvm_reg_access_seq acc_seq;

		extern function new(string name ="fifo_builtin_sequence");
		extern task body();
	endclass

	function fifo_builtin_sequence :: new(string name ="fifo_builtin_sequence");
		super.new(name);
	endfunction

	task fifo_builtin_sequence :: body();
		super.body();

		rst_seq = uvm_reg_hw_reset_seq :: type_id :: create("rst_seq");
		bash_seq = uvm_reg_bit_bash_seq :: type_id :: create("bash_seq");
		acc_seq = uvm_reg_access_seq :: type_id :: create("acc_seq");

		rst_seq.model = rg_blk;
		rst_seq.start(m_sequencer);
		`uvm_info(get_type_name(), $sformatf("The Register Values in Register Block is \n %s", rg_blk.sprint()), UVM_LOW)

		bash_seq.model = rg_blk;
		bash_seq.start(wr_seqrh[0]);

		acc_seq.model = rg_blk;
		acc_seq.start(wr_seqrh[0]);

	endtask


	class fifo_ral_frontdoor_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_ral_frontdoor_sequence)


		bit [7:0] full_rg;
		bit [7:0] empty_rg;
		
		extern function new(string name ="fifo_ral_frontdoor_sequence");
		extern task body();
	endclass

	function fifo_ral_frontdoor_sequence :: new(string name ="fifo_ral_frontdoor_sequence");
		super.new(name);
	endfunction

	task fifo_ral_frontdoor_sequence :: body();
		super.body();

		rg_blk.full_lvl_rg.write(status, 8'h02, UVM_FRONTDOOR);
		rg_blk.empty_lvl_rg.write(status, 8'h0E, UVM_FRONTDOOR);

		rg_blk.full_lvl_rg.read(status, full_rg, UVM_FRONTDOOR);
		rg_blk.empty_lvl_rg.read(status, empty_rg, UVM_FRONTDOOR);
	endtask


	class fifo_default_sequence extends fifo_virtual_sequence;
		`uvm_object_utils(fifo_default_sequence)

		write_default_sequence wr_seqs;

		extern function new(string name ="fifo_default_sequence");
		extern task body();
	endclass

	function fifo_default_sequence :: new(string name ="fifo_default_sequence");
		super.new(name);
	endfunction

	task fifo_default_sequence :: body();
		super.body();

		wr_seqs = write_default_sequence :: type_id :: create("wr_seqs");

		begin
			for(int i=0; i<m_cfgh.no_of_write_agent; i++)
				wr_seqs.start(wr_seqrh[i]);
		end



	endtask



