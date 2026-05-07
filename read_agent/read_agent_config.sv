
	class read_agent_config extends uvm_object;
		`uvm_object_utils(read_agent_config)

		virtual read_interface read_intf;
		uvm_active_passive_enum is_active = UVM_ACTIVE;

		static int rd_mon_rcvd_xtn =0;
		static int rd_drv_sent_xtn =0;

		extern function new(string name="read_agent_config");
	endclass

	function read_agent_config :: new(string name ="read_agent_config");
		super.new(name);
	endfunction 
