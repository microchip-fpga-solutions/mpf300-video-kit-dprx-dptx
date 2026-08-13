#===============================================================================
# user.sdc -- DisplayPort passthrough reference design
#
# Hand-written constraints that complement (not replace)
#   constraint/Loopback_top_derived_constraints.sdc
#
# derive_constraints picks up every CCC/XCVR/TX-PLL clock automatically, but it
# cannot infer two things:
#   1. a base clock on CLK_50, because the CLKINT buffer between the port and
#      the ccc100m reference input stops its source trace at the buffer;
#   2. which of the resulting clocks are actually asynchronous to each other.
# Both are supplied below.
#
# IMPORTANT: keep this file associated with Synthesis, Place and Route, and
# Timing Verification. It must be read *in addition to* the derived file --
# re-running "Derive Constraints" overwrites the derived file but leaves this
# one alone.
#===============================================================================


#-------------------------------------------------------------------------------
# 1. Missing base clock: CLK_50
#-------------------------------------------------------------------------------
# CLK_50 (50 MHz board oscillator) reaches ccc100m through CLKINT_0, so
# derive_constraints emits ccc100m's generated outputs but never defines a
# period for their source. Without this, XCVR_CNTL_CLK_0 (40 MHz) and
# AUX_CLK_0 (100 MHz) are reported with "Required Period = N/A" and every
# check in those two domains is left unanalysed.
create_clock -name {CLK_50} -period 20.000 [ get_ports { CLK_50 } ]


#-------------------------------------------------------------------------------
# 2. JTAG clock
#-------------------------------------------------------------------------------
# TCK is a top-level port feeding COREJTAGDEBUG. It is a debug-only interface
# driven by the FlashPro programmer, so it just needs a nominal period; the
# clock-group statement below keeps it out of the functional domains.
create_clock -name {TCK} -period 100.000 [ get_ports { TCK } ]


#-------------------------------------------------------------------------------
# 3. Asynchronous clock groups
#-------------------------------------------------------------------------------
# Every clock in this design is created with create_clock/create_generated_clock,
# and SmartTime treats all clocks as mutually synchronous unless told otherwise.
# Because the eight transceiver lane clocks are all declared at the same
# 7.40741 ns period, every clock-domain crossing between them was being analysed
# as a single-cycle, same-edge transfer. That is what produced the ~-4 to -5 ns
# setup and ~-2.2 ns hold violations, all of which land on the DisplayPort IP's
# own synchroniser flops (*_sync/*_exd/*_1dly) rather than on real logic.
#
# The groups below reflect the physical clock tree:
#
#   board 50 MHz  -> ccc100m       -> XCVR_CNTL_CLK_0 (40 MHz), AUX_CLK_0 (100 MHz)
#   board 27 MHz  -> PF_CCC_C0     -> VIDEO_CLK (148.5 MHz), PCLK_0 (51.65 MHz)
#   board 135 MHz -> PF_XCVR_REF_CLK_C0
#                      |-> hsi_txpll -> LANE0..3 TX_CLK_R
#                      +-> PF_CCC_C2 -> LANE_REF_CLK (135 MHz)
#   DP link       -> per-lane CDR   -> LANE0..3 RX_CLK_R   (four independent CDRs)
#   LANE3 RX_CLK_R-> PF_CCC_C3      -> regenerated pixel clock (runtime M/N)
#
# Clocks inside one -group stay fully analysed relative to each other; only the
# crossings *between* groups are cut.
#
# Rationale for each split:
#   * The four RX recovered clocks each get their own group. They are recovered
#     by four independent CDRs from the upstream source's oscillator, so their
#     phase relationship is unbounded even though they are nominally the same
#     frequency. The receiver IP deskews them through its own synchronisers and
#     line buffer.
#   * The RX recovered clocks are async to the board reference: they track the
#     far-end source's oscillator, not the local 135 MHz crystal.
#   * The four TX lane clocks share one TX PLL, and that PLL plus PF_CCC_C2 are
#     both referenced from the board 135 MHz oscillator, so REF_CLK_PAD_P,
#     LANE0..3 TX_CLK_R and PF_CCC_C2/OUT0 stay together in one synchronous
#     group.
#   * PF_CCC_C3 is fed from LANE3 RX_CLK_R but its M/N is reprogrammed at
#     runtime over the DRI, so the -multiply_by 11 -divide_by 10 in the derived
#     file is only one operating point of many. Its crossings into and out of
#     the recovered-clock domain go through the retimer line buffer. It
#     therefore gets its own group rather than being analysed as a fixed-ratio
#     generated clock.
#
# NOTE: an asynchronous group asserts that the crossings between those domains
# are correctly synchronised. That holds here because the crossings live inside
# the Microchip DisplayPort Rx/Tx IP and are implemented as two-flop
# synchronisers, the retimer line buffer, and the AXI4-Stream audio FIFO.
set_clock_groups -name {async_clock_domains} -asynchronous \
    -group [ get_clocks { \
        CLK_50 \
        clocks_resets_0/ccc100m_0/ccc100m_0/pll_inst_0/OUT0 \
        clocks_resets_0/ccc100m_0/ccc100m_0/pll_inst_0/OUT1 } ] \
    -group [ get_clocks { \
        CLK_IN \
        clocks_resets_0/CCC_0/PF_CCC_C0_0/PF_CCC_C0_0/pll_inst_0/OUT0 \
        clocks_resets_0/CCC_0/PF_CCC_C0_0/PF_CCC_C0_0/pll_inst_0/OUT1 } ] \
    -group [ get_clocks { \
        REF_CLK_PAD_P \
        DISPLAY_PORT_RX_TOP_0/PF_CCC_C2_0/PF_CCC_C2_0/pll_inst_0/OUT0 \
        PF_XCVR_ERM_C2_0/I_XCVR/LANE0/TX_CLK_R \
        PF_XCVR_ERM_C2_0/I_XCVR/LANE1/TX_CLK_R \
        PF_XCVR_ERM_C2_0/I_XCVR/LANE2/TX_CLK_R \
        PF_XCVR_ERM_C2_0/I_XCVR/LANE3/TX_CLK_R } ] \
    -group [ get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE0/RX_CLK_R } ] \
    -group [ get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE1/RX_CLK_R } ] \
    -group [ get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE2/RX_CLK_R } ] \
    -group [ get_clocks { PF_XCVR_ERM_C2_0/I_XCVR/LANE3/RX_CLK_R } ] \
    -group [ get_clocks { PF_CCC_C3_0/PF_CCC_C3_0/pll_inst_0/OUT0 } ] \
    -group [ get_clocks { TCK } ]


