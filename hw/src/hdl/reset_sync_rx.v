/*********************************************************************************************************************
 File Name       : reset_sync_rx.v  

 Description     : This module implements a dual-register asynchronous reset synchroniser for
                   the DisplayPort Rx clock domain.
 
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

module reset_sync_rx_d(
    clk_i                   ,
    rst_n_i                 ,
    rst_n_o                 
) ;

// ---------------------------------------------------------------------------
// ports
// ---------------------------------------------------------------------------
input                           clk_i                   ;        // input clock 
input                           rst_n_i                 ;		 // active low asynchronous reset input 
output                          rst_n_o                 ; 		 // active low reset output

/************************************************************************************************************
 Wire and Register declarations
************************************************************************************************************/
reg                             rst_n_o                 ;
reg                             reg0                    ;
reg                             reg1                    ;
/************************************************************************************************************
 Synchronous blocks
************************************************************************************************************/
// Dual-FF reset synchronizer on clk_i (DP Rx domain): async-assert, sync-deassert of rst_n_o after rst_n_i releases.
always @(posedge clk_i or negedge rst_n_i) begin
    if(rst_n_i == 1'b0) begin
        reg0    <= 1'd0 ;
        reg1    <= 1'd0 ;
        rst_n_o <= 1'd0 ;
    end
    else begin
        reg0    <= 1'b1 ;
        reg1    <= reg0 ;
        rst_n_o <= reg1 ;
    end
end

endmodule
