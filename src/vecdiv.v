`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    09:33:02 12/04/2026 
// Design Name: 
// Module Name:    vecdiv 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module vecdiv(
    input [31:0] Rdata,
    input startvd,
    input [31:0] Ndata,
    output [31:0] Addr,
    output [31:0] Wdata,
    output Wenable,
    output busyvd
    );

wire [31:0] divisor, dividend, quotient, rest;

wire run, busy;
	 
	 
psddivide_top
    psddivide_1
    ( 
	    .clock( clock ), // master clock, active in the positive edge
        .reset( reset ), // master reset, synchronous and active high
		
        .run( run ), // set to 1 during one clock cycle to start a division
        .busy( busy ),   // set to 1 during one clock cycle to load the output registers
		
        .dividend( dividend ),  // the operands
        .divisor( divisor ), 
		
        .quotient( quotient ),  // the results
        .rest( rest ) 
    ); 

vecdiv_ctrl
    vecdiv_ctrl_1
    (   
        .clock ( clock ),
        .reset ( reset ),

        .busyvd ( busyvd ),
        .startvd ( startvd ),

        // Memory Access
        .Rdata ( Rdata ),
        .Wdata ( Wdata ),
        .Wenable ( Wenable ),
        .Ndata ( Ndata ),

        // PSD Divide
        .run( run ), // set to 1 during one clock cycle to start a division
        .busy( busy ),   // set to 1 during one clock cycle to load the output registers

        .dividend( dividend ),  // the operands
        .divisor( divisor ), 
        .quotient( quotient ),  // the results
        .rest( rest ), 

    );
		  
endmodule
