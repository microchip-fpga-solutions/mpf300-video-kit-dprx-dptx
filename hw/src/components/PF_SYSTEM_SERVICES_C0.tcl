# Exporting Component Description of PF_SYSTEM_SERVICES_C0 to TCL
# Family: PolarFire
# Part Number: MPF300T-1FCG1152E
# Create and Configure the core component PF_SYSTEM_SERVICES_C0
create_and_configure_core -core_vlnv "Actel:SgCore:PF_SYSTEM_SERVICES:$PF_SYSTEM_SERVICESver" -component_name {PF_SYSTEM_SERVICES_C0} -params {\
"AUTHBITSTREAM:true"  \
"AUTHIAPIMG:true"  \
"DCSERVICE:true"  \
"DIE_RTPF500ZT:0"  \
"DIGESTCHECK:false"  \
"DIGSIGSERVICE:true"  \
"DVSERVICE:true"  \
"FF_MAILBOX_ADDR:0x100"  \
"FF_MAILBOX_ADDR_HEX_RANGE:32"  \
"FF_TIMEOUT_VAL:0x20000000"  \
"FF_TIMEOUT_VAL_HEX_RANGE:32"  \
"FFSERVICE:false"  \
"HI_REL:false"  \
"IAPAUTOUPD:false"  \
"IAPSERVICE:false"  \
"NONCESERVICE:true"  \
"OSC_2MHZ_ON:false"  \
"PUFEMSERVICE:true"  \
"QUERYSECSERVICE:true"  \
"RDDEBUGINFO:true"  \
"RDDIGEST:true"  \
"RDENVMPARAMETERS:false"  \
"SECNVMRD:true"  \
"SECNVMWR:true"  \
"SNSERVICE:true"  \
"UCSERVICE:true"   }
# Exporting Component Description of PF_SYSTEM_SERVICES_C0 to TCL done
