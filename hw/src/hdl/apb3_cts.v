/*********************************************************************************************************************
 File Name       : apb3_cts.v

 Description     : APB3 slave that captures the {FRACTIONAL_FRAME_RATE, VIDEO_CODE} field written
                   by firmware, and drives the HDMI ACR CTS, N and VIC values out to the HDMI_TX_C0 IP.

                   The audio_cts_mapper LUT is instantiated inside this module. The mapped CTS value,
                   the fixed ACR N constant, and the VIC selector are all re-registered on the HDMI TX
                   B_CLK_I domain before leaving this module, so the downstream 2-FF synchronizers inside
                   the HDMI TX IP see a clean, glitch-free bus.

                   CDC scheme: the pclk-side registered value is sync'd to b_clk_i with a per-bit 2-FF
                   synchronizer, then a small stability counter accepts the new value only after it has
                   been unchanged for 3 consecutive b_clk_i cycles. Because firmware only writes the
                   selector on real mode changes (and holds it thereafter), this is sufficient to
                   guarantee coherent multi-bit transfer.

 Targeted device : Microchip FPGAs.

 Author          : Solutions Team.

 © [2026] 
 Microchip Technology Inc. and its subsidiaries
***************************************************************************************************************************/

module apb3_cts #(
    parameter g_APB3_IF_DATA_WIDTH = 32,
    parameter g_CONST_WIDTH        = 12,
    parameter [19:0] g_ACR_N_CONST = 20'h01800   // 6144 for 48 kHz audio
) (
    // APB reset (active-low)
    input                                       preset_i,
    // APB clock
    input                                       pclk_i,

    // HDMI TX B_CLK (LANE1_TX_CLK_R) — used to re-register outputs into HDMI TX domain
    input                                       b_clk_i,

    // APB slave interface
    input                                       psel_i,
    input                                       pwrite_i,
    input                                       penable_i,
    input      [g_APB3_IF_DATA_WIDTH-1:0]       paddr_i,
    input      [g_APB3_IF_DATA_WIDTH-1:0]       pwdata_i,
    output                                      pready_o,
    output                                      pslverr_o,
    output     [g_APB3_IF_DATA_WIDTH-1:0]       prdata_o,

    // Outputs to HDMI TX IP, registered on b_clk_i domain
    output reg [7:0]                            VIC_O,
    output reg [19:0]                           CTS_O,
    output reg [19:0]                           ACR_N_O
);

/************************************************************************************************************
 Local parameters	
*************************************************************************************************************/
localparam [g_CONST_WIDTH-1:0]	C_CTS_FR_VIC_ADDR	=	12'h000;	// Register address map
localparam [1: 0] 				STABLE_CNT 		 	=	2'd3;		// Synchronizer stable cycle count	   

/************************************************************************************************************
 Wire and Register declarations
************************************************************************************************************/
 reg  [47 :0] sync_ff1, sync_ff2;
 reg  [8  :0] cts_fr_vic_o;
 reg  [47 :0] prev_bus;
 reg  [1  :0] stable_cnt;
 reg  [47 :0] latched_bus;
 wire [19 :0] cts_map;
 wire [7  :0] vic_map = cts_fr_vic_o[7:0];
 wire [47 :0] pclk_bus = { g_ACR_N_CONST, cts_map, vic_map };
 wire 		  b_rst_n;
 
