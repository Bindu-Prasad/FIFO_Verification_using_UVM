
	class monitor_callback extends uvm_callback;
		static string type_name = "monitor_callback";

		extern function string get_type_name();
		extern function new(string name="monitor_callback");
		extern virtual task display_xtn(uvm_component mon, fifo_txn txn);
	endclass

	function string monitor_callback :: get_type_name();
		return type_name;
	endfunction

	function monitor_callback :: new(string name ="monitor_callback");
		super.new(name);
	endfunction

	task monitor_callback :: display_xtn(uvm_component mon, fifo_txn txn);
	endtask

	//----------------------------------------------------------------------------//
	
	class fifo_monitor_callback extends monitor_callback;

		extern function new(string name="fifo_monitor_callback");
		extern virtual task display_xtn(uvm_component mon, fifo_txn txn);
	endclass

	function fifo_monitor_callback :: new(string name ="fifo_monitor_callback");
		super.new(name);
	endfunction

	task fifo_monitor_callback :: display_xtn(uvm_component mon, fifo_txn txn);
		`uvm_info(get_type_name(), $sformatf("The Transaction collected from %s is %s", mon.get_full_name(), txn.sprint()), UVM_LOW)
	endtask
