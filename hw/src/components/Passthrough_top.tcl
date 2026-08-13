# Creating SmartDesign "Passthrough_top"
set sd_name {Passthrough_top}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {CLK_50} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CLK_IN} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE0_RXD_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE0_RXD_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE1_RXD_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE1_RXD_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE2_RXD_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE2_RXD_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE3_RXD_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE3_RXD_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {REF_CLK_PAD_N} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {REF_CLK_PAD_P} -port_direction {IN} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {RX} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {TCK} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {TDI} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {TMS} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {TRSTB} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dprx_aux_rx_io_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_rx_io_i} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_hpd_i} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {CAM_CLK_EN} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE0_TXD_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE0_TXD_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE1_TXD_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE1_TXD_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE2_TXD_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE2_TXD_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE3_TXD_N} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {LANE3_TXD_P} -port_direction {OUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {TDO} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {TX} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_tx_en_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {aux_tx_io_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_tx_en_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {dptx_aux_tx_io_o} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {hpd_o} -port_direction {OUT}

sd_create_scalar_port -sd_name ${sd_name} -port_name {CAM1_SCL} -port_direction {INOUT} -port_is_pad {1}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CAM1_SDA} -port_direction {INOUT} -port_is_pad {1}

# Create top level Bus Ports
sd_create_bus_port -sd_name ${sd_name} -port_name {GPIO_OUT_0} -port_direction {OUT} -port_range {[3:0]}


# Add CLKINT_0 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {CLKINT} -instance_name {CLKINT_0}



# Add clocks_resets_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {clocks_resets} -instance_name {clocks_resets_0}



# Add DISPLAY_PORT_RX_TOP_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {DISPLAY_PORT_RX_TOP} -instance_name {DISPLAY_PORT_RX_TOP_0}



# Add DISPLAY_PORT_TX_TOP_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {DISPLAY_PORT_TX_TOP} -instance_name {DISPLAY_PORT_TX_TOP_0}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {DISPLAY_PORT_TX_TOP_0:PIXEL_DATA_I} -pin_slices {[31:0]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {DISPLAY_PORT_TX_TOP_0:PIXEL_DATA_I} -pin_slices {[63:32]}
sd_create_pin_slices -sd_name ${sd_name} -pin_name {DISPLAY_PORT_TX_TOP_0:PIXEL_DATA_I} -pin_slices {[95:64]}



# Add hsi_txpll_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {hsi_txpll} -instance_name {hsi_txpll_0}



# Add PF_CCC_C3_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PF_CCC_C3} -instance_name {PF_CCC_C3_0}



# Add PF_DRI_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PF_DRI_C0} -instance_name {PF_DRI_C0_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PF_DRI_C0_0:PSTRB} -value {VCC}



# Add PF_XCVR_ERM_C2_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PF_XCVR_ERM_C2} -instance_name {PF_XCVR_ERM_C2_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PF_XCVR_ERM_C2_0:LANE0_LOS} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PF_XCVR_ERM_C2_0:LANE1_LOS} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PF_XCVR_ERM_C2_0:LANE2_LOS} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PF_XCVR_ERM_C2_0:LANE3_LOS} -value {GND}



# Add PROC_SUBSYSTEM_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PROC_SUBSYSTEM} -instance_name {PROC_SUBSYSTEM_0}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PROC_SUBSYSTEM_0:CRYPT_CLK_LCK} -value {GND}
sd_connect_pins_to_constant -sd_name ${sd_name} -pin_names {PROC_SUBSYSTEM_0:CRYPT_CLK} -value {GND}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAM1_SCL" "PROC_SUBSYSTEM_0:HDMI_SCL" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAM1_SDA" "PROC_SUBSYSTEM_0:HDMI_SDA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CAM_CLK_EN" "PROC_SUBSYSTEM_0:GPIO_OUT" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLKINT_0:A" "CLK_50" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLKINT_0:Y" "clocks_resets_0:CLK_50" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLK_IN" "clocks_resets_0:CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:CDR_REF_CLK" "PF_XCVR_ERM_C2_0:LANE0_CDR_REF_CLK_0" "PF_XCVR_ERM_C2_0:LANE1_CDR_REF_CLK_0" "PF_XCVR_ERM_C2_0:LANE2_CDR_REF_CLK_0" "PF_XCVR_ERM_C2_0:LANE3_CDR_REF_CLK_0" "hsi_txpll_0:REF_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:CTRL_ARST_N" "PF_XCVR_ERM_C2_0:CTRL_ARST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:LANE_REF_CLK" "PF_XCVR_ERM_C2_0:LANE0_CLK_REF" "PF_XCVR_ERM_C2_0:LANE1_CLK_REF" "PF_XCVR_ERM_C2_0:LANE2_CLK_REF" "PF_XCVR_ERM_C2_0:LANE3_CLK_REF" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:PCS_ARST_N" "PF_XCVR_ERM_C2_0:LANE0_PCS_ARST_N" "PF_XCVR_ERM_C2_0:LANE1_PCS_ARST_N" "PF_XCVR_ERM_C2_0:LANE2_PCS_ARST_N" "PF_XCVR_ERM_C2_0:LANE3_PCS_ARST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:PIXEL_CLK_I" "DISPLAY_PORT_TX_TOP_0:vclk_i" "PF_CCC_C3_0:OUT0_FABCLK_0" "clocks_resets_0:PIX_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:PMA_ARST_N" "PF_XCVR_ERM_C2_0:LANE0_PMA_ARST_N" "PF_XCVR_ERM_C2_0:LANE1_PMA_ARST_N" "PF_XCVR_ERM_C2_0:LANE2_PMA_ARST_N" "PF_XCVR_ERM_C2_0:LANE3_PMA_ARST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:REF_CLK_PAD_N" "REF_CLK_PAD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:REF_CLK_PAD_P" "REF_CLK_PAD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:RESETN_I" "clocks_resets_0:FABRIC_RESET_retimer" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:XCVR_CTRL_CLK" "PF_XCVR_ERM_C2_0:CTRL_CLK" "clocks_resets_0:XCVR_CNTL_CLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:aux_tx_en_o" "aux_tx_en_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:aux_tx_io_o" "aux_tx_io_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_aux_clk_i" "DISPLAY_PORT_TX_TOP_0:aux_clk_i" "clocks_resets_0:AUX_CLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_aux_rx_io_i" "dprx_aux_rx_io_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_clk_i" "DISPLAY_PORT_TX_TOP_0:audio_clk_i" "PF_CCC_C3_0:REF_CLK_0" "PF_XCVR_ERM_C2_0:LANE3_RX_CLK_R" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane1_rxclk" "PF_XCVR_ERM_C2_0:LANE2_RX_CLK_R" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane2_rxclk" "PF_XCVR_ERM_C2_0:LANE1_RX_CLK_R" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane3_rxclk" "PF_XCVR_ERM_C2_0:LANE0_RX_CLK_R" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:hpd_o" "hpd_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:int_o" "PROC_SUBSYSTEM_0:dprx_int" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:pclk_i" "DISPLAY_PORT_TX_TOP_0:PCLK" "PF_DRI_C0_0:PCLK" "PROC_SUBSYSTEM_0:PCLK" "clocks_resets_0:PCLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:pixel_val_o" "DISPLAY_PORT_TX_TOP_0:dptx_pixel_val_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:prst_n_i" "DISPLAY_PORT_TX_TOP_0:PRESETN" "DISPLAY_PORT_TX_TOP_0:audio_rst_n_i" "PF_DRI_C0_0:PRESETN" "PROC_SUBSYSTEM_0:reset" "clocks_resets_0:FABRIC_RESET_N_2" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:vsync_o" "DISPLAY_PORT_TX_TOP_0:dptx_vsync_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:xcvr_rx_ready_i_0" "PF_XCVR_ERM_C2_0:LANE0_RX_READY" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:xcvr_rx_ready_i_1" "PF_XCVR_ERM_C2_0:LANE1_RX_READY" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:xcvr_rx_ready_i_2" "PF_XCVR_ERM_C2_0:LANE2_RX_READY" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:xcvr_rx_ready_i_3" "PF_XCVR_ERM_C2_0:LANE3_RX_READY" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_aux_rx_io_i" "dptx_aux_rx_io_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_aux_tx_en_o" "dptx_aux_tx_en_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_aux_tx_io_o" "dptx_aux_tx_io_o" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_clk_i" "PF_XCVR_ERM_C2_0:LANE0_TX_CLK_R" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_hpd_i" "dptx_hpd_i" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_int_o" "PROC_SUBSYSTEM_0:dptx_int" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_rst_n_i" "clocks_resets_0:FABRIC_RESET_N_1" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE0_RXD_N" "PF_XCVR_ERM_C2_0:LANE0_RXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE0_RXD_P" "PF_XCVR_ERM_C2_0:LANE0_RXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE0_TXD_N" "PF_XCVR_ERM_C2_0:LANE0_TXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE0_TXD_P" "PF_XCVR_ERM_C2_0:LANE0_TXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE1_RXD_N" "PF_XCVR_ERM_C2_0:LANE1_RXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE1_RXD_P" "PF_XCVR_ERM_C2_0:LANE1_RXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE1_TXD_N" "PF_XCVR_ERM_C2_0:LANE1_TXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE1_TXD_P" "PF_XCVR_ERM_C2_0:LANE1_TXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE2_RXD_N" "PF_XCVR_ERM_C2_0:LANE2_RXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE2_RXD_P" "PF_XCVR_ERM_C2_0:LANE2_RXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE2_TXD_N" "PF_XCVR_ERM_C2_0:LANE2_TXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE2_TXD_P" "PF_XCVR_ERM_C2_0:LANE2_TXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE3_RXD_N" "PF_XCVR_ERM_C2_0:LANE3_RXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE3_RXD_P" "PF_XCVR_ERM_C2_0:LANE3_RXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE3_TXD_N" "PF_XCVR_ERM_C2_0:LANE3_TXD_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"LANE3_TXD_P" "PF_XCVR_ERM_C2_0:LANE3_TXD_P" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_CCC_C3_0:PLL_LOCK_0" "clocks_resets_0:PIX_PLL_LOCK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:RX" "RX" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:TCK" "TCK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:TDI" "TDI" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:TDO" "TDO" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:TMS" "TMS" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:TRSTB" "TRSTB" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PROC_SUBSYSTEM_0:TX" "TX" }

# Add bus net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:b_o" "DISPLAY_PORT_TX_TOP_0:PIXEL_DATA_I[31:0]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane0_rxdata" "PF_XCVR_ERM_C2_0:LANE3_RX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane1_rxdata" "PF_XCVR_ERM_C2_0:LANE2_RX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane2_rxdata" "PF_XCVR_ERM_C2_0:LANE1_RX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:dprx_lane3_rxdata" "PF_XCVR_ERM_C2_0:LANE0_RX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:g_o" "DISPLAY_PORT_TX_TOP_0:PIXEL_DATA_I[63:32]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:r_o" "DISPLAY_PORT_TX_TOP_0:PIXEL_DATA_I[95:64]" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_lane0_txdata" "PF_XCVR_ERM_C2_0:LANE0_TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_lane1_txdata" "PF_XCVR_ERM_C2_0:LANE1_TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_lane2_txdata" "PF_XCVR_ERM_C2_0:LANE2_TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:dptx_lane3_txdata" "PF_XCVR_ERM_C2_0:LANE3_TX_DATA" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"GPIO_OUT_0" "PROC_SUBSYSTEM_0:GPIO_OUT_0" }

# Add bus interface net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:APB_Slave_IF_RX" "PROC_SUBSYSTEM_0:APBmslave_DPRX" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:AXI4Stream_Initiator_IF_Audio" "DISPLAY_PORT_TX_TOP_0:Audio_AXIS_Slave_IF" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_RX_TOP_0:PLL0_DRI" "PF_DRI_C0_0:PLL0_SW_DRI" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DISPLAY_PORT_TX_TOP_0:APB_Slave_IF" "PROC_SUBSYSTEM_0:APBmslave_DPTX" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_CCC_C3_0:PLL0_DRI" "PF_DRI_C0_0:PLL0_SE_DRI" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_DRI_C0_0:APBS" "PROC_SUBSYSTEM_0:APBmaster_DRI" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_DRI_C0_0:Q1_LANE0_DRI" "PF_XCVR_ERM_C2_0:LANE0_DRI_SLAVE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_DRI_C0_0:Q1_LANE1_DRI" "PF_XCVR_ERM_C2_0:LANE1_DRI_SLAVE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_DRI_C0_0:Q1_LANE2_DRI" "PF_XCVR_ERM_C2_0:LANE2_DRI_SLAVE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_DRI_C0_0:Q1_LANE3_DRI" "PF_XCVR_ERM_C2_0:LANE3_DRI_SLAVE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_DRI_C0_0:Q1_TXPLL_SSC_DRI" "hsi_txpll_0:TxPLL_DRI" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_XCVR_ERM_C2_0:CLKS_FROM_TXPLL_0" "hsi_txpll_0:CLKS_TO_XCVR" }

# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "Passthrough_top"
generate_component -component_name ${sd_name}
