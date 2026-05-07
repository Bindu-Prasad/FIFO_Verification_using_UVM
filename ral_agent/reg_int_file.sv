
	class control_reg extends uvm_reg;
		`uvm_object_utils(control_reg)

		rand uvm_reg_field clr_pulse;

		covergroup reg_cvrgrp_ctrl;
			clr_pulse_cp : coverpoint clr_pulse.value[0] {
																										bins not_clr = {0};
																										bins clr = {1};
																									 	bins notclr_to_clr = ( 0 => 1);
																										bins clr_to_notclr = ( 1 => 0);	}
		endgroup

		// new function
		function new(string name="control_reg");
			super.new(name, 1, build_coverage(UVM_CVR_FIELD_VALS));

			add_coverage(build_coverage(UVM_CVR_FIELD_VALS));
			if(has_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_ctrl = new();
		endfunction

		virtual function void sample_values();
			super.sample_values();

			if(get_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_ctrl.sample();
		endfunction
		
		virtual function void build();
			clr_pulse = uvm_reg_field :: type_id :: create("clr_pulse");
			clr_pulse.configure(this, 1, 0, "WO", 1, 1'h0, 1, 1, 0);
		endfunction
		
	endclass

	class status_reg extends uvm_reg;
		`uvm_object_utils(status_reg)

		uvm_reg_field full;
		uvm_reg_field empty;
		uvm_reg_field almost_full;
		uvm_reg_field almost_empty;
		uvm_reg_field overflow;
		uvm_reg_field underflow;

		covergroup reg_cvrgrp_status;
			full_cp : coverpoint full.value[0] { 
														bins not_full = {0};
														bins full = {1};}
			full_trans_cp	: coverpoint full.value[0] {												
														bins rise = ( 0 => 1);
														bins fall = ( 1 => 0); }
			empty_cp	:	coverpoint empty.value[0]	{
															bins not_empty = {0};
															bins empty = {1}; }
			empty_trans_cp : coverpoint empty.value[0] {
															bins rise = (0 => 1);
															bins fall = (1 => 0);}
			almost_full_cp : coverpoint almost_full.value[0];	
			almost_empty_cp :	coverpoint almost_empty.value[0];
			overflow_cp :	coverpoint overflow.value[0];
			underflow_cp :	coverpoint underflow.value[0];

			full_empty_cr	: cross full_cp, empty_cp {
														illegal_bins invalid = binsof(full_cp.full) && binsof(empty_cp.empty);}
			over_under_flow_cr	:	cross overflow_cp, underflow_cp;			
		endgroup

		function new(string name="status_reg");
			super.new(name, 6, build_coverage(UVM_CVR_FIELD_VALS));

			add_coverage(build_coverage(UVM_CVR_FIELD_VALS));
			if(has_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_status = new();
		endfunction

		virtual function void sample_values();
			super.sample_values();

			if(get_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_status.sample();
		endfunction


		virtual function void build();
			full = uvm_reg_field :: type_id :: create("full");
			empty = uvm_reg_field :: type_id :: create("empty");
			almost_full = uvm_reg_field :: type_id :: create("almost_full");
			almost_empty = uvm_reg_field :: type_id :: create("almost_empty");
			overflow = uvm_reg_field :: type_id :: create("overflow");
			underflow = uvm_reg_field :: type_id ::create("underflow");

			full.configure(this, 1, 0, "RO", 1, 1'h0, 1, 0, 0);
			empty.configure(this, 1, 1, "RO", 1, 1'h1, 1, 0, 0);
			almost_full.configure(this, 1, 2, "RO", 1, 1'h0, 1, 0, 0);
			almost_empty.configure(this, 1, 3, "RO", 1, 1'h1, 1, 0, 0);
			overflow.configure(this, 1, 4, "RO", 1, 1'h0, 1, 0, 0);
			underflow.configure(this, 1, 5, "RO", 1, 1'h0, 1, 0, 0);
		endfunction

	endclass

	class almost_full_level_reg extends uvm_reg;
		`uvm_object_utils(almost_full_level_reg)

		rand uvm_reg_field almost_full_lvl;

		covergroup reg_cvrgrp_af;
			almost_full_cp : coverpoint almost_full_lvl.value[3:0] {
																	bins low = {[0:3]};
																	bins mid = {[4:11]};
																	bins high = {[12:15]};

																	bins low_to_high = ( [0:3] => [12:15]);
																	bins high_to_low = ( [12:15] => [0:3]); }
		endgroup

		function new(string name="almost_full_level_reg");
			super.new(name, 4, build_coverage(UVM_CVR_FIELD_VALS));

			add_coverage(build_coverage(UVM_CVR_FIELD_VALS));
			if(has_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_af = new();
		endfunction

		virtual function void sample_values();
			super.sample_values();

			if(get_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_af.sample();
		endfunction


		virtual function void build();
			almost_full_lvl = uvm_reg_field :: type_id :: create("almost_full_lvl");

			almost_full_lvl.configure(this, 4, 0, "RW", 1, 4'hC, 1, 1, 0);
		endfunction

	endclass

	class almost_empty_level_reg extends uvm_reg;
		`uvm_object_utils(almost_empty_level_reg)

		rand uvm_reg_field almost_empty_lvl;

		covergroup reg_cvrgrp_ae;
			almost_empty_cp : coverpoint almost_empty_lvl.value[3:0] {
																	bins low = {[0:3]};
																	bins mid = {[4:11]};
																	bins high = {[12:15]};

																	bins low_to_high = ( [0:3] => [12:15]);
																	bins high_to_low = ( [12:15] => [0:3]); }
		endgroup


		function new(string name="almost_empty_level_reg");
			super.new(name, 4, build_coverage(UVM_CVR_FIELD_VALS));

			add_coverage(build_coverage(UVM_CVR_FIELD_VALS));
			if(has_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_ae = new();
		endfunction

		virtual function void sample_values();
			super.sample_values();

			if(get_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_ae.sample();
		endfunction


		virtual function void build();
			almost_empty_lvl = uvm_reg_field :: type_id :: create("almost_empty_lvl");
			almost_empty_lvl.configure(this, 4, 0, "RW", 1, 4'h4, 1, 1, 0);
		endfunction
	endclass

	class fifo_data_reg extends uvm_reg;
		`uvm_object_utils(fifo_data_reg)

		uvm_reg_field fifo_data;

		function new(string name="fifo_data_reg");
			super.new(name, 8, UVM_NO_COVERAGE);
		endfunction

		virtual function void build();
			fifo_data = uvm_reg_field :: type_id :: create("fifo_data");
			fifo_data.configure(this, 8, 0, "RO", 1, 8'h0, 1, 1, 0);
		endfunction
	endclass

	class fifo_count_reg extends uvm_reg;
		`uvm_object_utils(fifo_count_reg)

		uvm_reg_field fifo_count;

		covergroup reg_cvrgrp_cnt;
			count_cp :	coverpoint fifo_count.value[4:0] {
													bins empty = {0};
													bins low = {[1:5]};
													bins mid = {[6:10]};
													bins high = {[11:15]};
													bins full = {16};

													bins empty_to_full = ( 0 => 16);
													bins full_to_empty = ( 16 => 0);
							}
		endgroup

		function new(string name="fifo_count_reg");
			super.new(name, 5, build_coverage(UVM_CVR_FIELD_VALS));

			add_coverage(build_coverage(UVM_CVR_FIELD_VALS));
 			if(has_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_cnt = new();
		endfunction

		virtual function void sample_values();
			super.sample_values();

			if(get_coverage(UVM_CVR_FIELD_VALS))
				reg_cvrgrp_cnt.sample();
		endfunction


		virtual function void build();
			fifo_count = uvm_reg_field :: type_id :: create("fifo_count");
			fifo_count.configure(this, 5, 0, "RO", 1, 5'h0, 1, 1, 0);
		endfunction
	endclass

	class fifo_ram_mem extends uvm_mem;
		`uvm_object_utils(fifo_ram_mem)

		function new(string name="fifo_ram_mem");
			super.new(name, 'h10, 8, "RW", UVM_NO_COVERAGE);
		endfunction
	endclass

