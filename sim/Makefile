#Makefile for UVM Testbench - fifo uvm Verfication

# SIMULATOR = Questa for Mentor's Questasim

RTL= ../rtl/*.sv
INTERFACE= ../interface/*.sv
work= work #library name
SVTB1= ../tb/top.sv
INC = +incdir+../tb +incdir+../test +incdir+../write_agent +incdir+../read_agent 
SVTB2 = ../test/fifo_pkg.sv
VSIMOPT= -vopt -voptargs=+acc 
VSIMCOV= -coverage -sva 
VSIMBATCH1= -c -do  " log -r /* ;coverage save -onexit mem_cov1;run -all; exit"


help:
	@echo =============================================================================================================
	@echo "! USAGE   	--  make target                  								!"
	@echo "! clean   	=>  clean the earlier log and intermediate files.  						!"
	@echo "! sv_cmp    	=>  Create library and compile the code.           						!"
	@echo "! run_test	=>  clean, compile & run the simulation for fifo_base_test in batch mode.				!" 
	@echo "! view_wave1 =>  To view the waveform of fifo_base_test	    							!" 
	@echo "! regress    =>  clean, compile and run all testcases in batch mode.		    				!"
	@echo "! report     =>  To merge coverage reports for all testcases and  convert to html format.			!"
	@echo "! cov        =>  To open merged coverage report in html format.							!"
	@echo ====================================================================================================================

# ----------------------------- Start of Definitions for Mentor's Questa Specific Targets -------------------------------#

sv_cmp:
	vlib $(work)
	vmap work $(work)
	vlog -work $(work) $(INTERFACE) $(RTL) $(INC) $(SVTB2) $(SVTB1) 	
	
run_test: sv_cmp
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH1)  -wlf wave_file1.wlf -l test1.log  -sv_seed random  work.top +UVM_TESTNAME=fifo_base_test
	vcover report  -cvg  -details -assert -directive -html mem_cov1
	

view_wave1:
	vsim -view wave_file1.wlf
	

report:
	vcover merge fifo_cov fifo_cov1.ucdb fifo_cov2.ucdb fifo_cov3.ucdb fifo_cov4.ucdb
	vcover report -cvg -details -html fifo_cov
	
regress: clean run_test report cov

cov:
	firefox covhtmlreport/index.html&
	
clean:
	del /Q modelsim.* *.ucdb transcript* vlog.* vsim.wlf fifo_cov* fcover* covhtml* vcover* *.log *.wlf
	rm -rf work covhtmlreport	
	clear

# ----------------------------- End of Definitions for Mentor's Questa Specific Targets -------------------------------#
