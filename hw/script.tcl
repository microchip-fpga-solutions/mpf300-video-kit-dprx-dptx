source ./common/common.tcl
set Prjname "mpf_dprx_dptx_hdmi_v2026p1"
set PrjLocation "./$Prjname"


#variable used in the design
set SimTime 100us
set Effort_Level false
set Multi_Pass_Layout false
set Repair_Min_Delay false

# Remove existing project if present
file delete -force ${PrjLocation}

# Create and configure new project
new_project \
	-name "$Prjname" \
	-location "$PrjLocation" \
	-family "PolarFire" \
	-die $die_eval \
	-package $eval_package \
	-die_voltage $eval_die_voltage \
	-speed $eval_speed \
	-part_range $eval_part_range \
	-hdl "VERILOG"
smartdesign -memory_map_drc_change_error_to_warning 1 -bus_interface_data_width_drc_change_error_to_warning 1 -bus_interface_id_width_drc_change_error_to_warning 1

select_profile -name $synprofile1

select_profile -name $simuprofile1

puts "Project created successfully"

# Core versions and repository paths come from common/common.tcl -- update them
# there, not here. Note the VLNV strings use "..." (not {...}) so Tcl substitutes
# the version variables; braces would pass the literal text "$COREAPB3ver".
download_core -vlnv "Actel:DirectCore:COREAHBL2AHBL_BRIDGE:$COREAHBL2AHBL_BRIDGEver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:COREAHBTOAPB3:$COREAHBTOAPB3ver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:COREAXI4INTERCONNECT:$COREAXI4INTERCONNECTver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:COREAXITOAHBL:$COREAXITOAHBLver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:COREFIFO:$COREFIFOver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:COREI2C:$COREI2Cver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:COREJTAGDEBUG:$COREJTAGDEBUGver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:CORERESET_PF:$CORERESET_PFver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:CoreAHBLite:$CoreAHBLitever" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:CoreAPB3:$CoreAPB3ver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:CoreGPIO:$CoreGPIOver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:CorePCS:$CorePCSver" -location $DirectCoreRepo
download_core -vlnv "Actel:DirectCore:CoreUARTapb:$CoreUARTapbver" -location $DirectCoreRepo
download_core -vlnv "Actel:SgCore:PF_CCC:$PF_CCCver" -location $SgCoreRepo
download_core -vlnv "Actel:SgCore:PF_CRYPTO:$PF_CRYPTOver" -location $SgCoreRepo
download_core -vlnv "Actel:SgCore:PF_DRI:$PF_DRIver" -location $SgCoreRepo
download_core -vlnv "Actel:SgCore:PF_INIT_MONITOR:$PF_INIT_MONITORver" -location $SgCoreRepo
download_core -vlnv "Actel:SgCore:PF_SYSTEM_SERVICES:$PF_SYSTEM_SERVICESver" -location $SgCoreRepo
download_core -vlnv "Actel:SgCore:PF_TX_PLL:$PF_TX_PLLver" -location $SgCoreRepo
download_core -vlnv "Actel:SgCore:PF_XCVR_REF_CLK:$PF_XCVR_REF_CLKver" -location $SgCoreRepo
download_core -vlnv "Actel:SystemBuilder:PF_SRAM_AHBL_AXI:$PF_SRAM_AHBL_AXIver" -location $SgCoreRepo
download_core -vlnv "Actel:SystemBuilder:PF_XCVR_ERM:$PF_XCVR_ERMver" -location $SgCoreRepo
download_core -vlnv "Microchip:SolutionCore:HDMI_TX:$HDMI_TXver" -location $DirectCoreRepo
download_core -vlnv "Microchip:SolutionCore:dp_receiver:$dp_receiverver" -location $DirectCoreRepo
download_core -vlnv "Microchip:SolutionCore:dp_transmitter:$dp_transmitterver" -location $DirectCoreRepo
download_core -vlnv "Microsemi:MiV:MIV_RV32:$MIV_RV32ver" -location $DirectCoreRepo

# Create design
source ./src/1_create_design.tcl

# Constrain design
source ./src/2_constrain_design.tcl

# Implement design
source ./src/4_implement_design.tcl

# Program design
source ./src/5_program_design.tcl

# Close project
close_project -save 1
