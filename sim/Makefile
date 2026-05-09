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
VSIMBATCH4= -c -do  " log -r /* ;coverage save -onexit mem_cov4;run -all; exit"
VSIMBATCH5= -c -do  " log -r /* ;coverage save -onexit mem_cov5;run -all; exit"
VSIMBATCH6= -c -do  " log -r /* ;coverage save -onexit mem_cov6;run -all; exit"
VSIMBATCH7= -c -do  " log -r /* ;coverage save -onexit mem_cov7;run -all; exit"
VSIMBATCH8= -c -do  " log -r /* ;coverage save -onexit mem_cov8;run -all; exit"
VSIMBATCH9= -c -do  " log -r /* ;coverage save -onexit mem_cov9;run -all; exit"


help:
	@echo =====================================================================================================================
	@echo "! USAGE   	  --  make target                  								!"
	@echo "! clean   	  =>  clean the earlier log and intermediate files.  						!"
	@echo "! sv_cmp    	  =>  Create library and compile the code.           						!"
	@echo "! run_base_test	  =>  clean, compile & run the simulation for fifo_base_test in batch mode.			!" 
	@echo "! run_reset_test	  =>  clean, compile & run the simulation for reset_test in batch mode.				!" 
	@echo "! run_random_test  =>  clean, compile & run the simulation for random_test in batch mode.			!" 
	@echo "! run_wr_rd_test	  =>  clean, compile & run the simulation for fifo_write_read_test in batch mode.		!" 
	@echo "! run_reg_rd_test  =>  clean, compile & run the simulation for fifo_register_read_test in batch mode.		!" 
	@echo "! run_dsb_test     =>  clean, compile & run the simulation for fifo_disable_test in batch mode.			!" 
	@echo "! run_builtin_test     =>  clean, compile & run the simulation for fifo_builtin_seq_test in batch mode.		!" 
	@echo "! run_ral_test     =>  clean, compile & run the simulation for fifo_ral_frontdoor_test in batch mode.		!" 
	@echo "! run_dfseq_test     =>  clean, compile & run the simulation for fifo_default_sequence_test in batch mode.	!" 
	@echo "! view_wave1       =>  To view the waveform of fifo_base_test	    						!" 
	@echo "! view_wave2       =>  To view the waveform of reset_test	    						!" 
	@echo "! view_wave3       =>  To view the waveform of random_test	    						!" 
	@echo "! view_wave4       =>  To view the waveform of fifo_write_read_test	    					!" 
	@echo "! view_wave5       =>  To view the waveform of fifo_register_read_test	    					!" 
	@echo "! view_wave6       =>  To view the waveform of fifo_disable_test	    	  					!" 
	@echo "! view_wave7       =>  To view the waveform of fifo_builtin_seq_test	    	  				!" 
	@echo "! view_wave8       =>  To view the waveform of fifo_ral_frontdoor_test	    	  				!" 
	@echo "! view_wave9       =>  To view the waveform of fifo_default_sequence_test  	  				!" 
	@echo "! regress          =>  clean, compile and run all testcases in batch mode.		    			!"
	@echo "! report           =>  To merge coverage reports for all testcases and  convert to html format.			!"
	@echo "! cov              =>  To open merged coverage report in html format.						!"
	@echo ====================================================================================================================

# ----------------------------- Start of Definitions for Mentor's Questa Specific Targets -------------------------------#

sv_cmp:
	vlib $(work)
	vmap work $(work)
	vlog -work $(work) $(INTERFACE) $(RTL) $(INC) $(SVTB2) $(SVTB1) 	
	
run_base_test: sv_cmp
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH1)  -wlf wave_file1.wlf -l test1.log  -sv_seed random  work.top +UVM_TESTNAME=fifo_base_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov1
	
run_reset_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH2)  -wlf wave_file2.wlf -l test2.log  -sv_seed 889221910  work.top +UVM_TESTNAME=reset_test
	vcover report  -cvg  -details   -assert -directive  -cvg -code bcefst -html mem_cov2

run_random_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH3) -assertdebug -wlf wave_file3.wlf -l test3.log  -sv_seed 840632338  work.top +UVM_TESTNAME=random_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov3
	
run_wr_rd_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH4)  -wlf wave_file4.wlf -l test4.log  -sv_seed 1759218370  work.top +UVM_TESTNAME=fifo_write_read_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov4
	
run_reg_rd_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH5)  -wlf wave_file5.wlf -l test5.log  -sv_seed 874384490  work.top +UVM_TESTNAME=fifo_register_read_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov5
	
run_dsb_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH6)  -wlf wave_file6.wlf -l test6.log  -sv_seed 406876266  work.top +UVM_TESTNAME=fifo_disable_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov6
	
run_builtin_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH7)  -wlf wave_file7.wlf -l test7.log  -sv_seed random  work.top +UVM_TESTNAME=fifo_builtin_seq_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov7
	
run_ral_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH8)  -wlf wave_file8.wlf -l test8.log  -sv_seed random  work.top +UVM_TESTNAME=fifo_ral_frontdoor_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov8
	
run_dfseq_test: 
	vsim -cvgperinstance $(VSIMOPT) $(VSIMCOV) $(VSIMBATCH9)  -wlf wave_file9.wlf -l test9.log  -sv_seed 759227354  work.top +UVM_TESTNAME=fifo_default_sequence_test
	vcover report  -cvg  -details  -assert -directive  -cvg -code bcefst -html mem_cov9
	

view_wave1:
	vsim -view wave_file1.wlf
	
view_wave2:
	vsim -view wave_file2.wlf
	
view_wave3:
	vsim -view wave_file3.wlf
	
view_wave4:
	vsim -view wave_file4.wlf
	
view_wave5:
	vsim -view wave_file5.wlf
	
view_wave6:
	vsim -view wave_file6.wlf
	
view_wave7:
	vsim -view wave_file7.wlf
	
view_wave8:
	vsim -view wave_file8.wlf
	
view_wave9:
	vsim -view wave_file9.wlf
	

report:
	vcover merge fifo_cov mem_cov1 mem_cov2 mem_cov3 mem_cov4 mem_cov5 mem_cov6 mem_cov7 mem_cov8
	vcover report -cvg -details -assert -directive  -cvg -code bcefst -html fifo_cov
	
regress: clean run_base_test run_reset_test run_random_test run_wr_rd_test run_reg_rd_test run_dsb_test run_dfseq_test report
	grep "UVM_ERROR" ./* -nr 
	grep "Assertion error" ./* -nr 

cov:
	firefox covhtmlreport/index.html&
	
clean:
	del /Q modelsim.* *.ucdb transcript* vlog.* vsim.wlf fifo_cov* fcover* covhtml* vcover* *.log *.wlf
	rm -rf work covhtmlreport	
	clear

# ----------------------------- End of Definitions for Mentor's Questa Specific Targets -------------------------------#
