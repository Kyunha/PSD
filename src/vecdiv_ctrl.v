module vecdiv_ctrl
(
	input         clock,		//master clock
	input         reset,		//synch reset, active high

	input         startvd,		//start a new division
	output        busyvd,          //divider is busy not accepting new divisions
	
    output reg  [31:0] Addr,
    input       [31:0] Rdata,
    output reg  [31:0] Wdata,
    output             Wenable,
    input       [31:0] Ndata,

	output [31:0] dividend,
	output [31:0] divisor,
	input  [31:0] quotient,
	input  [31:0] rest,

    output  	  run,          //set to 1 during one clock to start a division
    input         busy
); 
	
reg [31:0] X, Y;
reg [3:0] cur_state, next_state;

parameter   IDLE            = 4'd00,
            LOAD_DIVIDEND   = 4'd01,
            LOAD_DIVISOR    = 4'd02,
            RUN_DIVISION    = 4'd03,
            WAIT_DIVISION   = 4'd04,
            WRITE_REST      = 4'd05,
            WRITE_QUOTIENT  = 4'd06,
            ADDR_CHECK      = 4'd07;

always @(*) begin

    case (cur_state)
        IDLE: 
            next_state = startvd ? LOAD_DIVIDEND : IDLE;

        LOAD_DIVIDEND:
            next_state = LOAD_DIVISOR;

        LOAD_DIVISOR:
            next_state = RUN_DIVISION;

        RUN_DIVISION:
            next_state = WAIT_DIVISION;

        WAIT_DIVISION:
            next_state = busy ? WAIT_DIVISION : WRITE_REST;

        WRITE_REST:
            next_state = WRITE_QUOTIENT;

        WRITE_QUOTIENT:
            next_state = ADDR_CHECK;

        ADDR_CHECK:
            next_state = (Addr == Ndata * 2) ? IDLE : RUN_DIVISION;
    endcase

end

always @ (posedge clock) begin
    if (reset)
        cur_state <= IDLE;
    else begin
        cur_state <= next_state;
        case (cur_state)
            IDLE:
                Addr <= 32'd0;
            LOAD_DIVIDEND:
                X <= Rdata;
                Addr <= Addr + 2'b1;
            LOAD_DIVISOR:
                Y <= Rdata;  
            WRITE_REST:
                Wdata <= rest;
                Addr <= Addr - 2'b1;
            WRITE_QUOTIENT:
                Wdata <= quotient;
                Addr <= Addr + 2'b2;                

        endcase
    end
end

assign run =     (cur_state == RUN_DIVISION);
assign busyvd =  (cur_state != IDLE);
assign Wenable = (cur_state == WRITE_QUOTIENT | cur_state == WRITE_REST);
assign dividend = X;
assign divisor  = Y;

endmodule