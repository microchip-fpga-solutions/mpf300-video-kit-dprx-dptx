# Exporting Component Description of dp_receiver_C0 to TCL
# Family: PolarFire
# Part Number: MPF300T-1FCG1152E
# Create and Configure the core component dp_receiver_C0
create_and_configure_core -core_vlnv "Microchip:SolutionCore:dp_receiver:$dp_receiverver" -component_name {dp_receiver_C0} -params {\
"g_AUD_AXIS_STREAM_EN:1"  \
"g_HDCP_EN:0"  \
"g_LINE_BUFFER_DEPTH:1024"  \
"g_MAX_DP_LANE:4"  \
"g_RETIMER_EN:1"   }
# Exporting Component Description of dp_receiver_C0 to TCL done
