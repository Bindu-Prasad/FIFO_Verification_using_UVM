
	class fifo_reference_model extends uvm_component;
		`uvm_component_utils(fifo_reference_model)

		uvm_analysis_port #(fifo_txn) ref2sb_ap;
		uvm_tlm_analysis_fifo #(fifo_txn) wr_af[];
		uvm_tlm_analysis_fifo #(fifo_txn) rd_af[];

		env_config m_cfgh;

		fifo_txn wr_xtn, rd_xtn, ref_xtn;

		bit [7:0] fifo_ram[$];
  	bit  clr_pulse;      
  	bit  clr_pulse_d1;   

  	bit [3:0] af_level = 4'hC;
  	bit [3:0] ae_level = 4'h4;

  	bit [7:0] status_reg;
		bit read_pending;
		bit write_pending;
		bit [7:0] write_data_pending;

		bit reg_write_pending;
		bit[7:0] reg_write_data;
		bit[7:0] reg_write_addr;

		extern function new(string name="fifo_reference_model", uvm_component parent);
		extern function void build_phase(uvm_phase phase);
		extern function void connect_phase(uvm_phase phase);
		extern task run_phase(uvm_phase phase);
		extern task update_reference_model(fifo_txn wr_xtn, fifo_txn rd_xtn);
		extern virtual task reset_all();
		extern virtual task update_flags();
		extern virtual task update_reg_read();
	endclass

	function fifo_reference_model :: new(string name="fifo_reference_model", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void fifo_reference_model :: build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(env_config)::get(this, "", "env_config", m_cfgh))
			`uvm_fatal(get_type_name(), "Cannot get env_config from uvm_config_db")

		wr_af = new[m_cfgh.no_of_write_agent];
		rd_af = new[m_cfgh.no_of_read_agent];

		ref2sb_ap = new("ref2sb_ap", this);

		foreach(wr_af[i])
			wr_af[i] = new($sformatf("wr_af[%0d]", i), this);

		foreach(rd_af[i])
			rd_af[i] = new($sformatf("rd_af[%0d]", i), this);

		ref_xtn = fifo_txn :: type_id :: create("ref_xtn");

	endfunction

	function void fifo_reference_model :: connect_phase(uvm_phase phase);
		super.connect_phase(phase);
	endfunction

	task fifo_reference_model :: run_phase(uvm_phase phase);
		forever
			begin
				foreach(wr_af[i])
					wr_af[i].get(wr_xtn);
				foreach(rd_af[i])
					rd_af[i].get(rd_xtn);

				update_reference_model(wr_xtn, rd_xtn);

				ref2sb_ap.write(ref_xtn);
				
			end
	endtask

	task fifo_reference_model :: update_reference_model (fifo_txn wr_xtn, fifo_txn rd_xtn);
		
		ref_xtn.rst_n     = wr_xtn.rst_n;
    ref_xtn.chip_sel = wr_xtn.chip_sel;
    ref_xtn.reg_sel  = wr_xtn.reg_sel;
    ref_xtn.reg_addr     = wr_xtn.reg_addr;
    ref_xtn.data_in  = wr_xtn.data_in;
    ref_xtn.write_enb   = wr_xtn.write_enb;
    ref_xtn.read_enb   = rd_xtn.read_enb;

	 	if (!wr_xtn.rst_n) 
			begin
      	reset_all();
      	return;
    	end

			$display("the clear pulse value is %0d", clr_pulse);
			if (clr_pulse) 
				begin
      		fifo_ram.delete();
      		clr_pulse = 0;
					$display("Clearing the fifo due to clear_pulse");
      		ref_xtn.fifo_data_out = 8'h00;
      		ref_xtn.reg_data_out  = 8'h00;
    		end

			if(reg_write_pending)
				begin
					case (reg_write_addr)
          	8'h00: clr_pulse = reg_write_data[1];     
          	8'h08: af_level  = reg_write_data[3:0];
          	8'h0C: ae_level  = reg_write_data[3:0];
        	endcase
					reg_write_pending =0;
				end

		$display("the write pending value is %0d", write_pending);
		$display("the read pending  value is %0d", read_pending );

		if(write_pending)
			begin
				if(!ref_xtn.full)
					fifo_ram.push_back(write_data_pending);
				write_pending =0;
			end

		if(read_pending)
			begin
				if(!ref_xtn.empty)
					ref_xtn.fifo_data_out = fifo_ram.pop_front();
				read_pending = 0;
			end




   		if (wr_xtn.chip_sel) 
				begin
					if (wr_xtn.reg_sel) 
						begin
							if(wr_xtn.write_enb)
								begin
									reg_write_pending = 1;
									reg_write_addr = wr_xtn.reg_addr;
									reg_write_data = wr_xtn.data_in;
								end
        		end
					else  
						begin

        			if (wr_xtn.write_enb) 
          			begin
									write_pending = 1'b1;
									write_data_pending = wr_xtn.data_in;
								end

        			if (rd_xtn.read_enb)
								begin	
          				read_pending = 1'b1;
									$display("The Debug : read_pending is %0d", read_pending);
								end		
      			end
    		end

    	update_flags();
    	update_reg_read();

		  $display("=================================== FROM Reference Model ================================================");
		  $display("\n-----------------------------------------------------------------------------------------------");
			$display("%t REFERENCE MODEL: The queue (fifo_ram) size is %0d", $time, fifo_ram.size());
			$display("The content of the queue are %0p",  fifo_ram);
			$display("The Register Values are :");
			$display("Control Register : %0b", clr_pulse); 
			$display("The Status Register are %0b", status_reg);
			$display("the almost_full level reg : %0b", af_level);
		 	$display("the almost empty level reg : %0b", ae_level);
			$display("Fifo Data Register are %0b", fifo_ram[0]);
			$display("The Fifo Count register are %0b", fifo_ram.size());
			$display("------------------------------------------------------------------------------------------------\n\n");
			`uvm_info(get_type_name(), $sformatf("The Write xtn is \n%s\n\n Read Xtn is \n%s\n\n Reference Xtn is \n%s\n\n", wr_xtn.sprint(), rd_xtn.sprint(), ref_xtn.sprint()), UVM_LOW)
			$display("========================================================================================\n");
  endtask

  task fifo_reference_model :: reset_all();
		fifo_ram.delete();
    clr_pulse      = 0;
    clr_pulse_d1   = 0;
    af_level       = 4'hC;
    ae_level       = 4'h4;

		read_pending = 0;
		write_pending = 0;
		reg_write_pending = 0;
    ref_xtn.full         = 0;
    ref_xtn.empty        = 1;
    ref_xtn.almost_full  = 0;
    ref_xtn.almost_empty = 1;
    ref_xtn.over_flow     = 0;
    ref_xtn.under_flow    = 0;
    ref_xtn.fifo_data_out = 8'h00;
    ref_xtn.reg_data_out  = 8'h00;
  endtask

  task fifo_reference_model :: update_flags();
    int size = fifo_ram.size();

    ref_xtn.full         = (size == 16);
    ref_xtn.empty        = (size == 0);
    ref_xtn.almost_full  = (size >= af_level);
    ref_xtn.almost_empty = (size <= ae_level);

    ref_xtn.under_flow = ref_xtn.empty && rd_xtn.read_enb && wr_xtn.chip_sel && !wr_xtn.reg_sel;
    ref_xtn.over_flow  = ref_xtn.full  && wr_xtn.write_enb && wr_xtn.chip_sel && !wr_xtn.reg_sel;

    status_reg = {2'b00, ref_xtn.under_flow, ref_xtn.over_flow,
                  ref_xtn.almost_empty, ref_xtn.almost_full,
                  ref_xtn.empty, ref_xtn.full};
  endtask

  task fifo_reference_model :: update_reg_read();
    if (!wr_xtn.rst_n || clr_pulse) 
			begin
      	ref_xtn.reg_data_out = 8'h00;
    	end
    else if (wr_xtn.chip_sel && wr_xtn.reg_sel && rd_xtn.read_enb) 
			begin
      	case (wr_xtn.reg_addr)
        	8'h00: ref_xtn.reg_data_out = 8'h00;
        	8'h04: ref_xtn.reg_data_out = status_reg;
        	8'h08: ref_xtn.reg_data_out = {4'h0, af_level};
        	8'h0C: ref_xtn.reg_data_out = {4'h0, ae_level};
        	8'h10: ref_xtn.reg_data_out = ref_xtn.empty ? 8'h00 : fifo_ram[0];
        	8'h14: ref_xtn.reg_data_out = {3'b000, fifo_ram.size()};
        	default: ref_xtn.reg_data_out = 8'hDE;
      	endcase
    	end
    else 
			begin
      	ref_xtn.reg_data_out = 8'h00;
    	end
  endtask
		
	
