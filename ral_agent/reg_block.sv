
	class fifo_reg_block extends uvm_reg_block;
		`uvm_object_utils(fifo_reg_block)

		//registers
		rand control_reg ctrl_rg;
		status_reg status_rg;
		rand almost_full_level_reg full_lvl_rg;
		rand almost_empty_level_reg empty_lvl_rg;
		fifo_data_reg data_rg;
		fifo_count_reg count_rg;

		//memories
		rand fifo_ram_mem mem;

		uvm_reg_map reg_write_map;
		uvm_reg_map reg_read_map;

		function new(string name ="fifo_reg_block");
			super.new(name, build_coverage(UVM_CVR_ALL));
		endfunction	

		virtual function void build();
			reg_write_map = create_map("reg_write_map", 'h0, 1, UVM_LITTLE_ENDIAN, 0);
			reg_read_map = create_map("reg_read_map", 'h0, 1, UVM_LITTLE_ENDIAN, 0);

			//default_map = reg_write_map;

			ctrl_rg = control_reg :: type_id ::create("ctrl_reg");
			ctrl_rg.configure(this, null, "");
			ctrl_rg.build();

			status_rg = status_reg :: type_id :: create("status_rg");
			status_rg.configure(this, null, "");
			status_rg.build();

			full_lvl_rg = almost_full_level_reg :: type_id :: create("full_lvl_rg");
			full_lvl_rg.configure(this, null, "");
			full_lvl_rg.build();

			empty_lvl_rg = almost_empty_level_reg :: type_id :: create("empty_lvl_rg");
			empty_lvl_rg.configure(this, null, "");
			empty_lvl_rg.build();

			data_rg = fifo_data_reg :: type_id :: create("data_rg");
			data_rg.configure(this, null, "");
			data_rg.build();

			count_rg = fifo_count_reg :: type_id :: create("count_rg");	
			count_rg.configure(this, null, "");
			count_rg.build();

			mem = fifo_ram_mem :: type_id :: create("mem");
			mem.configure(this, "");

 			add_hdl_path("top.dut", "RTL");

			ctrl_rg.add_hdl_path_slice("clr_pulse", 0, 8);
			status_rg.add_hdl_path_slice("status_reg", 0, 8);
			full_lvl_rg.add_hdl_path_slice("af_level", 0, 8);
			empty_lvl_rg.add_hdl_path_slice("ae_level", 0, 8);
			data_rg.add_hdl_path_slice("data_reg", 0, 8);
			count_rg.add_hdl_path_slice("fill_level", 0, 8);

			mem.add_hdl_path_slice("fifo_ram", 0, 8);
			
			reg_write_map.add_reg(ctrl_rg, 'h0, "WO");
			reg_write_map.add_reg(status_rg, 'h4, "RO");
			reg_write_map.add_reg(full_lvl_rg, 'h8, "RW");
			reg_write_map.add_reg(empty_lvl_rg, 'hC, "RW");
			reg_write_map.add_reg(data_rg, 'h10, "RO");
			reg_write_map.add_reg(count_rg, 'h14, "RO");

			// mem : added wrong address
			reg_write_map.add_mem(mem, 'h100, "RW");

			reg_read_map.add_reg(ctrl_rg, 'h0, "WO");
			reg_read_map.add_reg(status_rg, 'h4, "RO");
			reg_read_map.add_reg(full_lvl_rg, 'h8, "RW");
			reg_read_map.add_reg(empty_lvl_rg, 'hC, "RW");
			reg_read_map.add_reg(data_rg, 'h10, "RO");
			reg_read_map.add_reg(count_rg, 'h14, "RO");

			// mem : added wrong address
			reg_read_map.add_mem(mem, 'h100, "RW");

			//No Register Access Test
			//uvm_resource_db #(bit)::set({"REG::", this.ctrl_rg.get_full_name()}, "NO_REG_ACCESS_TEST",  1);
			lock_model();

			this.print();

		endfunction

	endclass
