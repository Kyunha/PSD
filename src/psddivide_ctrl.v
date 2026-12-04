//-----
//  FEUP / M.EEC - Digital Systems Design 2022/2023
//
//
//
// The controller for the sequential divider
//
//-----

module psddivide_ctrl
   (
	input         clock,		//master clock
	input         reset,		//synch reset, active high
   input         run,          //set to 1 during one clock to start a division
	output        start,		//start a new division
	output        stop,			//load output registers
	output        busy,          //divider is busy not accepting new divisions
	

	input  [31:0]   dividend,
	input  [31:0]   divisor,
	output [31:0]   quotient,
	output [31:0]   rest
	
		
	
	); 
	
reg [31:0] X, Y;

endmodule
