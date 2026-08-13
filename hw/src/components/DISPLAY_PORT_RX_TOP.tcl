# Creating SmartDesign "DISPLAY_PORT_RX_TOP"
set sd_name {DISPLAY_PORT_RX_TOP}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_penable_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_psel_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_pwrite_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PIXEL_CLK_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PLL0_DRI_DRI_ARST_N_0} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PLL0_DRI_DRI_CLK_0} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {REF_CLK_PAD_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {REF_CLK_PAD_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {RESETN_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_CTRL_CLK} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_aux_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_aux_rx_io_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_clk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane1_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane2_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_lane3_rxclk} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pclk_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {prst_n_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {xcvr_rx_ready_i_0} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {xcvr_rx_ready_i_1} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {xcvr_rx_ready_i_2} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {xcvr_rx_ready_i_3} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_pready_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TVALID_O} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CDR_REF_CLK} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CTRL_ARST_N} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE_REF_CLK} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PCS_ARST_N} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PLL0_DRI_DRI_INTERRUPT_0} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PMA_ARST_N} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_tx_en_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_tx_io_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {hpd_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {int_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {pixel_val_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {vsync_o} -port_direction {OUT}


# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_paddr_i} -port_direction {IN} -port_range {[15:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_pwdata_i} -port_direction {IN} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {PLL0_DRI_DRI_CTRL_0} -port_direction {IN} -port_range {[10:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {PLL0_DRI_DRI_WDATA_0} -port_direction {IN} -port_range {[32:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane0_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane1_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane2_rxdata} -port_direction {IN} -port_range {[39:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {dprx_lane3_rxdata} -port_direction {IN} -port_range {[39:0]}

sd_create_bus_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_prdata_o} -port_direction {OUT} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX_pslverr_o} -port_direction {OUT} -port_range {[1:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TDATA_O} -port_direction {OUT} -port_range {[23:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TID_O} -port_direction {OUT} -port_range {[3:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio_AUDIO_TLAST_O} -port_direction {OUT} -port_range {[3:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {PLL0_DRI_DRI_RDATA_0} -port_direction {OUT} -port_range {[32:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {b_o} -port_direction {OUT} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {g_o} -port_direction {OUT} -port_range {[31:0]}
sd_create_bus_port -sd_name ${sd_name} -port_name {r_o} -port_direction {OUT} -port_range {[31:0]}


# Create top level Bus interface Ports
sd_create_bif_port -sd_name ${sd_name} -port_name {APB_Slave_IF_RX} -port_bif_vlnv {AMBA:AMBA2:APB:r0p0} -port_bif_role {slave} -port_bif_mapping {\
"PADDR:APB_Slave_IF_RX_paddr_i" \
"PSELx:APB_Slave_IF_RX_psel_i" \
"PENABLE:APB_Slave_IF_RX_penable_i" \
"PWRITE:APB_Slave_IF_RX_pwrite_i" \
"PRDATA:APB_Slave_IF_RX_prdata_o" \
"PWDATA:APB_Slave_IF_RX_pwdata_i" \
"PREADY:APB_Slave_IF_RX_pready_o" \
"PSLVERR:APB_Slave_IF_RX_pslverr_o" } 

sd_create_bif_port -sd_name ${sd_name} -port_name {AXI4Stream_Initiator_IF_Audio} -port_bif_vlnv {AMBA:AMBA4:AXI4Stream:r0p0_1} -port_bif_role {master} -port_bif_mapping {\
"TVALID:AXI4Stream_Initiator_IF_Audio_AUDIO_TVALID_O" \
"TDATA:AXI4Stream_Initiator_IF_Audio_AUDIO_TDATA_O" \
"TLAST:AXI4Stream_Initiator_IF_Audio_AUDIO_TLAST_O" \
"TID:AXI4Stream_Initiator_IF_Audio_AUDIO_TID_O" } 

sd_create_bif_port -sd_name ${sd_name} -port_name {PLL0_DRI} -port_bif_vlnv {Actel:busdef.dri:PF_DRI:1.0} -port_bif_role {slave} -port_bif_mapping {\
"DRI_CLK:PLL0_DRI_DRI_CLK_0" \
"DRI_ARST_N:PLL0_DRI_DRI_ARST_N_0" \
"DRI_CTRL:PLL0_DRI_DRI_CTRL_0" \
"DRI_RDATA:PLL0_DRI_DRI_RDATA_0" \
"DRI_WDATA:PLL0_DRI_DRI_WDATA_0" \
"DRI_INTERRUPT:PLL0_DRI_DRI_INTERRUPT_0" } 

# Add AND2_0 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {AND2} -instance_name {AND2_0}



# Add AND2_1 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {AND2} -instance_name {AND2_1}



# Add dp_rx_top_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {dp_rx_top} -instance_name {dp_rx_top_0}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_rx_top_0:xcvr_rx_ready_i} -pin_slices {[0:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_rx_top_0:xcvr_rx_ready_i} -pin_slices {[1:1]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_rx_top_0:xcvr_rx_ready_i} -pin_slices {[2:2]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {dp_rx_top_0:xcvr_rx_ready_i} -pin_slices {[3:3]}



# Add dprx_pixel_out_0 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {dprx_pixel_out} -hdl_file {hdl\dprx_pixel_out.v} -instance_name {dprx_pixel_out_0}



# Add PF_CCC_C2_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PF_CCC_C2} -instance_name {PF_CCC_C2_0}



# Add PF_XCVR_REF_CLK_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PF_XCVR_REF_CLK_C0} -instance_name {PF_XCVR_REF_CLK_C0_0}



# Add reset_sync_rx_d_0 instance
sd_instantiate_hdl_module -sd_name ${sd_name} -hdl_module_name {reset_sync_rx_d} -hdl_file {hdl\reset_sync_rx.v} -instance_name {reset_sync_rx_d_0}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_0:A" "AND2_1:A" "PF_CCC_C2_0:PLL_LOCK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_0:B" "AND2_1:B" "dp_rx_top_0:prst_n_i" "prst_n_i" "reset_sync_rx_d_0:rst_n_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_0:Y" "PCS_ARST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_1:Y" "PMA_ARST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CDR_REF_CLK" "PF_XCVR_REF_CLK_C0_0:REF_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CTRL_ARST_N" "reset_sync_rx_d_0:rst_n_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE_REF_CLK" "PF_CCC_C2_0:OUT0_FABCLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_CCC_C2_0:REF_CLK_0" "PF_XCVR_REF_CLK_C0_0:FAB_REF_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_XCVR_REF_CLK_C0_0:REF_CLK_PAD_N" "REF_CLK_PAD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_XCVR_REF_CLK_C0_0:REF_CLK_PAD_P" "REF_CLK_PAD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PIXEL_CLK_I" "dp_rx_top_0:PIXEL_CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"RESETN_I" "dp_rx_top_0:RESETN_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"XCVR_CTRL_CLK" "reset_sync_rx_d_0:clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_tx_en_o" "dp_rx_top_0:aux_tx_en_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"aux_tx_io_o" "dp_rx_top_0:aux_tx_io_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_aux_clk_i" "dprx_aux_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_aux_rx_io_i" "dprx_aux_rx_io_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_clk_i" "dp_rx_top_0:dprx_lane0_rxclk" "dprx_clk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane1_rxclk" "dprx_lane1_rxclk" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane2_rxclk" "dprx_lane2_rxclk" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane3_rxclk" "dprx_lane3_rxclk" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:hpd_o" "hpd_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:int_o" "int_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:pclk_i" "pclk_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:pixel_val_o" "pixel_val_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:vsync_o" "vsync_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:xcvr_rx_ready_i[0:0]" "xcvr_rx_ready_i_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:xcvr_rx_ready_i[1:1]" "xcvr_rx_ready_i_1" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:xcvr_rx_ready_i[2:2]" "xcvr_rx_ready_i_2" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:xcvr_rx_ready_i[3:3]" "xcvr_rx_ready_i_3" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"b_o" "dprx_pixel_out_0:b_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane0_rxdata" "dprx_lane0_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane1_rxdata" "dprx_lane1_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane2_rxdata" "dprx_lane2_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:dprx_lane3_rxdata" "dprx_lane3_rxdata" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dp_rx_top_0:pixel_data_o" "dprx_pixel_out_0:din_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_pixel_out_0:g_o" "g_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"dprx_pixel_out_0:r_o" "r_o" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"APB_Slave_IF_RX" "dp_rx_top_0:APB_Slave_IF" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AXI4Stream_Initiator_IF_Audio" "dp_rx_top_0:AXI4Stream_Initiator_IF_Audio" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_CCC_C2_0:PLL0_DRI" "PLL0_DRI" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "DISPLAY_PORT_RX_TOP"
generate_component -component_name ${sd_name}
