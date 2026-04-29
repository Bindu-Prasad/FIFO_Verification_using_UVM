#Makefile for UVM Testbench - fifo uvm Verfication

# SIMULATOR = Questa for Mentor's Questasim

RTL= ../rtl/*.sv
INTERFACE= ../interface/*.sv
work= work #library name
SVTB1= ../tb/top.sv
INC = +incdir+../tb +incdir+../test +incdir+../write_agent +incdir+../read_agent +incdir+../ral_agent
SVTB2 = ../test/fifo_pkg.sv
VSIMOPT= -vopt -voptargs=+acc 
VSIMCOV= -coverage -sva 
VSIMBATCH1= -c -do  " log -r /* ;coverage save -onexit mem_cov1;run -all; exit"
VSIMBATCH2= -c -do  " log -r /* ;coverage save -onexit mem_cov2;run -all; exit"
VSIMBATCH3= -c -do  " log -r /* ;coverage save -onexit mem_cov3;run -all; exit"


help:
	@echo =============================================================================================================
	@echo "! USAGE   	--  make target                  								!"
	@echo "! clean   	=>  clean the earlier log and intermediate files.  						!"
	@echo "! sv_cmp    	=>  Create library and compile the code.           						!"
	@echo "! run_base_test	=>  clean, compile & run the simulation for fifo_base_test in batch mode.			!" 
	@echo "! run_reset_test	=>  clean, compile & run the simulation for reset_test in batch mode.			!" 
	@echo "! run_random_test	=>  clean, compile & run the simulation for random_test in batch mode.			!" 
	@echo "! view_wave1 =>  To view the waveform of fifo_base_test	    							!" 
	@echo "! view_wave2 =>  To view the waveform of reset_test	    							!" 
	@echo "! view_wave3 =>  To view the waveform of random_test	    							!" 
	@echo "! regress    =>  clean, compile and run all testcases in batch mode.		    				!"
	@echo "! report     =>  To merge coverage reports for all testcases and  convert to html format.			!"
	@echo "! cov        =>  To open merged coverage report in html format.							!"
	@echo ====================================================================================================================

# ----------------------------- Start of Definitions for Mentor's Questa Specific Targets -------------------------------#

sv_cmp:
	vlib $(work)
	vmap work $(work)
	vlog -work $(work) $(INTERFACE) $(RTL) $(INC) $(SVTB2) $(SVTB1) 	
	
run_base_test: sv_cmp
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH1)  -wlf wave_file1.wlf -l test1.log  -sv_seed random  work.top +UVM_TESTNAME=fifo_base_test
	vcover report  -cvg  -details -assert -directive -html mem_cov1
	
run_reset_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH2)  -wlf wave_file2.wlf -l test2.log  -sv_seed random  work.top +UVM_TESTNAME=reset_test
	vcover report  -cvg  -details -assert -directive -html mem_cov2
	
run_random_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH3)  -wlf wave_file3.wlf -l test3.log  -sv_seed 1052259834  work.top +UVM_TESTNAME=random_test
	vcover report  -cvg  -details -assert -directive -html mem_cov3
	

view_wave1:
	vsim -view wave_file1.wlf
	
view_wave2:
	vsim -view wave_file2.wlf
	
view_wave3:
	vsim -view wave_file3.wlf
	

report:
	vcover merge fifo_cov fifo_cov1.ucdb fifo_cov2.ucdb fifo_cov3.ucdb
	vcover report -cvg -details -html fifo_cov
	
regress: clean run_base_test run_reset_test run_random_test report cov

cov:
	firefox covhtmlreport/index.html&
	
clean:
	del /Q modelsim.* *.ucdb transcript* vlog.* vsim.wlf fifo_cov* fcover* covhtml* vcover* *.log *.wlf
	rm -rf work covhtmlreport	
	clear

# ----------------------------- End of Definitions for Mentor's Questa Specific Targets -------------------------------#
