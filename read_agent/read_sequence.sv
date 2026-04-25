
	class read_sequence extends uvm_sequence #(fifo_txn);
		`uvm_object_utils(read_sequence)

		extern function new(string name="read_sequence");
	endclass

	function read_sequence :: new(string name="read_sequence");
		super.new(name);
	endfunction
