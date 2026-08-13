# Exporting Component Description of PF_CRYPTO_C0 to TCL
# Family: PolarFire
# Part Number: MPF300T-1FCG1152E
# Create and Configure the core component PF_CRYPTO_C0
create_and_configure_core -core_vlnv "Actel:SgCore:PF_CRYPTO:$PF_CRYPTOver" -component_name {PF_CRYPTO_C0} -params {\
"DLL_FREQUENCY:125"  \
"DLL_JITTER_TOLERANCE:Medium_Low"  \
"ENABLE_ALARM:false"  \
"ENABLE_BUSERROR:false"  \
"ENABLE_COMPLETE:false"  \
"SHOW_DRI_PORTS:false"  \
"SHOW_TEST_PORTS:false"  \
"USE_EMBEDDED_DLL:true"   }
# Exporting Component Description of PF_CRYPTO_C0 to TCL done
