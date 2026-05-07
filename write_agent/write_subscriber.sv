
	class write_subscriber extends uvm_subscriber #(fifo_txn);
		`uvm_component_utils(write_subscriber)

		//uvm_analysis_imp #(fifo_txn, write_subscriber) wr_sub_imp;
		fifo_txn wr_cov_xtn;
		real covg;

		covergroup write_covergroup;
			option.per_instance =1 ;
 
			reset_cp			: coverpoint wr_cov_xtn.rst_n { bins ZERO = {0};
																							 bins ONE = {1};}
			trans_reset_cp : coverpoint wr_cov_xtn.rst_n { option.at_least = 3; 
																								 bins ZEROTOONE = (0 => 1);
																								 bins ONETOZERO = (1 => 0); }
			chip_sel_cp : coverpoint wr_cov_xtn.chip_sel { bins ZERO = {0};
																									bins ONE = {1}; }
			trans_chip_sel_cp :	coverpoint wr_cov_xtn.chip_sel { bins ZEROTOONE = ( 0 => 1);
																								 bins ONETOZERO = ( 1 => 0);}
			reg_sel_cp : coverpoint wr_cov_xtn.reg_sel { bins FIFO_MODE = {0};
																								bins REG_MODE = {1}; }
			trans_reg_sel_cp	:	coverpoint wr_cov_xtn.reg_sel { option.at_least =3; 
																									bins FIFO_TO_REG = ( 0 => 1);
																									bins REG_TO_FIFO =  (1 => 0);}
			reg_addr_cp : coverpoint wr_cov_xtn.reg_addr { bins CONTROL_REG = {0};
																							bins STATUS_REG = {4};
																							bins ALMOST_FULL_LVL_REG ={8};
																							bins ALMOST_EMPTY_LVL_REG = { 12};
																							bins FIFO_DATA_REG = { 16};
																							bins FIFO_COUNT_REG = {20};
																						 	//ignore_bins NO_REG = {[0:255]} with (! item inside {0, 4, 8, 12, 16, 20});	
																							}
			data_in_cp: coverpoint wr_cov_xtn.data_in { bins FIFO_LEVELS[4] = {[0:15]};
																							 bins FIFO_DATA[4] = default;}
			ctrl_data_in_cp	:	coverpoint wr_cov_xtn.data_in[1] iff(wr_cov_xtn.reg_sel && wr_cov_xtn.chip_sel && wr_cov_xtn.write_enb && wr_cov_xtn.reg_addr==0) { bins CTRL_DATA[] = {0,1};}
			write_enb_cp	:	coverpoint wr_cov_xtn.write_enb { bins WR_DSB = {0};
																								 bins WR_ENB = {1};}
			trans_write_enb_cp	:	coverpoint wr_cov_xtn.write_enb { bins WR_DSB_TO_ENB =  (0 => 1);
																											 bins WR_ENB_TO_DSB = ( 1 => 0); }
			reg_mode_wr_enb_addr_cr : cross chip_sel_cp, reg_sel_cp, write_enb_cp, reg_addr_cp {
						 										option.cross_auto_bin_max = 0;	
																bins WRITE_TO_CONTROL_REG = binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp.REG_MODE) && binsof(write_enb_cp.WR_ENB)&&binsof(reg_addr_cp.CONTROL_REG);
																bins WRITE_TO_STATUS_REG = binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp.REG_MODE) && binsof(write_enb_cp.WR_ENB)&&binsof(reg_addr_cp.STATUS_REG);
																bins WRITE_TO_FULL_LVL_REG = binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp.REG_MODE) && binsof(write_enb_cp.WR_ENB)&&binsof(reg_addr_cp.ALMOST_FULL_LVL_REG);
																bins WRITE_TO_EMPTY_LVL_REG = binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp.REG_MODE) && binsof(write_enb_cp.WR_ENB)&&binsof(reg_addr_cp.ALMOST_EMPTY_LVL_REG);
																bins WRITE_TO_FIFO_DATA_REG = binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp.REG_MODE) && binsof(write_enb_cp.WR_ENB)&&binsof(reg_addr_cp.FIFO_DATA_REG);
																bins WRITE_TO_FIFO_COUNT_REG = binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp.REG_MODE) && binsof(write_enb_cp.WR_ENB)&&binsof(reg_addr_cp.FIFO_COUNT_REG);}
			reg_addr_data_in_cr : cross /*iff(wr_cov_xtn.rstn && wr_cov_xtn.chip_sel && wr_cov_xtn.reg_sel && wr_cov_xtn.wr_enb)*/ reg_addr_cp, data_in_cp {
														option.cross_auto_bin_max =0;
															bins WR_FULL_LVL_REG	= binsof(reg_addr_cp.ALMOST_FULL_LVL_REG) && binsof(data_in_cp.FIFO_LEVELS);
															bins WR_EMPTY_LVL_REG = binsof(reg_addr_cp.ALMOST_EMPTY_LVL_REG) && binsof(data_in_cp.FIFO_LEVELS);}
			reg_mode_write_enb_cr :	cross reg_sel_cp, write_enb_cp;
			chip_sel_reg_mode_cr : cross reg_sel_cp, chip_sel_cp;
			
		endgroup


		extern function new(string name ="write_subscriber", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void write(fifo_txn t);
		extern function void extract_phase(uvm_phase phase);
		extern function void report_phase(uvm_phase phase);

	endclass

	function write_subscriber :: new(string name ="write_subscriber", uvm_component parent);
		super.new(name, parent);

		write_covergroup =  new();
	endfunction

	function void write_subscriber :: build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction

	function void write_subscriber :: write(fifo_txn t);
		wr_cov_xtn  = t;

		write_covergroup.sample();
	endfunction

	function void  write_subscriber :: extract_phase(uvm_phase phase);
		covg = write_covergroup.get_coverage();
	endfunction

	function void  write_subscriber :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The Write Coverage is %f", covg), UVM_LOW)
	endfunction





