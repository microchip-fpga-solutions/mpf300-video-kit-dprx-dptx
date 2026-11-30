# XCVR HDMI
set_clock_groups -name {clk_grp_xcvr_tx_l} -asynchronous -group [get_clocks { PF_XCVR_ERM_C3_0/I_XCVR/LANE0/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_2} -asynchronous -group [get_clocks { PF_XCVR_ERM_C3_0/I_XCVR/LANE1/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_3} -asynchronous -group [get_clocks { PF_XCVR_ERM_C3_0/I_XCVR/LANE2/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_4} -asynchronous -group [get_clocks { PF_XCVR_ERM_C3_0/I_XCVR/LANE3/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_5} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE0/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_6} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE0/RX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_7} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE1/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_8} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE1/RX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_9} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE2/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_l0} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE2/RX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_l1} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE3/TX_CLK_R } ]
set_clock_groups -name {clk_grp_xcvr_tx_l2} -asynchronous -group [get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE3/RX_CLK_R } ]



# ccc 

set_clock_groups -name {clk_grp_pf_ccc_3} -asynchronous -group [ get_clocks { clocks_resets_0/PF_CCC_C0_0/PF_CCC_C0_0/pll_inst_0/OUT0} ]
set_clock_groups -name {clk_grp_pf_ccc_4} -asynchronous -group [ get_clocks { clocks_resets_0/PF_CCC_C0_0/PF_CCC_C0_0/pll_inst_0/OUT1} ]
set_clock_groups -name {clk_grp_pf_ccc_4} -asynchronous -group [ get_clocks { clocks_resets_0/PF_CCC_C0_0/PF_CCC_C0_0/pll_inst_0/OUT2} ]
set_clock_groups -name {clk_grp_pf_ccc_5} -asynchronous -group [ get_clocks { DISPLAY_PORT_RX_TOP_0/PF_CCC_C2_0/PF_CCC_C2_0/pll_inst_0/OUT0} ]
set_clock_groups -name {clk_grp_pf_ccc_6} -asynchronous -group [ get_clocks { PF_CCC_C3_0/PF_CCC_C3_0/pll_inst_0/OUT0} ]
set_clock_groups -name {clk_grp_pf_ccc_7} -asynchronous -group [ get_clocks { PF_CCC_C1_0/PF_CCC_C1_0/pll_inst_0/OUT0} ]