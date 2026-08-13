# Creating SmartDesign "dp_rx_top"
set sd_name {dp_rx_top}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {PIXEL_CLK_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {RESETN_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_aux_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_aux_rx_io_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane0_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane1_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane2_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane3_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pclk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {penable_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {prst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {psel_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pwrite_i} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TVALID_O} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_tx_en_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_tx_io_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {hpd_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {int_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pixel_val_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pready_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {vsync_o} -port_direction {OUT}


# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane0_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane1_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane2_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane3_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {paddr_i} -port_direction {IN} -port_range {[15:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {pwdata_i} -port_direction {IN} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {xcvr_rx_ready_i} -port_direction {IN} -port_range {[3:0]}

sd_create_bus_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TDATA_O} -port_direction {OUT} -port_range {[23:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TID_O} -port_direction {OUT} -port_range {[3:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TLAST_O} -port_direction {OUT} -port_range {[3:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {pixel_data_o} -port_direction {OUT} -port_range {[191:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {prdata_o} -port_direction {OUT} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {pslverr_o} -port_direction {OUT} -port_range {[1:0]}


# Create top level Bus interface Ports
sd_create_bif_port -sd_name ${sd_name} -port_name {APB_Slave_IF} -port_bif_vlnv {AMBA:AMBA2:APB:r0p0} -port_bif_role {slave} -port_bif_mapping {\
"PADDR:paddr_i" \
"PSELx:psel_i" \
"PENABLE:penable_i" \
"PWRITE:pwrite_i" \
"PRDATA:prdata_o" \
"PWDATA:pwdata_i" \
"PREADY:pready_o" \
"PSLVERR:pslverr_o" } 

sd_create_bif_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio} -port_bif_vlnv {AMBA:AMBA4:AXI4Stream:r0p0_1} -port_bif_role {master} -port_bif_mapping {\
"TVALID:AXI4Stream_Initiator_IF_Audio_AUDIO_TVALID_O" \
"TDATA:AXI4Stream_Initiator_IF_Audio_AUDIO_TDATA_O" \
"TLAST:AXI4Stream_Initiator_IF_Audio_AUDIO_TLAST_O" \
"TID:AXI4Stream_Initiator_IF_Audio_AUDIO_TID_O" } 

# Add CorePCS_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CorePCS_C0} -instance_name {CorePCS_C0_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {CorePCS_C0_0:EPCS_PWRDN}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0:EPCS_RxVAL} -value {VCC}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0:EPCS_RxIDLE} -value {GND}



# Add CorePCS_C0_0_1 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CorePCS_C0} -instance_name {CorePCS_C0_0_1}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_1:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {CorePCS_C0_0_1:EPCS_PWRDN}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_1:EPCS_RxVAL} -value {VCC}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_1:EPCS_RxIDLE} -value {GND}



# Add CorePCS_C0_0_2 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CorePCS_C0} -instance_name {CorePCS_C0_0_2}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_2:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {CorePCS_C0_0_2:EPCS_PWRDN}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_2:EPCS_RxVAL} -value {VCC}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_2:EPCS_RxIDLE} -value {GND}



# Add CorePCS_C0_0_3 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CorePCS_C0} -instance_name {CorePCS_C0_0_3}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_3:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {CorePCS_C0_0_3:EPCS_PWRDN}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_3:EPCS_RxVAL} -value {VCC}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {CorePCS_C0_0_3:EPCS_RxIDLE} -value {GND}



# Add dp_receiver_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {dp_receiver_C0} -instance_name {dp_receiver_0}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_K_I} -pin_slices {[11:8]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_K_I} -pin_slices {[15:12]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_K_I} -pin_slices {[3:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_K_I} -pin_slices {[7:4]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_DATA_I} -pin_slices {[127:96]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_DATA_I} -pin_slices {[31:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_DATA_I} -pin_slices {[63:32]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:DP_LANE_DATA_I} -pin_slices {[95:64]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:PCS_ERR_I} -pin_slices {[0:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:PCS_ERR_I} -pin_slices {[1:1]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:PCS_ERR_I} -pin_slices {[2:2]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_receiver_0:PCS_ERR_I} -pin_slices {[3:3]}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {dp_receiver_0:AXI4Stream_Initiator_IF_Audio} -pin_names {dp_receiver_0:AUDIO_TVALID_O}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {dp_receiver_0:AXI4Stream_Initiator_IF_Audio} -pin_names {dp_receiver_0:AUDIO_TDATA_O}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {dp_receiver_0:AXI4Stream_Initiator_IF_Audio} -pin_names {dp_receiver_0:AUDIO_TLAST_O}
sd_show_bif_pins -sd_name ${sd_name} -bif_pin_name {dp_receiver_0:AXI4Stream_Initiator_IF_Audio} -pin_names {dp_receiver_0:AUDIO_TID_O}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {dp_receiver_0:MVID_VAL_O}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {dp_receiver_0:MVID_O}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {dp_receiver_0:NVID_O}



# Add dprx_10b_err_sync_0 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {dprx_10b_err_sync} -hdl_file {hdl\dprx_10b_err_sync.v} -instance_name {dprx_10b_err_sync_0}



# Add dprx_10b_err_sync_1 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {dprx_10b_err_sync} -hdl_file {hdl\dprx_10b_err_sync.v} -instance_name {dprx_10b_err_sync_1}



# Add dprx_10b_err_sync_2 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {dprx_10b_err_sync} -hdl_file {hdl\dprx_10b_err_sync.v} -instance_name {dprx_10b_err_sync_2}



# Add dprx_10b_err_sync_3 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {dprx_10b_err_sync} -hdl_file {hdl\dprx_10b_err_sync.v} -instance_name {dprx_10b_err_sync_3}



# Add dprx_10b_lane_mux_0 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {dprx_10b_lane_mux} -hdl_file {hdl\lane_inversion.v} -instance_name {dprx_10b_lane_mux_0}



# Add reset_sync_1 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_d} -hdl_file {hdl\reset_sync.v} -instance_name {reset_sync_1}



# Add reset_sync_2 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_d} -hdl_file {hdl\reset_sync.v} -instance_name {reset_sync_2}



# Add reset_sync_3 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_d} -hdl_file {hdl\reset_sync.v} -instance_name {reset_sync_3}



# Add reset_sync_4 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_d} -hdl_file {hdl\reset_sync.v} -instance_name {reset_sync_4}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:ALIGNED" "dprx_10b_err_sync_0:aligned_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:EPCS_RxCLK" "dp_receiver_0:LANE0_RXCLK_I" "dprx_10b_err_sync_0:dpclk_i" "dprx_10b_lane_mux_0:lane_0_clk_i" "dprx_lane0_rxclk" "reset_sync_1:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:EPCS_RxERR" "dprx_10b_err_sync_0:rxerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:EPCS_RxRSTn" "CorePCS_C0_0:RESET_N" "CorePCS_C0_0:WA_RSTn" "CorePCS_C0_0_1:EPCS_RxRSTn" "CorePCS_C0_0_1:RESET_N" "CorePCS_C0_0_1:WA_RSTn" "CorePCS_C0_0_2:EPCS_RxRSTn" "CorePCS_C0_0_2:RESET_N" "CorePCS_C0_0_2:WA_RSTn" "CorePCS_C0_0_3:EPCS_RxRSTn" "CorePCS_C0_0_3:RESET_N" "CorePCS_C0_0_3:WA_RSTn" "dp_receiver_0:PCS_RSTN_O" "reset_sync_1:rst_n_i" "reset_sync_2:rst_n_i" "reset_sync_3:rst_n_i" "reset_sync_4:rst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:ALIGNED" "dprx_10b_err_sync_1:aligned_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:EPCS_RxCLK" "dp_receiver_0:LANE1_RXCLK_I" "dprx_10b_err_sync_1:dpclk_i" "dprx_10b_lane_mux_0:lane_1_clk_i" "dprx_lane1_rxclk" "reset_sync_4:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:EPCS_RxERR" "dprx_10b_err_sync_1:rxerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:ALIGNED" "dprx_10b_err_sync_2:aligned_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:EPCS_RxCLK" "dp_receiver_0:LANE2_RXCLK_I" "dprx_10b_err_sync_2:dpclk_i" "dprx_10b_lane_mux_0:lane_2_clk_i" "dprx_lane2_rxclk" "reset_sync_2:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:EPCS_RxERR" "dprx_10b_err_sync_2:rxerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:ALIGNED" "dprx_10b_err_sync_3:aligned_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:EPCS_RxCLK" "dp_receiver_0:LANE3_RXCLK_I" "dprx_10b_err_sync_3:dpclk_i" "dprx_10b_lane_mux_0:lane_3_clk_i" "dprx_lane3_rxclk" "reset_sync_3:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:EPCS_RxERR" "dprx_10b_err_sync_3:rxerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PIXEL_CLK_I" "dp_receiver_0:PIXEL_CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"RESETN_I" "dp_receiver_0:RESETN_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_tx_en_o" "dp_receiver_0:AUX_TX_EN_O" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_tx_io_o" "dp_receiver_0:AUX_TX_IO_O" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:AUX_CLK_I" "dprx_aux_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:AUX_RX_IO_I" "dprx_aux_rx_io_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:DPCLK_I" "dprx_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:HPD_O" "hpd_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:INT_O" "int_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PCLK_I" "dprx_10b_err_sync_0:pclk_i" "dprx_10b_err_sync_1:pclk_i" "dprx_10b_err_sync_2:pclk_i" "dprx_10b_err_sync_3:pclk_i" "pclk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PCS_ERR_I[0:0]" "dprx_10b_err_sync_3:sync_err_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PCS_ERR_I[1:1]" "dprx_10b_err_sync_2:sync_err_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PCS_ERR_I[2:2]" "dprx_10b_err_sync_1:sync_err_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PCS_ERR_I[3:3]" "dprx_10b_err_sync_0:sync_err_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PIXEL_VAL_O" "pixel_val_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PRST_N_I" "dprx_10b_err_sync_0:prst_n_i" "dprx_10b_err_sync_1:prst_n_i" "dprx_10b_err_sync_2:prst_n_i" "dprx_10b_err_sync_3:prst_n_i" "prst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:V_SYNC_O" "vsync_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_err_sync_0:dprst_n_i" "dprx_10b_lane_mux_0:lane_0_rst_n_i" "reset_sync_1:rst_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_err_sync_1:dprst_n_i" "dprx_10b_lane_mux_0:lane_1_rst_n_i" "reset_sync_4:rst_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_err_sync_2:dprst_n_i" "dprx_10b_lane_mux_0:lane_2_rst_n_i" "reset_sync_2:rst_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_err_sync_3:dprst_n_i" "dprx_10b_lane_mux_0:lane_3_rst_n_i" "reset_sync_3:rst_n_o" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:B_CERR" "dprx_10b_err_sync_0:b_cerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:CODE_ERR_N" "dprx_10b_err_sync_0:code_err_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:EPCS_RxDATA" "dprx_10b_lane_mux_0:lane0_dout_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:RD_ERR" "dprx_10b_err_sync_0:rderr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:RX_DATA" "dp_receiver_0:DP_LANE_DATA_I[127:96]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0:RX_K_CHAR" "dp_receiver_0:DP_LANE_K_I[15:12]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:B_CERR" "dprx_10b_err_sync_1:b_cerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:CODE_ERR_N" "dprx_10b_err_sync_1:code_err_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:EPCS_RxDATA" "dprx_10b_lane_mux_0:lane1_dout_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:RD_ERR" "dprx_10b_err_sync_1:rderr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:RX_DATA" "dp_receiver_0:DP_LANE_DATA_I[95:64]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_1:RX_K_CHAR" "dp_receiver_0:DP_LANE_K_I[11:8]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:B_CERR" "dprx_10b_err_sync_2:b_cerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:CODE_ERR_N" "dprx_10b_err_sync_2:code_err_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:EPCS_RxDATA" "dprx_10b_lane_mux_0:lane2_dout_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:RD_ERR" "dprx_10b_err_sync_2:rderr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:RX_DATA" "dp_receiver_0:DP_LANE_DATA_I[63:32]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_2:RX_K_CHAR" "dp_receiver_0:DP_LANE_K_I[7:4]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:B_CERR" "dprx_10b_err_sync_3:b_cerr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:CODE_ERR_N" "dprx_10b_err_sync_3:code_err_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:EPCS_RxDATA" "dprx_10b_lane_mux_0:lane3_dout_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:RD_ERR" "dprx_10b_err_sync_3:rderr_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:RX_DATA" "dp_receiver_0:DP_LANE_DATA_I[31:0]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CorePCS_C0_0_3:RX_K_CHAR" "dp_receiver_0:DP_LANE_K_I[3:0]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:PIXEL_DATA_O" "pixel_data_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_receiver_0:XCVR_RX_READY_I" "xcvr_rx_ready_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_lane_mux_0:lane0_din_i" "dprx_lane0_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_lane_mux_0:lane1_din_i" "dprx_lane1_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_lane_mux_0:lane2_din_i" "dprx_lane2_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_10b_lane_mux_0:lane3_din_i" "dprx_lane3_rxdata" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"APB_Slave_IF" "dp_receiver_0:APB_Slave_IF" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AXI4Stream_Initiator_IF_Audio" "dp_receiver_0:AXI4Stream_Initiator_IF_Audio" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "dp_rx_top"
generate_component -component_name ${sd_name}
