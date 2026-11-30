/*********************************************************************************************************************
 File Name       : dprx_10b_err_sync.v  

 Description     : This module synchronises the DisplayPort Rx 8b/10b lane error flags (code
                   error, block/comma error, receive error and running-disparity error)
                   from the link clock domain into the pixel clock domain.
 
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
module dprx_10b_err_sync 
	(
		input                           dpclk_i    ,        // Display port input clock 
		input                           dprst_n_i  ,        // Dispaly port actice low reset
		input                           pclk_i     ,		// pixel clock input 
		input                           prst_n_i   ,		// pixel active low reset input 
		input                           aligned_i  ,        // input aligned 
		input      		[3  : 0]        b_cerr_i   ,        // b_cerr input 
		input      		[3  : 0]        code_err_i ,        // code error input 
		input      		[3  : 0]        rderr_i    ,		// read error input 
		input                           rxerr_i    ,		// receiver error input 
		output     reg                  sync_err_o 		    // sync error output 
               
	) ;

/************************************************************************************************************
 Wire and Register declarations
************************************************************************************************************/
 reg                                 err                     ;
 reg                                 err_1dly                ;
 reg                                 err_2dly                ;

/************************************************************************************************************
 Synchronous blocks
************************************************************************************************************/
// Lane-error OR gate on dpclk_i: fuses misalignment, b_cerr, 10b code error, running-disparity error and rxerr into a single err flag.
always @(posedge dpclk_i or negedge dprst_n_i) begin
    if(dprst_n_i == 1'b0) 
        err <= 1'd0 ;
    else 
        err <= (!aligned_i) | (|b_cerr_i) | (code_err_i!=4'b1111) | (|rderr_i) | rxerr_i ;
end

// Three-stage synchronizer on pclk_i: resample err into the pixel-clock domain via err_1dly / err_2dly, driving sync_err_o.
always @(posedge pclk_i or negedge prst_n_i) begin
    if(prst_n_i == 1'b0) begin
        err_1dly    <= 1'd0 ;
        err_2dly    <= 1'd0 ;
        sync_err_o  <= 1'd0 ;
    end
    else begin
        err_1dly    <= err ;
        err_2dly    <= err_1dly ;
        sync_err_o  <= err_2dly ;
    end
end

endmodule
