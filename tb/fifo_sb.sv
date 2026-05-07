
	class fifo_scoreboard extends uvm_scoreboard;
		`uvm_component_utils(fifo_scoreboard)

		uvm_tlm_analysis_fifo #(fifo_txn) wr_af[];
		uvm_tlm_analysis_fifo #(fifo_txn) rd_af[];

		uvm_analysis_imp #(fifo_txn, fifo_scoreboard) ref_sb_imp;

		env_config m_cfgh;

		fifo_txn ref_xtnq[$];

		fifo_txn wr_xtn, rd_xtn, ref_xtn;
		fifo_txn wr_cov_xtn1, rd_cov_xtn1;

		int  no_of_failed_comparisons =0;
		int  no_of_sucessful_comparison =0;

		real cvg;

		covergroup write_read_covergroup with function sample(fifo_txn wr_cov_xtn1, fifo_txn rd_cov_xtn1);
			option.per_instance =1 ;
 
			reset_cp			: coverpoint wr_cov_xtn1.rst_n { bins ZERO = {0};
																							 bins ONE = {1};}
			chip_sel_cp : coverpoint wr_cov_xtn1.chip_sel { bins ZERO = {0};
																									bins ONE = {1}; }
			reg_sel_cp : coverpoint wr_cov_xtn1.reg_sel { bins FIFO_MODE = {0};
																								bins REG_MODE = {1}; }
			reg_addr_cp : coverpoint wr_cov_xtn1.reg_addr { bins CONTROL_REG = {0};
																							bins STATUS_REG = {4};
																							bins ALMOST_FULL_LVL_REG ={8};
																							bins ALMOST_EMPTY_LVL_REG = { 12};
																							bins FIFO_DATA_REG = { 16};
																							bins FIFO_COUNT_REG = {20};}
			write_enb_cp	:	coverpoint wr_cov_xtn1.write_enb { bins WR_DSB = {0};
																								 bins WR_ENB = {1};}
			read_enb_cp :	coverpoint rd_cov_xtn1.read_enb { bins RD_DSB = {0};
																								 bins RD_ENB = {1};}
			reg_sel_wr_enb_rd_enb_cr: cross reg_sel_cp, write_enb_cp, read_enb_cp;
			reg_sel_wr_enb_addr_cr : cross reg_sel_cp, write_enb_cp, read_enb_cp, reg_addr_cp;

			//reg_sel_wr_enb_rd_enb_cr : cross reset_cp, chip_sel_cp, write_enb_cp, read_enb_cp, reg_sel_cp 
			//													{ bins REG_FIFO_WR_RD = binsof(reset_cp.ZERO) && binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp) && binsof(write_enb_cp) && binsof(read_enb_cp);}
			reg_sel_rd_enb_rg_addr_cr : cross reset_cp, chip_sel_cp, read_enb_cp, reg_addr_cp, reg_sel_cp;
			//														{bins RD_REG_ADDRS = binsof(reset_cp.ZERO) && binsof(chip_sel_cp.ONE) && binsof(reg_sel_cp) && binsof(read_enb_cp) && binsof(reg_addr_cp);}

		endgroup

		extern function new(string name="fifo_scoreboard", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
		extern function  void write(fifo_txn t);
		extern task run_phase(uvm_phase phase);
		extern task compare_data(fifo_txn rd_xtn, fifo_txn ref_xtn);
		extern function void extract_phase(uvm_phase phase);
		extern function void report_phase(uvm_phase phase);
	endclass

	function fifo_scoreboard :: new(string name="fifo_scoreboard", uvm_component parent);
		super.new(name, parent);
		write_read_covergroup = new();
	endfunction

	function void fifo_scoreboard :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_config) :: get(this, "", "env_config", m_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get env_config from uvm_config_db")

		wr_af = new[m_cfgh.no_of_write_agent];
		rd_af = new[m_cfgh.no_of_read_agent];
		ref_sb_imp = new("ref_sb_imp", this);

		foreach(wr_af[i])
			wr_af[i] = new($sformatf("wr_af[%0d]", i), this);

		foreach(rd_af[i])
			rd_af[i] = new($sformatf("rd_af[%0d]", i), this);

		wr_cov_xtn1 = fifo_txn :: type_id :: create("wr_cov_xtn1");
		rd_cov_xtn1 = fifo_txn :: type_id :: create("rd_cov_xtn1");

	endfunction

	function void fifo_scoreboard :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);
	endfunction

	function void fifo_scoreboard :: write(fifo_txn t);
		ref_xtnq.push_back(t);	
	endfunction

	task fifo_scoreboard :: run_phase(uvm_phase phase);
		forever
			begin
				fork
					begin
						foreach(wr_af[i])
							begin
								wr_af[i].get(wr_xtn);
								wr_cov_xtn1 = wr_xtn;
							end
					end
					begin
						foreach(rd_af[i])
							begin
								rd_af[i].get(rd_xtn);
								rd_cov_xtn1 = rd_xtn;
							end
					end
					begin
						wait(ref_xtnq.size != 0);
						ref_xtn = ref_xtnq.pop_front();
					end
				join
				write_read_covergroup.sample(wr_cov_xtn1, rd_cov_xtn1);
				compare_data(rd_xtn, ref_xtn);
			end
	endtask

	task fifo_scoreboard :: compare_data(fifo_txn rd_xtn, fifo_txn ref_xtn);
		$display("***************************************SCOREBOARD RESULT  ***********************************************");
		if(!rd_xtn.full == ref_xtn.full)
				begin
					`uvm_error(get_type_name(), "1, Full Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.empty == ref_xtn.empty)
				begin
					`uvm_error(get_type_name(), "2, Empty Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.almost_full == ref_xtn.almost_full)
				begin
					`uvm_error(get_type_name(), "3, Almost Full Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.almost_empty == ref_xtn.almost_empty)
				begin
					`uvm_error(get_type_name(), "4, Almost Empty Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.over_flow == ref_xtn.over_flow)
				begin
					`uvm_error(get_type_name(), "5, Overflow Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.under_flow == ref_xtn.under_flow)
				begin
					`uvm_error(get_type_name(), "6, Underflow Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.fifo_data_out == ref_xtn.fifo_data_out)
				begin
					`uvm_error(get_type_name(), "7, Fifo Data Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else if(!rd_xtn.reg_data_out == ref_xtn.reg_data_out)
				begin
					`uvm_error(get_type_name(), "8, Reg Data Comparison Failed")
					no_of_failed_comparisons ++;
				end
			else
				begin	
					`uvm_info(get_type_name(), "***Camparision is successful ***", UVM_LOW)
					no_of_sucessful_comparison ++;
				end

		`uvm_info(get_type_name(), $sformatf("The Data from the Read Monitor is \n %s \n\n The Data from the Reference Model is  \n%s\n\n", rd_xtn.sprint(), ref_xtn.sprint()), UVM_LOW)

		$display("*******************************************************************************************************");
				
	endtask

	function void fifo_scoreboard :: extract_phase(uvm_phase phase);
		cvg = write_read_covergroup.get_coverage();
	endfunction 

	function void fifo_scoreboard :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The no of Succesful comparisons are %0d \n the no of failed comparisons are %0d", no_of_sucessful_comparison, no_of_failed_comparisons), UVM_LOW) 
		`uvm_info(get_type_name(), $sformatf("The write read covergoup coverage are %f", cvg), UVM_LOW) 
	endfunction
