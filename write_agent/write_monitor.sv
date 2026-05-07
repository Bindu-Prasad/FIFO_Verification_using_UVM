
	class write_monitor extends uvm_monitor;
		`uvm_component_utils(write_monitor)

		`uvm_register_cb(write_monitor, monitor_callback)

		uvm_analysis_port #(fifo_txn) wr_mon_ap;
		virtual write_interface.wr_mon_mp wr_mon_intf;
		write_agent_config wr_cfg;

		fifo_txn wrmon_xtn;

		extern function new(string name="write_monitor", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
		extern function void end_of_elaboration_phase(uvm_phase phase);
		extern task run_phase (uvm_phase phase);
		extern task collect_data();
		extern function void report_phase(uvm_phase phase);
	endclass

	function write_monitor :: new(string name="write_monitor", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void write_monitor :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		wr_mon_ap = new("wr_mon_ap", this);

		wrmon_xtn = fifo_txn :: type_id :: create("wrmon_xtn");

		if(!uvm_config_db #(write_agent_config)::get(this, "", "write_agent_config", wr_cfg))
			`uvm_fatal(get_type_name(), "Cannot get the write_agent_config from cofig_db")

	endfunction

	function void write_monitor :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		this.wr_mon_intf = wr_cfg.write_intf;
	endfunction

	function void write_monitor :: end_of_elaboration_phase(uvm_phase phase);
		wr_mon_ap.debug_connected_to();
	endfunction

	task write_monitor :: run_phase(uvm_phase phase);
		@(wr_mon_intf.wr_mon_cb);
		forever
			begin
				collect_data();
			end
	endtask

	task write_monitor :: collect_data();
		@(wr_mon_intf.wr_mon_cb);
		wrmon_xtn.rst_n = wr_mon_intf.wr_mon_cb.rstn;
		wrmon_xtn.chip_sel = wr_mon_intf.wr_mon_cb.chip_sel;
		wrmon_xtn.reg_sel = wr_mon_intf.wr_mon_cb.reg_sel;
		wrmon_xtn.reg_addr = wr_mon_intf.wr_mon_cb.addr;
		wrmon_xtn.data_in = wr_mon_intf.wr_mon_cb.data_in;
		wrmon_xtn.write_enb = wr_mon_intf.wr_mon_cb.wr_enb;
		
		wr_cfg.wr_mon_rcvd_xtn++;

		`uvm_info(get_type_name(), $sformatf("The Transaction collected in the write_monitor %0d \n %s", wr_cfg.wr_mon_rcvd_xtn, wrmon_xtn.sprint()), UVM_LOW)

		`uvm_do_callbacks(write_monitor, monitor_callback, display_xtn(this, wrmon_xtn))

		wr_mon_ap.write(wrmon_xtn);
	endtask

	function void write_monitor :: report_phase(uvm_phase phase);
		`uvm_info(get_type_name(), $sformatf("The no of transaction collected by Write monitor are %0d\n", wr_cfg.wr_mon_rcvd_xtn), UVM_LOW)
	endfunction

