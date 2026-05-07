	`timescale 1ns/1ps
	module top();
		reg clk;
		parameter CYCLE = 10;

		import fifo_pkg::*;
		import uvm_pkg :: *;

		//fifo_interface fifo_intf(clk);
		//fifo_test test_h;
		write_interface write_intf(clk);
		read_interface read_intf(clk);

		fifo_top dut(.clk				(clk),
								 .rst_n			(write_intf.rstn),
								 .cs				(write_intf.chip_sel),
								 .reg_sel		(write_intf.reg_sel),
								 .addr			(write_intf.addr),
								 .data_in		(write_intf.data_in),
								 .wr_enb		(write_intf.wr_enb),
								 .rd_enb		(read_intf.rd_enb),
								 .full			(read_intf.full),
								 .empty			(read_intf.empty),
								 .almost_full(read_intf.almost_full),
								 .almost_empty(read_intf.almost_empty),
								 .overflow	(read_intf.overflow),
								 .underflow	(read_intf.underflow),
								 .data_out	(read_intf.fifo_data_out),
								 .reg_rdata	(read_intf.reg_data_out));
		initial
			begin
				clk = 1'b0;
				forever 
					#(CYCLE/2) clk = ~ clk;
			end

		initial
			begin
				uvm_config_db #(virtual write_interface):: set(null, "*", "write_interface", write_intf);
				uvm_config_db #(virtual read_interface):: set(null, "*", "read_interface", read_intf);
				run_test();
			end


	endmodule
