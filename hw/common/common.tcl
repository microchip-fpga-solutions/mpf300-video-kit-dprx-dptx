#==============================================================================
# Central table of IP-core versions, tool profiles and device information.
#
# This is the ONE place to update when moving to a new Libero or IP release:
# script.tcl builds every download_core VLNV from these variables, so a version
# bump here propagates to the whole flow. One variable per core (a core used at
# several instances -- PF_CCC, CorePCS, CORERESET_PF -- still has a single
# version, so it appears once).
#==============================================================================

#--- DirectCore
set COREAHBL2AHBL_BRIDGEver {2.2.100}
set COREAHBTOAPB3ver        {3.2.101}
set COREAXI4INTERCONNECTver {2.9.100}
set COREAXITOAHBLver        {3.6.101}
set COREFIFOver             {4.0.139}
set COREI2Cver              {7.2.101}
set COREJTAGDEBUGver        {4.0.100}
set CORERESET_PFver         {2.3.100}
set CoreAHBLitever          {6.1.101}
set CoreAPB3ver             {4.2.100}
set CoreGPIOver             {3.2.102}
set CorePCSver              {3.5.106}
set CoreUARTapbver          {5.7.100}

#--- SgCore
set PF_CCCver               {2.2.222}
set PF_CRYPTOver            {1.0.111}
set PF_DRIver               {1.1.104}
set PF_INIT_MONITORver      {2.0.308}
set PF_SYSTEM_SERVICESver   {3.0.104}
set PF_TX_PLLver            {2.0.304}
set PF_XCVR_REF_CLKver      {1.0.103}

#--- SystemBuilder
set PF_SRAM_AHBL_AXIver     {1.2.116}
set PF_XCVR_ERMver          {3.1.206}

#--- Solution cores / processor
set dp_receiverver          {2.3.2}
set dp_transmitterver       {2.2.0}
set HDMI_TXver              {5.7.0}
set MIV_RV32ver             {3.1.200}

#--- IP catalog repositories
set DirectCoreRepo {www.microchip-ip.com/repositories/DirectCore}
set SgCoreRepo     {www.microchip-ip.com/repositories/SgCore}

#tool profiles
set synprofile1 {Synplify Pro ME}
set simuprofile1 {QuestaSim ME}

#device details
set die_eval {MPF300T}
set eval_package {FCG1152}
set eval_part_range {EXT}
set eval_die_voltage {1.0}
set eval_speed {-1}

#root SmartDesign of the design
set root_module {Passthrough_top}

# A common procedure called by all tests.

# Computes the runtime for each command run in Libero

proc run_tool_wrapper { cmd } {

# get tool name from the command

regexp {run_tool\s+-name\s+\{*(\w*)\}*} $cmd full1 tool;

puts "Starting $tool command";

set full_cmd  "time \{ $cmd \}" ;

set TIME_start [clock seconds];

set runtime [eval $full_cmd ];

set TIME_taken [expr [clock seconds] - $TIME_start];

puts  "\nRUNTIME:$tool=$TIME_taken secs\n";

set runtime_secs [ expr [lindex $runtime 0]/1000000];

puts "\nRUNTIME_bytime:$tool=$runtime_secs secs\n";
}
