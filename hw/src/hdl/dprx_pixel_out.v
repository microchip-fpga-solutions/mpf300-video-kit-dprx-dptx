/*********************************************************************************************************************
 File Name       : dprx_pixel_out.v  

 Description     : This module unpacks the DisplayPort Rx 4-pixel-mode data bus into
                   separate 8-bit-per-pixel red, green and blue component buses.
 
 Targeted device : Microchip FPGAs.
 
 Author          : Solutions Team.
 
 © [2026] Microchip Technology Inc. and its subsidiaries


 Subject to your compliance with the terms and conditions of the license agreement accompanying 
 this software, you may use this Microchip software and any derivatives exclusively with Microchip products. 
 You are responsible for complying with third party license terms applicable to your use of 
 third party software (including open source software) that may accompany this Microchip software. 
 SOFTWARE IS “AS IS.” NO WARRANTIES, WHETHER EXPRESS, IMPLIED OR STATUTORY, APPLY TO THIS SOFTWARE,
 INCLUDING ANY IMPLIED WARRANTIES OF NON-INFRINGEMENT, MERCHANTABILITY, OR FITNESS FOR A PARTICULAR PURPOSE.
 IN NO EVENT WILL MICROCHIP BE LIABLE FOR ANY INDIRECT, SPECIAL, PUNITIVE, INCIDENTAL OR CONSEQUENTIAL LOSS, DAMAGE, 
 COST OR EXPENSE OF ANY KIND WHATSOEVER RELATED TO THE SOFTWARE, HOWEVER CAUSED, EVEN IF MICROCHIP HAS BEEN ADVISED 
 OF THE POSSIBILITY OR THE DAMAGES ARE FORESEEABLE. TO THE FULLEST EXTENT ALLOWED BY LAW, MICROCHIP’S TOTAL LIABILITY 
 ON ALL CLAIMS RELATED TO THE SOFTWARE WILL NOT EXCEED AMOUNT OF FEES, IF ANY, YOU PAID DIRECTLY TO MICROCHIP FOR THIS 
 SOFTWARE.
***************************************************************************************************************************/
`timescale 1ns/1ns

//module dprx_pixel_out(
    //din_i                   ,
    //dout_o                  
//) ;
//
//input	[191:0] din_i;								// data input 
//output	[127:0] dout_o;								// data output 
//
//wire    [191:0] pixel;
//assign pixel=din_i;
//
//assign dout_o= { 
                   //{8'd0,pixel[48*0+39:48*0+32],pixel[48*0+23:48*0+16],pixel[48*0+7:48*0+0]} ,
                   //{8'd0,pixel[48*1+39:48*1+32],pixel[48*1+23:48*1+16],pixel[48*1+7:48*1+0]} ,
                   //{8'd0,pixel[48*2+39:48*2+32],pixel[48*2+23:48*2+16],pixel[48*2+7:48*2+0]} ,
                   //{8'd0,pixel[48*3+39:48*3+32],pixel[48*3+23:48*3+16],pixel[48*3+7:48*3+0]} 
                 //};
//
//endmodule

module dprx_pixel_out(
    input  wire [191:0] din_i,    // Data input: 4 pixels   48 bits per pixel
    output wire [31:0]  r_o,      // Red channel output for 4 pixels
    output wire [31:0]  g_o,      // Green channel output for 4 pixels
    output wire [31:0]  b_o       // Blue channel output for 4 pixels
);

    wire [191:0] pixel;
    assign pixel = din_i;

    
    assign r_o = { pixel[48*0+39:48*0+32],
                   pixel[48*1+39:48*1+32],
                   pixel[48*2+39:48*2+32],
                   pixel[48*3+39:48*3+32] };

    assign g_o = { pixel[48*0+23:48*0+16],
                   pixel[48*1+23:48*1+16],
                   pixel[48*2+23:48*2+16],
                   pixel[48*3+23:48*3+16] };

    assign b_o = { pixel[48*0+7:48*0+0],
                   pixel[48*1+7:48*1+0],
                   pixel[48*2+7:48*2+0],
                   pixel[48*3+7:48*3+0] };
////
endmodule