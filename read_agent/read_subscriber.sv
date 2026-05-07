
	class read_subscriber extends uvm_subscriber #(fifo_txn);
		`uvm_component_utils(read_subscriber)

		//uvm_analysis_imp #(fifo_txn, read_subscriber) rd_sub_imp;
		fifo_txn rd_cov_xtn;
		real covg;

		covergroup read_covergroup;
			option.per_instance =1;

			read_enb_cp :	coverpoint rd_cov_xtn.read_enb { bins RD_DSB = {0};
																								 bins RD_ENB = {1};}
			trans_read_enb_cp : coverpoint rd_cov_xtn.read_enb { bins RD_DSB_TO_ENB = ( 0 => 1);
																										  bins RD_ENB_TO_DSB = (1 => 0);}
			full_cp : coverpoint rd_cov_xtn.full { bins NOT_FULL = {0};
																					bins FULL = {1};}
			trans_full_cp : coverpoint rd_cov_xtn.full {bins NOTFULL_TO_FULL =  (0 => 1);
																							 bins FULL_TO_NOTFULL = (1 => 0);}
			overflow_cp : coverpoint rd_cov_xtn.over_flow { bins NOT_OVERFLOW = {0};
																									bins OVERFLOW = {1};}
			trans_overflow_cp : coverpoint rd_cov_xtn.over_flow { bins NOTOVERFLOW_TO_OVERFLOW = ( 0 => 1);
																												bins OVERFLOW_TO_NOTOVERFLOW = (1=> 0); }
			almost_full_cp : coverpoint rd_cov_xtn.almost_full { bins NOT_FULL = {0};
																												bins ALMOST_FULL = {1};}
			trans_almost_full_cp : coverpoint rd_cov_xtn.almost_full { bins NOTFULL_TO_ALMOST_FULL = (0=> 1);
																															bins ALMOSTFULL_TO_NOTFULL = (1 => 0);}
			empty_cp : coverpoint rd_cov_xtn.empty { bins NOT_EMPTY = {0};
																						bins EMPTY = {1}; }
			trans_empty_cp : coverpoint rd_cov_xtn.empty { bins NOTEMPTY_TO_EMPTY =(0 => 1);
																									bins EMPTY_TO_NOTEMPTY = (1=> 0);}
			almost_empty_cp : coverpoint rd_cov_xtn.almost_empty { bins  NOT_EMPTY = {0};
																													bins ALMOSTEMPTY = { 1};}
			trans_almost_empty_cp : coverpoint rd_cov_xtn.almost_empty { bins NOTEMPTY_TO_ALMOST_EMPTY=  (0 => 1);
																																bins ALMOSTEMPTY_TO_NOTEMPTY= ( 1 => 0 ); }
			underflow_cp	:	coverpoint rd_cov_xtn.under_flow { bins NOT_UNDERFLOW = {0};
																										bins UNDERFLOW = {1};}
			trans_underflow_cp	:	coverpoint rd_cov_xtn.under_flow { bins NOTUNDERFLOW_TO_UNDERFLOW = ( 0=>1);
																													bins UNDERFLOW_TO_NOTUNDERFLOW = ( 1 => 0); }
			fifo_data_out_cp	:	coverpoint rd_cov_xtn.fifo_data_out { bins FIFO_DATA_OUT [4] = {[0:$]};}
			reg_data_out_cp	:	coverpoint rd_cov_xtn.reg_data_out { bins REG_DATA_OUT [4] = {[0:$]};} 

			empty_almost_empty_cr : cross empty_cp, almost_empty_cp {
															illegal_bins EMPTY_WO_ALMOSTEMPTY = binsof(empty_cp.EMPTY) && binsof(almost_empty_cp.NOT_EMPTY);}
		  empty_underflow	: cross empty_cp, underflow_cp {
														illegal_bins UNDERFLOW_WO_WMPTY = binsof(empty_cp.NOT_EMPTY) && binsof(underflow_cp.UNDERFLOW);}
			full_almost_full_cr :	cross full_cp , almost_full_cp {
															illegal_bins FULL_WO_ALMOSTFULL = binsof(full_cp.FULL) && binsof(almost_full_cp.NOT_FULL);}
			full_overflow_cr	: cross full_cp, overflow_cp { illegal_bins OVERFLOW_WO_FULL = binsof(overflow_cp.OVERFLOW) && binsof(full_cp.NOT_FULL);} 

		endgroup


		extern function new(string name ="read_subscriber", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void write(fifo_txn t);
		extern function void extract_phase(uvm_phase phase);
		extern function void report_phase(uvm_phase phase);


	endclass

	function read_subscriber :: new(string name ="read_subscriber", uvm_component parent);
		super.new(name, parent);

		read_covergroup = new();
	endfunction

	function void read_subscriber :: build_phase(uvm_phase phase);
		super.build_phase(phase);
		//rd_sub_imp = new("rd_sub_imp", this);
	endfunction

	function void read_subscriber :: write(fifo_txn t);
		rd_cov_xtn  = t;

		read_covergroup.sample();
	endfunction

	function void  read_subscriber :: extract_phase(uvm_phase phase);
		covg = read_covergroup.get_coverage();
	endfunction

	function void  read_subscriber :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The Read Coverage is %f", covg), UVM_LOW)
	endfunction





