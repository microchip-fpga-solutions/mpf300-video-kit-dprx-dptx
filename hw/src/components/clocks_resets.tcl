# Creating SmartDesign "clocks_resets"
set sd_name {clocks_resets}
create_smartdesign -sd_name ${sd_name}

# Disable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 0

# Create top level Scalar Ports
sd_create_scalar_port -sd_name ${sd_name} -port_name {CLK_50} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {CLK_I} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PIX_CLK} -port_direction {IN}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PIX_PLL_LOCK} -port_direction {IN}

sd_create_scalar_port -sd_name ${sd_name} -port_name {AUX_CLK_0} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {FABRIC_RESET_N_1} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {FABRIC_RESET_N_2} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {FABRIC_RESET_retimer} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {PCLK_0} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {VIDEO_CLK} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_CNTL_CLK_0} -port_direction {OUT}
sd_create_scalar_port -sd_name ${sd_name} -port_name {XCVR_INIT_DONE} -port_direction {OUT}



# Add AND2_0 instance
sd_instantiate_macro -sd_name ${sd_name} -macro_name {AND2} -instance_name {AND2_0}



# Add ccc100m_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {ccc100m} -instance_name {ccc100m_0}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {ccc100m_0:OUT2_FABCLK_0}
sd_mark_pins_unused -sd_name ${sd_name} -pin_names {ccc100m_0:PLL_LOCK_0}



# Add CCC_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {CCC} -instance_name {CCC_0}



# Add Reset_0 instance
sd_instantiate_component -sd_name ${sd_name} -component_name {Reset} -instance_name {Reset_0}



# Add scalar net connections
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_0:A" "CCC_0:PLL_LOCK_0" "Reset_0:PLL_LOCK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_0:B" "Reset_0:DEVICE_INIT_DONE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AND2_0:Y" "Reset_0:PLL_LOCK_2" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"AUX_CLK_0" "ccc100m_0:OUT1_FABCLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CCC_0:OUT1_FABCLK_0_0" "PCLK_0" "Reset_0:CLK_2" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CCC_0:REF_CLK_0" "CLK_I" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CCC_0:vid_clk" "Reset_0:CLK_1" "VIDEO_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"CLK_50" "ccc100m_0:REF_CLK_0" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"FABRIC_RESET_N_1" "Reset_0:FABRIC_RESET_N_1" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"FABRIC_RESET_N_2" "Reset_0:FABRIC_RESET_N_2" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"FABRIC_RESET_retimer" "Reset_0:FABRIC_RESET_retimer" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PIX_CLK" "Reset_0:PIX_CLK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"PIX_PLL_LOCK" "Reset_0:PIX_PLL_LOCK" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"Reset_0:XCVR_INIT_DONE" "XCVR_INIT_DONE" }
sd_connect_pins -sd_name ${sd_name} -pin_names {"XCVR_CNTL_CLK_0" "ccc100m_0:OUT0_FABCLK_0" }



# Re-enable auto promotion of pins of type 'pad'
auto_promote_pad_pins -promote_all 1
# Save the SmartDesign 
save_smartdesign -sd_name ${sd_name}
# Generate SmartDesign "clocks_resets"
generate_component -component_name ${sd_name}
