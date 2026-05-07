
	class fifo_txn extends uvm_sequence_item;

		rand bit rst_n;
		rand bit chip_sel;
		rand bit reg_sel;
		rand bit [7:0] reg_addr;
		rand bit [7:0] data_in;
		rand bit write_enb;
		rand bit read_enb;

		bit full;
		bit empty;
		bit almost_full;
		bit almost_empty;
		bit over_flow;
		bit under_flow;
		bit [7:0] fifo_data_out;
		bit [7:0] reg_data_out;

		static int no_of_xtn;

		`uvm_object_utils_begin(fifo_txn)
			`uvm_field_int(rst_n, UVM_ALL_ON)
			`uvm_field_int(chip_sel, UVM_ALL_ON)
			`uvm_field_int(reg_sel, UVM_ALL_ON)
			`uvm_field_int(reg_addr, UVM_ALL_ON)
			`uvm_field_int(data_in, UVM_ALL_ON)
			`uvm_field_int(write_enb, UVM_ALL_ON)
			`uvm_field_int(read_enb, UVM_ALL_ON)
			`uvm_field_int(full, UVM_ALL_ON)
			`uvm_field_int(empty, UVM_ALL_ON)
			`uvm_field_int(almost_full, UVM_ALL_ON)
			`uvm_field_int(almost_empty, UVM_ALL_ON)
			`uvm_field_int(over_flow, UVM_ALL_ON)
			`uvm_field_int(under_flow, UVM_ALL_ON)
			`uvm_field_int(fifo_data_out, UVM_ALL_ON)
			`uvm_field_int(reg_data_out, UVM_ALL_ON)
		`uvm_object_utils_end

		
		constraint proper_reg_addr { reg_addr [1:0] == 0;
																 reg_addr dist { [8'h0:8'h14] := 85, [8'h15:8'hFF]:=15}; }
		constraint reset_weight { rst_n dist { 1:= 80, 0:= 20};}
		constraint chip_select_weight { chip_sel dist { 1:=80, 0:=20};}
		constraint write_read_enb_weight { write_enb dist {0:=30, 1:=70};
																			 read_enb dist { 0:=30, 1:=70};}
																			 

		extern function new(string name="fifo_txn");
		extern function void post_randomize();
	endclass

	function fifo_txn :: new(string name="fifo_txn");
		super.new(name);
	endfunction

	function void fifo_txn :: post_randomize();
		no_of_xtn ++;
	endfunction
