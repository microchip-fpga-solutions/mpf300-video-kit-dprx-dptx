/*********************************************************************************************************************
 File Name       : dprx_to_legacy_dptx_pixel_adapter.v

Description     : DPRX pixel output adapter for 4-pixel mode. Repacks the
                  192-bit DPRX fixed-slot output into a 96-bit RGB plane-
                  major bus suitable for the released DPTX/HDMI_TX
                  ingress.

 Targeted device : Microchip FPGAs.

 Author          : Solutions Team.

 © [2026] 
 Microchip Technology Inc. and its subsidiaries
***************************************************************************************************************************/

`timescale 1ns/1ns

module dprx_to_legacy_dptx_pixel_adapter
	(
		input  wire [191:0] dprx_pixel_data_i,
		output wire [95:0]  dptx_pixel_data_o
	);

/************************************************************************************************************
 Wire and Register declarations
************************************************************************************************************/
 wire [191:0] pixel;
 wire [31:0]  r_o;
 wire [31:0]  g_o;
 wire [31:0]  b_o;

/************************************************************************************************************
 Continuous Assignments
************************************************************************************************************/
 assign pixel             = dprx_pixel_data_i;
 assign dptx_pixel_data_o = {r_o, g_o, b_o};

 assign r_o = { pixel[48*0+39:48*0+32],
                pixel[48*1+39:48*1+32],
                pixel[48*2+39:48*2+32],
                pixel[48*3+39:48*3+32] };

 assign g_o = { pixel[48*0+23:48*0+16],
                pixel[48*1+23:48*1+16],
                pixel[48*2+23:48*2+16],
                pixel[48*3+23:48*3+16] };

 assign b_o = { pixel[48*0+7 :48*0+0 ],
                pixel[48*1+7 :48*1+0 ],
                   pixel[48*2+7 :48*2+0 ],
                   pixel[48*3+7 :48*3+0 ] };

endmodule
