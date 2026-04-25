
	class write_sequence extends uvm_sequence #(fifo_txn);
		`uvm_object_utils(write_sequence)

		extern function new(string name="write_sequence");
	endclass

	function write_sequence :: new(string name="write_sequence");
		super.new(name);
	endfunction

