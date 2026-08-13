# Exporting Component Description of dp_transmitter_C0 to TCL
# Family: PolarFire
# Part Number: MPF300T-1FCG1152E
# Create and Configure the core component dp_transmitter_C0
create_and_configure_core -core_vlnv "Microchip:SolutionCore:dp_transmitter:$dp_transmitterver" -component_name {dp_transmitter_C0} -params {\
"g_AUDIO_CHANNEL_COUNT:2"  \
"g_AUDIO_EN:1"  \
"g_bpc:8"  \
"g_IN_PIXEL_NUM:4"  \
"g_LANE_NUM:4"  \
"g_MEAS_EN:1"  \
"g_VIDEO_AXIS_EN:0"   }
# Exporting Component Description of dp_transmitter_C0 to TCL done
