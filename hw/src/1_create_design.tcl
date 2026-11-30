#Importing and Linking all the HDL source files used in the design
import_files -library work -hdl_source ./src/hdl/dprx_10b_err_sync.v
import_files -library work -hdl_source ./src/hdl/lane_inversion.v
import_files -library work -hdl_source ./src/hdl/reset_sync.v
import_files -library work -hdl_source ./src/hdl/reset_sync_rx.v
import_files -library work -hdl_source ./src/hdl/apb3_cts.v
import_files -library work -hdl_source ./src/hdl/dprx_to_legacy_dptx_pixel_adapter.v
 build_design_hierarchy

#apb3_cts is an HDL-defined SmartDesign core (create_hdl_core + bus-interface
#definition). Source it before any component that references it.
source ./src/components/apb3_cts.tcl
 build_design_hierarchy

#Sourcing the Tcl files for creating individual components under the top level
#--- Processor subsystem cores
source ./src/components/MIV_RV32_C0.tcl
source ./src/components/CoreAHBLite_C1.tcl
source ./src/components/COREAHBL2AHBL_BRIDGE_C0.tcl
source ./src/components/COREAHBL2AHBL_BRIDGE_C1.tcl
source ./src/components/COREAHBTOAPB3_C1.tcl
source ./src/components/COREAXI4INTERCONNECT_C0.tcl
source ./src/components/CoreAPB3_C0.tcl
source ./src/components/COREAXITOAHBL_C0.tcl
source ./src/components/CoreGPIO_C0.tcl
source ./src/components/COREI2C_C0.tcl
source ./src/components/COREJTAGDEBUG_C0.tcl
source ./src/components/CoreUARTapb_C0.tcl
source ./src/components/PF_SRAM_AHBL_AXI_C0.tcl
source ./src/components/PF_CRYPTO_C0.tcl
source ./src/components/PF_SYSTEM_SERVICES_C0.tcl
#--- Clocking and reset cores
source ./src/components/PF_CCC_C0.tcl
source ./src/components/PF_CCC_C1.tcl
source ./src/components/PF_CCC_C2.tcl
source ./src/components/PF_CCC_C3.tcl
source ./src/components/CORERESET_PF_C0.tcl
source ./src/components/CORERESET_PF_C1.tcl
source ./src/components/CORERESET_PF_C3.tcl
source ./src/components/CORERESET_PF_C4.tcl
source ./src/components/PF_INIT_MONITOR_C0.tcl
#--- Transceiver, PLL and DRI cores
source ./src/components/PF_XCVR_ERM_C2.tcl
source ./src/components/PF_XCVR_ERM_C3.tcl
source ./src/components/PF_XCVR_REF_CLK_C0.tcl
source ./src/components/PF_XCVR_REF_CLK_C1.tcl
source ./src/components/PF_TX_PLL_C0.tcl
source ./src/components/hsi_txpll.tcl
source ./src/components/PF_DRI_C0.tcl
#--- DisplayPort Rx and Tx solution cores plus their fabric PCS
source ./src/components/dp_receiver_C0.tcl
source ./src/components/dp_transmitter_C0.tcl
source ./src/components/CorePCS_C0.tcl
source ./src/components/pcs_encoder.tcl
#--- HDMI TX solution core, audio-forwarding FIFO, and DP RX → HDMI TX video FIFO
source ./src/components/HDMI_TX_C0.tcl
source ./src/components/COREFIFO_C0.tcl
source ./src/components/COREFIFO_C1.tcl
#PF_SRAM_AHBL_AXI builds its own PF_TPSRAM sub-core. create_and_configure_core only
#configures it, so it must be generated explicitly - otherwise the sub-core HDL is never
#emitted and synthesis fails with "Reference to undefined module".
generate_component -component_name {PF_SRAM_AHBL_AXI_C0}
 build_design_hierarchy
#Sourcing the Tcl files for the SmartDesign levels, bottom-up
source ./src/components/Reset.tcl
 build_design_hierarchy
source ./src/components/clocks_resets.tcl
 build_design_hierarchy
source ./src/components/dp_rx_top.tcl
 build_design_hierarchy
source ./src/components/DISPLAY_PORT_RX_TOP.tcl
 build_design_hierarchy
source ./src/components/DISPLAY_PORT_TX_TOP.tcl
 build_design_hierarchy
source ./src/components/PROC_SUBSYSTEM.tcl
 build_design_hierarchy
source ./src/components/Passthrough_top.tcl
 build_design_hierarchy
set_root -module {Passthrough_top::work}
save_project
file copy -force "./src/softconsole/dprx_dptx_hdmi_passthrough.hex" "./$Prjname/dprx_dptx_hdmi_passthrough.hex"
puts "Design generated successfully
"
