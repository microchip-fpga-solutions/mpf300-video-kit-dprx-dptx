# Creating SmartDesign "clocks_resets"
set sd_name {clocks_resets}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {CLK_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {DP_RX_PIXEL_CLK_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {DP_RX_PIX_CLK_PLL} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {DP_RX_XCVR_CLK} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {EXT_RST_N} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {HDMI_TX_CLK_PLL} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {HDMI_TX_XCVR_CLK} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {RX_READY} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {AUX_CLK_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {DP_RX_FABRIC_RESET_N_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {DP_RX_PIXEL_RESET_N_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {HDMI_TX_FABRIC_RESET_N_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PCLK_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PRSTN_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_CNTL_CLK_I} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_INIT_DONE} -port_direction {OUT}



# Add PF_CCC_C0_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {PF_CCC_C0} -instance_name {PF_CCC_C0_0}



# Add Reset_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {Reset} -instance_name {Reset_0}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"AUX_CLK_I" "PF_CCC_C0_0:OUT0_FABCLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLK_I" "PF_CCC_C0_0:REF_CLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DP_RX_FABRIC_RESET_N_I" "Reset_0:DP_RX_FABRIC_RESET_N_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DP_RX_PIXEL_CLK_I" "Reset_0:DP_RX_PIXEL_CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DP_RX_PIXEL_RESET_N_I" "Reset_0:DP_RX_PIXEL_RESET_N_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DP_RX_PIX_CLK_PLL" "Reset_0:DP_RX_PIX_CLK_PLL" "Reset_0:DP_RX_XCVR_CLK_PLL" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"DP_RX_XCVR_CLK" "Reset_0:DP_RX_XCVR_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"EXT_RST_N" "Reset_0:EXT_RST_N" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"HDMI_TX_CLK_PLL" "Reset_0:HDMI_TX_CLK_PLL" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"HDMI_TX_FABRIC_RESET_N_I" "Reset_0:HDMI_TX_FABRIC_RESET_N_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"HDMI_TX_XCVR_CLK" "Reset_0:HDMI_TX_XCVR_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PCLK_I" "PF_CCC_C0_0:OUT1_FABCLK_0" "Reset_0:PCLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_CCC_C0_0:OUT2_FABCLK_0" "XCVR_CNTL_CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PF_CCC_C0_0:PLL_LOCK_0" "Reset_0:PCLK_PLL" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PRSTN_I" "Reset_0:PRSTN_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"RX_READY" "Reset_0:RX_READY" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Reset_0:XCVR_INIT_DONE" "XCVR_INIT_DONE" }



# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "clocks_resets"
generate_component -component_name ${sd_name}
