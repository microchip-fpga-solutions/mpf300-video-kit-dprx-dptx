# Creating SmartDesign "dp_top"
set sd_name {dp_top}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TLAST_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {Audio_AXIS_Slave_IF_AUDIO_TVALID_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PCLK} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PRESETN} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {audio_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {audio_rst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_rx_io_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_hpd_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_pixel_val_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_rst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_vsync_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {penable_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {psel_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pwrite_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {vclk_i} -port_direction {IN}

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

# Add dp_tx_top_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {dp_tx_top} -instance_name {dp_tx_top_0}



# Add INV_0 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {INV} -instance_name {INV_0}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"INV_0:A" "dptx_hpd_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"INV_0:Y" "dp_tx_top_0:dptx_hpd_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PCLK" "dp_tx_top_0:pclk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PRESETN" "dp_tx_top_0:aux_rst_n_i" "dp_tx_top_0:prst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"audio_clk_i" "dp_tx_top_0:audio_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"audio_rst_n_i" "dp_tx_top_0:audio_rst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_clk_i" "dp_tx_top_0:aux_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_aux_rx_io_i" "dptx_aux_rx_io_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_aux_tx_en_o" "dptx_aux_tx_en_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_aux_tx_io_o" "dptx_aux_tx_io_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_clk_i" "dptx_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_int_o" "dptx_int_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_rst_n_i" "dptx_rst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:pixel_val_i" "dptx_pixel_val_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:vclk_i" "vclk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:vsync_i" "dptx_vsync_i" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"PIXEL_DATA_I" "dp_tx_top_0:PIXEL_DATA_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_lane0_txdata" "dptx_lane0_txdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_lane1_txdata" "dptx_lane1_txdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_lane2_txdata" "dptx_lane2_txdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_tx_top_0:dptx_lane3_txdata" "dptx_lane3_txdata" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"APB_Slave_IF" "dp_tx_top_0:APB_Slave_IF" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Audio_AXIS_Slave_IF" "dp_tx_top_0:Audio_AXIS_Slave_IF" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "dp_top"
generate_component -component_name ${sd_name}
