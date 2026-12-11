`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    09:33:48 11/27/2026 
// Design Name: 
// Module Name:    top 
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
module top(
	clockext100MHz,	// master clock input (external oscillator 100MHz)
			reset_n,        // external reset, active low
	//------------------------------------------------------------------
			// push buttons: button down = logic 1 (no debouncing hw)
	btnu,			// button up
	btnr,
	btnd,
	btnl,			// button left
	btnc,           // button center

	//------------------------------------------------------------------
			// Slide switches:
	sw0,
	sw1,
	sw2,
	sw3,
	sw4,
	sw5,
	sw6,
	sw7,

	//------------------------------------------------------------------
	// LEDs: logic 1 lights the LED
	ld7,			// LED 7 (leftmost)
	ld6,
	ld5,
	ld4,
	ld3,
	ld2,
	ld1,
	ld0,			// LED 6 (rightmost)


	//------------------------------------------------------------------
	// Serial interface (RS232 port)
	tx,			// tx data (output from the user circuit)
	rx			// rx data (input to the user circuit)

    );
// clocks:
input			clockext100MHz, reset_n;
 
// push buttons:
input			btnu, btnr, btnd, btnl, btnc;

// slide switches:
input			sw7, sw6, sw5, sw4, sw3, sw2, sw1, sw0;

// LEDs:
output 		ld0, ld1, ld2, ld3, ld4, ld5, ld6, ld7;

// RS232:
input			rx;
output		tx;


// global synchronous reset, active high
reg			reset_d, reset;

// UART local signals:
wire        txen, rxready, txready;

// data bus between UART and the command interpreter:
wire [ 7:0] din, dout;

// General 32-bit I/O ports:
wire [31:0] P0out, P1out, P2out, P3out,
            P4out, P5out, P6out, P7out,
				P8out, P9out, PAout, PBout,
				PCout, PDout, PEout, PFout; // output ports (32 bits)
			
wire [31:0] P0in,  P1in,  P2in,  P3in,
            P4in,  P5in,  P6in,  P7in;  // input ports (32 bits)
				
//wires myRAM
wire [31:0] addr1, addr2, Wdata1, Wdata2, Rdata1, Rdata2;
wire 			Wenable1, Wenable2;

//wires seqsearch
wire [11:0] datain;        // Data input, 12 bits
wire        datain_enable; // New data input is valid when datain_enable==1
wire        busy;          // high while the search process is running
wire        ready;         // output data is ready: updated with the search results
wire        found;         // 1 if found at least 1 time, 0 if not found
wire [15:0] position;      // Index (ROM address) of first occurence
wire [ 7:0] count;          // Number of occurences, up to 255




always @(posedge clockext100MHz)
begin
  reset_d <= ~reset_n;
  reset   <= reset_d;
end

// SUART (simple USART: 115200 baud, 8bit, 1 stop bit, no parity):
uart  #( .INPUT_CLOCK_FREQUENCY(100_000_000), // master clock frequency, Hz
			.TX_BAUD_RATE(115_200),     // transmit baudrate
			.RX_BAUD_RATE(115_200)      // receive baudrate
        ) 
		  uart_1 ( 
				.clock(clockext100MHz),	// master clock (100MHz)
				.reset(reset),			// master reset, assynchronous, active high
				.tx(tx),					// tx data, connected to rx input
				.rx(rx),					// rx data, connected to tx output
				.txen(txen),			// load data into transmit buffer and initiate a transmission
				.txready(txready),	// ready to receive a new byte to tx
				.rxready(rxready),	// data is ready at dout port
				.dout(dout),			// data out (received data)
				.din(din)				// data in (data to transmit)
                );


// Command interpreter:
ioports ioports_1 ( 
		.clk(clockext100MHz),	// master clock 
		.reset(reset),		// master reset, assynchronous, active high

		.load(rxready),		// load enable for din bus
		.ready(txready),		// ready to consume dout data
		.enout(txen),			// enable loading of dout data

		.datain(dout),		// data in bus (8 bits), from USART
		.dataout(din),		// data out bus (8 bits), to USART

		.in0(P0in),		  
		.in1(P1in),			
		.in2(P2in),        
		.in3(P3in),			
		.in4(P4in),		  
		.in5(P5in),			
		.in6(P6in),        
		.in7(P7in),			

		.out0(P0out),			// P0 output port (32 bits)
		.out1(P1out),			
		.out2(P2out),			
		.out3(P3out),			

		.out4(P4out), 		
		.out5(P5out),
		.out6(P6out),
		.out7(P7out),

		.out8(P8out), 					 
		.out9(P9out),
		.outa(PAout),
		.outb(PBout),

		.outc(PCout), 					 
		.outd(PDout),
		.oute(PEout),
		.outf(PFout)            // PF output port has automatic return to zero
					);
					
myRAM  #( .RAMSIZE(1024) ) 
	  myRAM_1 ( 
			.clock1(clockext100MHz),	// master clock (100MHz)
			.clock2(clockext100MHz),
			.addr1(P0out),
			.addr2(addr2),
			.Wdata1(P3in),
			.Wdata2(Wdata2),
			.Rdata1(P1out),
			.Rdata2(Rdata2),
			.Wenable1(PFout),
			.Wenable2(Wenable2)
			);
						
/*seqsearch #( .MAXROM(65536) )
		seqsearch_1(
        .clock(clockext100MHz),
		  .reset(reset),
		  .datain(datain),        // Data input, 12 bits
		  .datain_enable(datain_enable), // New data input is valid when datain_enable==1		  
		  .busy(busy),          // high while the search process is running
		  .ready(ready),         // output data is ready: updated with the search results
		  .found(found),         // 1 if found at least 1 time, 0 if not found
		  .position(position),      // Index (ROM address) of first occurence
		  .count(count)          // Number of occurences, up to 255
		  );*/
		  

endmodule
