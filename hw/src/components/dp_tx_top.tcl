# Creating SmartDesign "dp_tx_top"
set sd_name {dp_tx_top}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TLAST_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TVALID_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {audio_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {audio_rst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_rst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_rx_io_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_hpd_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_rst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pclk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {penable_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pixel_val_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {prst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {psel_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pwrite_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {vclk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {vsync_i} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TREADY_O} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_tx_en_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_tx_io_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_int_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pready_o} -port_direction {OUT}


# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TDATA_I} -port_direction {IN} -port_range {[23:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TID_I} -port_direction {IN} -port_range {[2:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {PIXEL_DATA_I} -port_direction {IN} -port_range {[95:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {paddr_i} -port_direction {IN} -port_range {[15:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {pwdata_i} -port_direction {IN} -port_range {[31:0]}

sd_create_bus_port -sd_name ${sd_name} -port_name {dptx_lane0_txdata} -port_direction {OUT} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dptx_lane1_txdata} -port_direction {OUT} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dptx_lane2_txdata} -port_direction {OUT} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dptx_lane3_txdata} -port_direction {OUT} -port_range {[39:0]}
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

sd_create_bif_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF} -port_bif_vlnv {AMBA:AMBA4:AXI4Stream:r0p0_1} -port_bif_role {slave} -port_bif_mapping {\
"TVALID:Audio_AXIS_Slave_IF_AUDIO_TVALID_I" \
"TREADY:Audio_AXIS_Slave_IF_AUDIO_TREADY_O" \
"TDATA:Audio_AXIS_Slave_IF_AUDIO_TDATA_I" \
"TLAST:Audio_AXIS_Slave_IF_AUDIO_TLAST_I" \
"TID:Audio_AXIS_Slave_IF_AUDIO_TID_I" } 

# Add dp_transmitter_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {dp_transmitter_C0} -instance_name {dp_transmitter_C0_0}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_K_O} -pin_slices {[11:8]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_K_O} -pin_slices {[15:12]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_K_O} -pin_slices {[3:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_K_O} -pin_slices {[7:4]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_DATA_O} -pin_slices {[127:96]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_DATA_O} -pin_slices {[31:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_DATA_O} -pin_slices {[63:32]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_transmitter_C0_0:DP_LANE_DATA_O} -pin_slices {[95:64]}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {dp_transmitter_C0_0:ASYNC_MVID_I} -value {GND}



# Add pcs_encoder_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {pcs_encoder} -instance_name {pcs_encoder_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_0:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_0:EPCS_PWRDN}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_0:EPCS_TXOOB}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_0:EPCS_TxVAL}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_0:INVALID_K}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_0:FORCE_DISP} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_0:DISP_SEL} -value {GND}



# Add pcs_encoder_1 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {pcs_encoder} -instance_name {pcs_encoder_1}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_1:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_1:EPCS_PWRDN}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_1:EPCS_TXOOB}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_1:EPCS_TxVAL}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_1:INVALID_K}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_1:FORCE_DISP} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_1:DISP_SEL} -value {GND}



# Add pcs_encoder_2 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {pcs_encoder} -instance_name {pcs_encoder_2}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_2:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_2:EPCS_PWRDN}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_2:EPCS_TXOOB}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_2:EPCS_TxVAL}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_2:INVALID_K}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_2:FORCE_DISP} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_2:DISP_SEL} -value {GND}



# Add pcs_encoder_3 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {pcs_encoder} -instance_name {pcs_encoder_3}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_3:EPCS_READY} -value {VCC}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_3:EPCS_PWRDN}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_3:EPCS_TXOOB}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_3:EPCS_TxVAL}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {pcs_encoder_3:INVALID_K}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_3:FORCE_DISP} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {pcs_encoder_3:DISP_SEL} -value {GND}



# Add reset_sync_d_1 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_d} -hdl_file {hdl\reset_sync.v} -instance_name {reset_sync_d_1}



# Add reset_sync_d_1_0 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_d} -hdl_file {hdl\reset_sync.v} -instance_name {reset_sync_d_1_0}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"audio_clk_i" "dp_transmitter_C0_0:AUDIO_CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"audio_rst_n_i" "dp_transmitter_C0_0:AUDIO_RST_N_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_clk_i" "dp_transmitter_C0_0:AUX_CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_rst_n_i" "dp_transmitter_C0_0:AUX_RST_N_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:AUX_RX_IO_I" "dptx_aux_rx_io_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:AUX_TX_EN_O" "dptx_aux_tx_en_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:AUX_TX_IO_O" "dptx_aux_tx_io_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DPCLK_I" "dptx_clk_i" "pcs_encoder_0:EPCS_TxCLK" "pcs_encoder_1:EPCS_TxCLK" "pcs_encoder_2:EPCS_TxCLK" "pcs_encoder_3:EPCS_TxCLK" "reset_sync_d_1:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DPRST_N_I" "pcs_encoder_0:EPCS_TxRSTn" "pcs_encoder_0:RESET_N" "pcs_encoder_1:EPCS_TxRSTn" "pcs_encoder_1:RESET_N" "pcs_encoder_2:EPCS_TxRSTn" "pcs_encoder_2:RESET_N" "pcs_encoder_3:EPCS_TxRSTn" "pcs_encoder_3:RESET_N" "reset_sync_d_1:rst_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:HPD_I" "dptx_hpd_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:INT_O" "dptx_int_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:PCLK_I" "pclk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:PIXEL_VAL_I" "pixel_val_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:PRST_N_I" "prst_n_i" "reset_sync_d_1:rst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:VCLK_I" "reset_sync_d_1_0:clk_i" "vclk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:VRST_N_I" "reset_sync_d_1_0:rst_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:VSYNC_I" "vsync_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dptx_rst_n_i" "reset_sync_d_1_0:rst_n_i" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"PIXEL_DATA_I" "dp_transmitter_C0_0:PIXEL_DATA_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_DATA_O[127:96]" "pcs_encoder_0:TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_DATA_O[31:0]" "pcs_encoder_3:TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_DATA_O[63:32]" "pcs_encoder_2:TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_DATA_O[95:64]" "pcs_encoder_1:TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_K_O[11:8]" "pcs_encoder_1:TX_K_CHAR" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_K_O[15:12]" "pcs_encoder_0:TX_K_CHAR" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_K_O[3:0]" "pcs_encoder_3:TX_K_CHAR" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_transmitter_C0_0:DP_LANE_K_O[7:4]" "pcs_encoder_2:TX_K_CHAR" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dptx_lane0_txdata" "pcs_encoder_0:EPCS_TxDATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dptx_lane1_txdata" "pcs_encoder_1:EPCS_TxDATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dptx_lane2_txdata" "pcs_encoder_2:EPCS_TxDATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dptx_lane3_txdata" "pcs_encoder_3:EPCS_TxDATA" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"APB_Slave_IF" "dp_transmitter_C0_0:APB_Slave_IF" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Audio_AXIS_Slave_IF" "dp_transmitter_C0_0:Audio_AXIS_Slave_IF" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "dp_tx_top"
generate_component -component_name ${sd_name}
