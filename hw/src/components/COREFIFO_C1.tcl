# Exporting Component Description of COREFIFO_C1 to TCL
# Family: PolarFire
# Part Number: MPF300T-1FCG1152E
# Create and Configure the core component COREFIFO_C1
create_and_configure_core -core_vlnv "Actel:DirectCore:COREFIFO:$COREFIFOver" -component_name {COREFIFO_C1} -params {\
"AE_DYN_EN:false"  \
"AE_STATIC_EN:false"  \
"AEVAL:4"  \
"AF_DYN_EN:false"  \
"AF_STATIC_EN:false"  \
"AFVAL:1020"  \
"CTRL_TYPE:2"  \
"ECC:0"  \
"ESTOP:true"  \
"FSTOP:true"  \
"FWFT:false"  \
"LEGACY:1"  \
"NUM_STAGES:2"  \
"OVERFLOW_EN:false"  \
"PIPE:1"  \
"PREFETCH:false"  \
"RAM_OPT:0"  \
"RDCNT_EN:false"  \
"RDEPTH:2048"  \
"RE_POLARITY:0"  \
"READ_DVALID:true"  \
"RWIDTH:99"  \
"SYNC:0"  \
"SYNC_RESET:0"  \
"UNDERFLOW_EN:false"  \
"WDEPTH:2048"  \
"WE_POLARITY:0"  \
"WRCNT_EN:false"  \
"WRITE_ACK:false"  \
"WWIDTH:99"   }
# Exporting Component Description of COREFIFO_C1 to TCL done
