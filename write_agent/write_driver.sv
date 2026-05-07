
	class write_driver extends uvm_driver #(fifo_txn);
		`uvm_component_utils(write_driver)

		virtual write_interface.wr_drv_mp wr_drv_intf;
		write_agent_config wr_cfg;

		extern function new(string name="write_driver", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
		extern task drive_to_dut(fifo_txn wr_drv_xtn);
		extern function void report_phase(uvm_phase phase);
	endclass

	function write_driver :: new(string name="write_driver", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void write_driver :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(write_agent_config)::get(this, "", "write_agent_config", wr_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the write_agent_config from cofig_db")

	endfunction

	function void write_driver :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		this.wr_drv_intf = wr_cfg.write_intf;
	endfunction

	task write_driver :: run_phase(uvm_phase phase);
		forever
			begin
				seq_item_port.get_next_item(req);
				drive_to_dut(req);
				seq_item_port.item_done();
			end
	endtask

	task write_driver :: drive_to_dut(fifo_txn wr_drv_xtn);
		@(wr_drv_intf.wr_drv_cb);
		wr_cfg.wr_drv_sent_xtn ++;

		`uvm_info(get_type_name(), $sformatf("The Below Transaction about to drive in the Write Driver is %0d \n %s", wr_cfg.wr_drv_sent_xtn, wr_drv_xtn.sprint()), UVM_LOW)

		wr_drv_intf.wr_drv_cb.rstn <= wr_drv_xtn.rst_n;
		wr_drv_intf.wr_drv_cb.chip_sel <= wr_drv_xtn.chip_sel;
		wr_drv_intf.wr_drv_cb.reg_sel <= wr_drv_xtn.reg_sel;
		wr_drv_intf.wr_drv_cb.addr <= wr_drv_xtn.reg_addr;
		wr_drv_intf.wr_drv_cb.data_in <= wr_drv_xtn.data_in;
		wr_drv_intf.wr_drv_cb.wr_enb <= wr_drv_xtn.write_enb;
	endtask

	function void write_driver :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The no of transactions sent from the Write Driver are %0d", wr_cfg.wr_drv_sent_xtn), UVM_LOW)
	endfunction


