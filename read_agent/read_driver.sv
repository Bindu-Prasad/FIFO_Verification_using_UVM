
	class read_driver extends uvm_driver #(fifo_txn);
		`uvm_component_utils(read_driver)

		virtual read_interface.rd_drv_mp rd_drv_intf;
		read_agent_config rd_cfg;

		extern function new(string name="read_driver", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
		extern task drive_to_dut(fifo_txn rd_drv_xtn);
		extern function void report_phase(uvm_phase phase);

	endclass

	function read_driver :: new(string name="read_driver", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void read_driver :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(read_agent_config)::get(this, "", "read_agent_config", rd_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the read_agent_config from cofig_db")

	endfunction

	function void read_driver :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		this.rd_drv_intf = rd_cfg.read_intf;
	endfunction

task read_driver :: run_phase(uvm_phase phase);
	//	int i =1;
		forever
			begin
		//		`uvm_info(get_type_name(),$sformatf("read driver is about to get transaction with a number %0d", i), UVM_LOW)
				seq_item_port.get_next_item(req);
			//	`uvm_info(get_type_name(),$sformatf("read driver has got the transaction from sequence with a number %0d", i), UVM_LOW)
				drive_to_dut(req);
				seq_item_port.item_done();
		//		i++;
			end
	endtask

	task read_driver :: drive_to_dut(fifo_txn rd_drv_xtn);
		@(rd_drv_intf.rd_drv_cb);
		rd_cfg.rd_drv_sent_xtn++;
		`uvm_info(get_type_name(), $sformatf("The Below transaction about to drive in the Read Driver is %0d \n %s", rd_cfg.rd_drv_sent_xtn, rd_drv_xtn.sprint()), UVM_LOW)
		rd_drv_intf.rd_drv_cb.rd_enb <= rd_drv_xtn.read_enb;	
	endtask

	function void read_driver :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The no of transactions sent from the Read Driver are %0d", rd_cfg.rd_drv_sent_xtn), UVM_LOW) 
	endfunction



