# Exporting Component Description of pcs_encoder to TCL
# Family: PolarFire
# Part Number: MPF300T-1FCG1152E
# Create and Configure the core component pcs_encoder
create_and_configure_core -core_vlnv "Actel:DirectCore:CorePCS:$CorePCSver" -component_name {pcs_encoder} -params {\
"COMMA_DETECT_SEL:1"  \
"EPCS_DWIDTH:40"  \
"LANE_MODE:0"  \
"NO_OF_COMMAS:1"  \
"PROG_COMMA_EN:1"  \
"SHIFT_EN:false"   }
# Exporting Component Description of pcs_encoder to TCL done
