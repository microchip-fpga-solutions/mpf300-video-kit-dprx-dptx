/*********************************************************************************************************************
 File Name       : lane_inversion.v  

 Description     : This module registers and bit-inverts the four DisplayPort Rx 8b/10b lane
                   data buses, each in its own recovered lane clock domain.
 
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

module dprx_10b_lane_mux(
    lane_0_clk_i            ,
    lane_1_clk_i            ,
    lane_2_clk_i            ,
    lane_3_clk_i            ,
    lane_0_rst_n_i          ,
    lane_1_rst_n_i          ,
    lane_2_rst_n_i          ,
    lane_3_rst_n_i          ,
    lane0_din_i             ,
    lane1_din_i             ,
    lane2_din_i             ,
    lane3_din_i             ,
    lane0_dout_o            ,
    lane1_dout_o            ,
    lane2_dout_o            ,
    lane3_dout_o             
) ;

// ---------------------------------------------------------------------------
// ports
// ---------------------------------------------------------------------------
input                           lane_0_clk_i            ;							// input clock
input                           lane_1_clk_i            ;							// input clock
input                           lane_2_clk_i            ;							// input clock
input                           lane_3_clk_i            ;							// input clock
input                           lane_0_rst_n_i          ;							// active low reseet input
input                           lane_1_rst_n_i          ;							// active low reseet input
input                           lane_2_rst_n_i          ;							// active low reseet input
input                           lane_3_rst_n_i          ;							// active low reseet input
input   [39 : 0]                lane0_din_i             ;							// lane0 data input 
input   [39 : 0]                lane1_din_i             ;							// lane1 data input  
input   [39 : 0]                lane2_din_i             ;							// lane2 data input 
input   [39 : 0]                lane3_din_i             ;							// lane3 data input  
output  [39 : 0]                lane0_dout_o            ;							// lane0 data output  
output  [39 : 0]                lane1_dout_o            ;							// lane1 data output  
output  [39 : 0]                lane2_dout_o            ;							// lane2 data output
output  [39 : 0]                lane3_dout_o            ;							// lane3 data output

reg     [39 : 0]                lane0_dout_o            ;
reg     [39 : 0]                lane1_dout_o            ;
reg     [39 : 0]                lane2_dout_o            ;
reg     [39 : 0]                lane3_dout_o            ;


always @(posedge lane_0_clk_i or negedge lane_0_rst_n_i) begin
    if(lane_0_rst_n_i == 1'b0) 
        lane0_dout_o <= 40'd0 ;
    else
        lane0_dout_o <= ~lane0_din_i ;
end
always @(posedge lane_1_clk_i or negedge lane_1_rst_n_i) begin
    if(lane_1_rst_n_i == 1'b0) 
        lane1_dout_o <= 40'd0 ;
    else
        lane1_dout_o <= ~lane1_din_i ;
end
always @(posedge lane_2_clk_i or negedge lane_2_rst_n_i) begin
    if(lane_2_rst_n_i == 1'b0) 
        lane2_dout_o <= 40'd0 ;
    else
        lane2_dout_o <= ~lane2_din_i ;
end
always @(posedge lane_3_clk_i or negedge lane_3_rst_n_i) begin
    if(lane_3_rst_n_i == 1'b0) 
        lane3_dout_o <= 40'd0 ;
    else
        lane3_dout_o <= ~lane3_din_i ;
end


endmodule