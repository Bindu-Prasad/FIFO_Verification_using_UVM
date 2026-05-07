
	class fifo_adapter extends uvm_reg_adapter;
		`uvm_object_utils(fifo_adapter)

		function new(string name ="fifo_adapter");
			super.new(name);
			supports_byte_enable = 0;
			provides_responses = 1;
		endfunction

		virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
			fifo_txn xtn = fifo_txn :: type_id :: create("xtn");

			xtn.rst_n = 1'b1;
			xtn.chip_sel = 1'b1;
			xtn.reg_sel = 1'b1;

			xtn.reg_addr = rw.addr[7:0];
			
		  if(rw.kind == UVM_WRITE)
				begin
					xtn.write_enb = 1'b1;
					xtn.read_enb = 1'b0;
					xtn.data_in = rw.data[7:0];
				end
			else
				begin
					xtn.write_enb = 1'b0;
					xtn.read_enb = 1'b1;
					//xtn.reg_data_out = rw.data[7:0];
				end

			`uvm_info(get_type_name(), $sformatf(" REG 2 BUS : The values of transactions are %s\n", xtn.sprint()), UVM_LOW)

			return xtn;
		endfunction

		virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
			fifo_txn xtn;

			if(!$cast(xtn, bus_item))
				begin
					`uvm_fatal(get_type_name(), "Provided bus item is not of the correct type")
					return;
				end
			
			//Default Initialization
			rw.kind = UVM_READ;
			rw.addr =0;
			rw.data =0;
			rw.status = UVM_IS_OK;

			// Reset Handling
			if(xtn.rst_n == 0)
				begin
			//		rw.status = UVM_NOT_OK;
					`uvm_info(get_type_name(), "BUS2REG: Ignoring transactions during RESET", UVM_LOW)
			//		return;
				end

			// Valid Access Check
			if(!xtn.chip_sel || !xtn.reg_sel)
				begin
				//	rw.status = UVM_NOT_OK;
					`uvm_info(get_type_name(), "BUS2REG: Invalid access (chip_sel/reg_sel low)", UVM_LOW)
			//		return;
				end

			// Kind + Address
			rw.kind = (xtn.write_enb)? UVM_WRITE: UVM_READ;
			rw.addr = xtn.reg_addr;

			// Data Handling
			if(xtn.write_enb)
				begin
					rw.data = xtn.data_in;
				end
			else if(xtn.read_enb)
				begin
					rw.data = xtn.reg_data_out;
				end
			else
				begin
				//	rw.status = UVM_NOT_OK;
				`uvm_info(get_type_name(), $sformatf("BUS 2 REG :	(Write and read not selected) the value of rw = %p", rw), UVM_LOW)
				end

			//`uvm_info(get_type_name(), $sformatf("BUS 2 REG :	the value of rw = %p", rw), UVM_LOW)
		endfunction

	endclass