/************************************************************************************************************
 Continuous Assignments
************************************************************************************************************/
assign pready_o  = 1'b1;
assign pslverr_o = 1'b0;
assign prdata_o  = {g_APB3_IF_DATA_WIDTH{1'b0}};

/************************************************************************************************************
 Synchronous blocks
************************************************************************************************************/

// APB write capture: latch the 9-bit {frac, VIC} selector on a valid write to C_CTS_FR_VIC_ADDR.
always @(posedge pclk_i or negedge preset_i) begin
    if (!preset_i) begin
        cts_fr_vic_o <= 9'b0;
    end else begin
        if (psel_i && pwrite_i && penable_i) begin
            case (paddr_i[g_CONST_WIDTH-1:0])
                C_CTS_FR_VIC_ADDR: cts_fr_vic_o <= pwdata_i[8:0];
                default:           ; 
            endcase
        end
    end
end

// Stability filter on b_clk_i domain: accept sync_ff2 into latched_bus after it has held unchanged for STABLE_CNT cycles.
always @(posedge b_clk_i or negedge b_rst_n) begin
    if (!b_rst_n) begin
        prev_bus    <= 48'd0;
        stable_cnt  <= 2'd0;
        latched_bus <= {g_ACR_N_CONST, 20'd0, 8'd0}; 
    end else begin
        prev_bus <= sync_ff2;
        if (sync_ff2 != prev_bus) begin
            stable_cnt <= 2'd0;
        end else if (stable_cnt < STABLE_CNT[1:0]) begin
            stable_cnt <= stable_cnt + 1'b1;
        end else begin
            latched_bus <= sync_ff2;
        end
    end
end

// Output registers on b_clk_i: split latched_bus into ACR_N_O / CTS_O / VIC_O for the HDMI TX IP.
always @(posedge b_clk_i or negedge b_rst_n) begin
    if (!b_rst_n) begin
        ACR_N_O <= g_ACR_N_CONST;
        CTS_O   <= 20'd0;
        VIC_O   <= 8'd0;
    end else begin
        ACR_N_O <= latched_bus[47:28];
        CTS_O   <= latched_bus[27:8];
        VIC_O   <= latched_bus[7:0];
    end
end

// Two-flop synchronizer: per-bit resample pclk_bus into the b_clk_i domain for the stability filter above.
always @(posedge b_clk_i or negedge b_rst_n) begin
    if (!b_rst_n) begin
        sync_ff1 <= 48'd0;
        sync_ff2 <= 48'd0;
    end else begin
        sync_ff1 <= pclk_bus;
        sync_ff2 <= sync_ff1;
    end
end

/************************************************************************************************************
 Instantiations 
************************************************************************************************************/

// ------------------------------------------------------------------
// audio_cts_mapper — combinational CTS lookup from {frac, VIC}
// ------------------------------------------------------------------

audio_cts_mapper u_audio_cts_mapper 
	(
		.FRACTIONAL_FRAME_RATE_I (cts_fr_vic_o[8]),
		.VIDEO_CODE_I            (cts_fr_vic_o[7:0]),
		.CTS_O                   (cts_map)
	);

// ------------------------------------------------------------------
// B_CLK_I domain — 2-FF synchronizer + stability filter
// ------------------------------------------------------------------

reset_sync_apb3_cts u_bclk_rst_sync 
	(
		.clk_i   ( b_clk_i  ),
		.rst_n_i ( preset_i ),
		.rst_n_o ( b_rst_n  )
	);

endmodule


/**************************************************************************************************************************
 audio_cts_mapper 

 HDMI Audio Clock Regeneration (ACR) CTS lookup, keyed on
 {FRACTIONAL_FRAME_RATE_I, VIDEO_CODE_I}. N is fixed at 6144 (48 kHz audio
 only), so CTS = f_TMDS * N / (128 * Fs) simplifies to CTS = pclk_kHz for
 every progressive CEA mode. Fractional CTS = round(integer_CTS * 1000/1001).
**************************************************************************************************************************/

module audio_cts_mapper 
(
    input               FRACTIONAL_FRAME_RATE_I,
    input      [7:0]    VIDEO_CODE_I,
    output reg [19:0]   CTS_O
);

/************************************************************************************************************
 Local parameters	
************************************************************************************************************/
localparam                VIC_BW           = 8;

// 4K UHD (3840 x 2160)
localparam [VIC_BW-1:0]   VIC_3840x2160p60 = 97;
localparam [VIC_BW-1:0]   VIC_3840x2160p50 = 96;
localparam [VIC_BW-1:0]   VIC_3840x2160p30 = 95;
localparam [VIC_BW-1:0]   VIC_3840x2160p25 = 94;
localparam [VIC_BW-1:0]   VIC_3840x2160p24 = 93;

// FHD 1080p (1920 x 1080)
localparam [VIC_BW-1:0]   VIC_1920x1080p60 = 16;
localparam [VIC_BW-1:0]   VIC_1920x1080p50 = 31;
localparam [VIC_BW-1:0]   VIC_1920x1080p30 = 34;
localparam [VIC_BW-1:0]   VIC_1920x1080p25 = 33;
localparam [VIC_BW-1:0]   VIC_1920x1080p24 = 32;

// HD 720p (1280 x 720)
localparam [VIC_BW-1:0]   VIC_1280x720p60  = 4;
localparam [VIC_BW-1:0]   VIC_1280x720p50  = 19;
localparam [VIC_BW-1:0]   VIC_1280x720p30  = 62;
localparam [VIC_BW-1:0]   VIC_1280x720p25  = 61;
localparam [VIC_BW-1:0]   VIC_1280x720p24  = 60;

// HD-ultrawide 1680 x 720  (CTA-861 VIC 79..85)
localparam [VIC_BW-1:0]   VIC_1680x720p24  = 79;
localparam [VIC_BW-1:0]   VIC_1680x720p25  = 80;
localparam [VIC_BW-1:0]   VIC_1680x720p30  = 81;
localparam [VIC_BW-1:0]   VIC_1680x720p50  = 82;
localparam [VIC_BW-1:0]   VIC_1680x720p60  = 83;
localparam [VIC_BW-1:0]   VIC_1680x720p100 = 84;
localparam [VIC_BW-1:0]   VIC_1680x720p120 = 85;

// FHD-ultrawide 2560 x 1080  (CTA-861 VIC 86..92)
localparam [VIC_BW-1:0]   VIC_2560x1080p24 = 86;
localparam [VIC_BW-1:0]   VIC_2560x1080p25 = 87;
localparam [VIC_BW-1:0]   VIC_2560x1080p30 = 88;
localparam [VIC_BW-1:0]   VIC_2560x1080p50 = 89;
localparam [VIC_BW-1:0]   VIC_2560x1080p60 = 90;
localparam [VIC_BW-1:0]   VIC_2560x1080p100= 91;
localparam [VIC_BW-1:0]   VIC_2560x1080p120= 92;

// FHD high-refresh (1920x1080 100/120 Hz)
localparam [VIC_BW-1:0]   VIC_1920x1080p100= 64;
localparam [VIC_BW-1:0]   VIC_1920x1080p120= 63;

// HD high-refresh (1280x720 100/120 Hz)
localparam [VIC_BW-1:0]   VIC_1280x720p100 = 41;
localparam [VIC_BW-1:0]   VIC_1280x720p120 = 47;

/************************************************************************************************************
  ASynchronous blocks 
************************************************************************************************************/
always @(*) begin
    case ({FRACTIONAL_FRAME_RATE_I, VIDEO_CODE_I})
        // ---- 4K UHD ------------------------------------------------------
        {1'b0, VIC_3840x2160p60} : CTS_O = 20'h91050;   // 4K60       pclk 594.000 MHz
        {1'b0, VIC_3840x2160p50} : CTS_O = 20'h91050;   // 4K50       pclk 594.000 MHz
        {1'b1, VIC_3840x2160p60} : CTS_O = 20'h90E00;   // 4K59.94    pclk 593.407 MHz
        {1'b0, VIC_3840x2160p30} : CTS_O = 20'h48828;   // 4K30       pclk 297.000 MHz
        {1'b0, VIC_3840x2160p25} : CTS_O = 20'h48828;   // 4K25       pclk 297.000 MHz
        {1'b0, VIC_3840x2160p24} : CTS_O = 20'h48828;   // 4K24       pclk 297.000 MHz
        {1'b1, VIC_3840x2160p30} : CTS_O = 20'h48700;   // 4K29.97    pclk 296.703 MHz
        {1'b1, VIC_3840x2160p24} : CTS_O = 20'h48700;   // 4K23.976   pclk 296.703 MHz

        // ---- FHD 1080p ---------------------------------------------------
        {1'b0, VIC_1920x1080p60} : CTS_O = 20'h24414;   // FHD60      pclk 148.500 MHz
        {1'b0, VIC_1920x1080p50} : CTS_O = 20'h24414;   // FHD50      pclk 148.500 MHz
        {1'b1, VIC_1920x1080p60} : CTS_O = 20'h24380;   // FHD59.94   pclk 148.352 MHz
        {1'b0, VIC_1920x1080p30} : CTS_O = 20'h1220A;   // FHD30      pclk  74.250 MHz
        {1'b0, VIC_1920x1080p25} : CTS_O = 20'h1220A;   // FHD25      pclk  74.250 MHz
        {1'b0, VIC_1920x1080p24} : CTS_O = 20'h1220A;   // FHD24      pclk  74.250 MHz
        {1'b1, VIC_1920x1080p30} : CTS_O = 20'h121C0;   // FHD29.97   pclk  74.176 MHz
        {1'b1, VIC_1920x1080p24} : CTS_O = 20'h121C0;   // FHD23.976  pclk  74.176 MHz

        // ---- HD 720p -----------------------------------------------------
        {1'b0, VIC_1280x720p60}  : CTS_O = 20'h1220A;   // 720p60     pclk  74.250 MHz
        {1'b0, VIC_1280x720p50}  : CTS_O = 20'h1220A;   // 720p50     pclk  74.250 MHz
        {1'b0, VIC_1280x720p30}  : CTS_O = 20'h1220A;   // 720p30     pclk  74.250 MHz
        {1'b0, VIC_1280x720p25}  : CTS_O = 20'h1220A;   // 720p25     pclk  74.250 MHz
        {1'b0, VIC_1280x720p24}  : CTS_O = 20'h0E808;   // 720p24     pclk  59.400 MHz
        {1'b1, VIC_1280x720p60}  : CTS_O = 20'h121C0;   // 720p59.94  pclk  74.176 MHz
        {1'b1, VIC_1280x720p30}  : CTS_O = 20'h121C0;   // 720p29.97  pclk  74.176 MHz
        {1'b1, VIC_1280x720p24}  : CTS_O = 20'h0E7CD;   // 720p23.976 pclk  59.341 MHz

        // ---- HD high-refresh (720p 100 / 120 Hz) ----------------------
        {1'b0, VIC_1280x720p100} : CTS_O = 20'h24414;   // 720p100    pclk 148.500 MHz
        {1'b0, VIC_1280x720p120} : CTS_O = 20'h24414;   // 720p120    pclk 148.500 MHz
        {1'b1, VIC_1280x720p120} : CTS_O = 20'h24380;   // 720p119.88 pclk 148.352 MHz

        // ---- FHD high-refresh (1080p 100 / 120 Hz) --------------------
        {1'b0, VIC_1920x1080p100}: CTS_O = 20'h48828;   // 1080p100   pclk 297.000 MHz
        {1'b0, VIC_1920x1080p120}: CTS_O = 20'h48828;   // 1080p120   pclk 297.000 MHz
        {1'b1, VIC_1920x1080p120}: CTS_O = 20'h48700;   // 1080p119.88 pclk 296.703 MHz

        // ---- 1680 x 720 ultrawide (VIC 79..85) ------------------------
        {1'b0, VIC_1680x720p24}  : CTS_O = 20'h0E808;   // 24         pclk  59.400 MHz
        {1'b1, VIC_1680x720p24}  : CTS_O = 20'h0E7CD;   // 23.976     pclk  59.341 MHz
        {1'b0, VIC_1680x720p25}  : CTS_O = 20'h0E808;   // 25         pclk  59.400 MHz
        {1'b0, VIC_1680x720p30}  : CTS_O = 20'h0E808;   // 30         pclk  59.400 MHz
        {1'b1, VIC_1680x720p30}  : CTS_O = 20'h0E7CD;   // 29.97      pclk  59.341 MHz
        {1'b0, VIC_1680x720p50}  : CTS_O = 20'h14244;   // 50         pclk  82.500 MHz
        {1'b0, VIC_1680x720p60}  : CTS_O = 20'h182B8;   // 60         pclk  99.000 MHz
        {1'b1, VIC_1680x720p60}  : CTS_O = 20'h18255;   // 59.94      pclk  98.901 MHz
        {1'b0, VIC_1680x720p100} : CTS_O = 20'h28488;   // 100        pclk 165.000 MHz
        {1'b0, VIC_1680x720p120} : CTS_O = 20'h30570;   // 120        pclk 198.000 MHz
        {1'b1, VIC_1680x720p120} : CTS_O = 20'h304AA;   // 119.88     pclk 197.802 MHz

        // ---- 2560 x 1080 ultrawide (VIC 86..92) -----------------------
        {1'b0, VIC_2560x1080p24} : CTS_O = 20'h182B8;   // 24         pclk  99.000 MHz
        {1'b1, VIC_2560x1080p24} : CTS_O = 20'h18255;   // 23.976     pclk  98.901 MHz
        {1'b0, VIC_2560x1080p25} : CTS_O = 20'h15F90;   // 25         pclk  90.000 MHz
        {1'b0, VIC_2560x1080p30} : CTS_O = 20'h1D010;   // 30         pclk 118.800 MHz
        {1'b1, VIC_2560x1080p30} : CTS_O = 20'h1CF99;   // 29.97      pclk 118.681 MHz
        {1'b0, VIC_2560x1080p50} : CTS_O = 20'h2D519;   // 50         pclk 185.625 MHz
        {1'b0, VIC_2560x1080p60} : CTS_O = 20'h30570;   // 60         pclk 198.000 MHz
        {1'b1, VIC_2560x1080p60} : CTS_O = 20'h304AA;   // 59.94      pclk 197.802 MHz
        {1'b0, VIC_2560x1080p100}: CTS_O = 20'h5AA32;   // 100        pclk 371.250 MHz
        {1'b0, VIC_2560x1080p120}: CTS_O = 20'h78D98;   // 120        pclk 495.000 MHz
        {1'b1, VIC_2560x1080p120}: CTS_O = 20'h78BA9;   // 119.88     pclk 494.505 MHz

        // ---- Fallback: 4K60 CTS ------------------------------------------
        default                  : CTS_O = 20'h91050;
    endcase
end

endmodule

/**************************************************************************************************************************
 reset_sync_apb3_cts 
 reset synchronizer
***************************************************************************************************************************/

module reset_sync_apb3_cts 
(
    input       clk_i,
    input       rst_n_i,
    output reg  rst_n_o
);

/************************************************************************************************************
 Wire and Register declarations
************************************************************************************************************/
 reg reg0;
 reg reg1;

/************************************************************************************************************
 Synchronous blocks
************************************************************************************************************/
 always @(posedge clk_i or negedge rst_n_i) begin
     if (rst_n_i == 1'b0) begin
         reg0    <= 1'd0;
         reg1    <= 1'd0;
         rst_n_o <= 1'd0;
     end else begin
         reg0    <= 1'b1;
         reg1    <= reg0;
         rst_n_o <= reg1;
     end
 end

endmodule
