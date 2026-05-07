
	class write_agent_config extends uvm_object;
		`uvm_object_utils(write_agent_config)

		virtual write_interface write_intf;
		uvm_active_passive_enum is_active = UVM_ACTIVE;

		static int wr_mon_rcvd_xtn = 0;
		static int wr_drv_sent_xtn = 0;

		extern function new(string name="write_agent_config");
	endclass

	function write_agent_config :: new(string name ="write_agent_config");
		super.new(name);
	endfunction 

