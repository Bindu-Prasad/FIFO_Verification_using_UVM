
	class read_monitor extends uvm_monitor;
		`uvm_component_utils(read_monitor)

		`uvm_register_cb(read_monitor, monitor_callback)

		uvm_analysis_port #(fifo_txn) rd_mon_ap;
		virtual fifo_interface.rd_mon_mp rd_mon_intf;
		read_agent_config rd_cfg;

		fifo_txn rdmon_xtn;

		extern function new(string name="read_monitor", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
		extern task collect_data();
		extern function void report_phase(uvm_phase phase);

	endclass

	function read_monitor :: new(string name="read_monitor", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void read_monitor :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		rd_mon_ap = new("rd_mon_ap", this);
		rdmon_xtn = fifo_txn :: type_id :: create("rdmon_xtn");

		if(!uvm_config_db #(read_agent_config)::get(this, "", "read_agent_config", rd_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the read_agent_config from cofig_db")

	endfunction

	function void read_monitor :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		this.rd_mon_intf = rd_cfg.fifo_intf;
	endfunction

	task read_monitor :: run_phase(uvm_phase phase);
		@(rd_mon_intf.rd_mon_cb);
		forever
			begin
				collect_data();
			end
	endtask

	task read_monitor :: collect_data();
		@(rd_mon_intf.rd_mon_cb);

		// Extra code added to work on RAL Frontdoor//
		rdmon_xtn.rst_n = rd_mon_intf.rd_mon_cb.rstn;
		rdmon_xtn.chip_sel = rd_mon_intf.rd_mon_cb.chip_sel;
		rdmon_xtn.reg_sel = rd_mon_intf.rd_mon_cb.reg_sel;
		rdmon_xtn.reg_addr = rd_mon_intf.rd_mon_cb.addr;
		rdmon_xtn.data_in = rd_mon_intf.rd_mon_cb.data_in;
		rdmon_xtn.write_enb = rd_mon_intf.rd_mon_cb.wr_enb;
		// Extra code added to work on RAL Frontdoor//

		rdmon_xtn.read_enb = rd_mon_intf.rd_mon_cb.rd_enb;
		rdmon_xtn.full = rd_mon_intf.rd_mon_cb.full;
		rdmon_xtn.empty = rd_mon_intf.rd_mon_cb.empty;
		rdmon_xtn.almost_full = rd_mon_intf.rd_mon_cb.almost_full;
		rdmon_xtn.almost_empty = rd_mon_intf.rd_mon_cb.almost_empty;
		rdmon_xtn.over_flow = rd_mon_intf.rd_mon_cb.overflow;
		rdmon_xtn.under_flow = rd_mon_intf.rd_mon_cb.underflow;
		rdmon_xtn.fifo_data_out = rd_mon_intf.rd_mon_cb.fifo_data_out;
		rdmon_xtn.reg_data_out = rd_mon_intf.rd_mon_cb.reg_data_out;

		rd_cfg.rd_mon_rcvd_xtn ++;

		
		`uvm_info(get_type_name(), $sformatf("The transaction collected in the read monitor %0d\n %s", rd_cfg.rd_mon_rcvd_xtn, rdmon_xtn.sprint()), UVM_LOW)

		`uvm_do_callbacks(read_monitor, monitor_callback, display_xtn(this, rdmon_xtn))

		rd_mon_ap.write(rdmon_xtn);
	endtask

	function void read_monitor :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The no of transaction collected by Read monitor are %0d\n", rd_cfg.rd_mon_rcvd_xtn), UVM_LOW)
	endfunction
