//-----
//  FEUP / M.EEC - Digital Systems Design 2026/2027
//
// 	Joao Barrosa - 23/10
//  Pedro Cunha
//
//-----

module psddivide #(parameter NBITS = 32)
   (
	input             clock,		//master clock
	input             reset,		//synch reset, active high
	input             start,		//start a new division
	input             stop,			//load output registers
	input      [NBITS - 1 :0] dividend,		// dividend
	input      [NBITS - 1 :0] divisor,		// divisor
	output reg [NBITS - 1 :0] quotient,		// quotient
	output reg [NBITS - 1 :0] rest			// rest
	); 

reg [(2*NBITS) - 1 :0] rdiv;
reg [NBITS - 1 :0] rdivisor;

reg [NBITS - 2:0] l_rdiv;
reg [NBITS:0] h_rdiv;

wire [NBITS:0] prest;

always @* begin

if (start)
	h_rdiv <= {{(NBITS){1'b0}}, dividend[NBITS - 1]};
else
	if (prest[NBITS])
		h_rdiv <= rdiv[(2*NBITS) - 2 :NBITS - 2];
	else
		h_rdiv <= {prest[NBITS - 1 :0], rdiv[NBITS - 2]};
		
end

always @* begin
if (start)
	l_rdiv <= dividend[NBITS - 2:0];
else
	l_rdiv <= {rdiv[NBITS - 3 :0], ~prest[NBITS]};
end

assign prest = rdiv[(2*NBITS) - 1 :NBITS - 1 ] - {1'b0, rdivisor};

always @(posedge clock) begin
if (reset) begin
	rdivisor <= 0;
	rest <= 0;
	quotient <= 0;
end else
	if (start) begin
		rdivisor <= divisor;	
	end

	if (stop) begin
		rest[NBITS - 1 :0] <= rdiv[(2*NBITS) - 1 :NBITS];
		quotient <= rdiv[NBITS - 1 :0];
	end

end

always @(posedge clock) begin
if (reset)
	rdiv <= {(2*NBITS){1'b0}};
else
	rdiv <= {h_rdiv, l_rdiv};
end

endmodule
