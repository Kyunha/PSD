/*
 PSD / MEEC
 jca@fe.up.pt
 
 Example design of a datapath + controller
 
 Functional description:
 
 Receives a 12-bit word and searches that word in an unordered list stored into a memory
 (in this example, the memory behaves as a ROM memory, initialized with a random set of values)
 
 If the word is found one or more times, the output "found" is set to 1 (0 if not found).
 
 If the word is found, the output "position" indicates the index (or ROM address) of the first
 occurence and the output "count" contains the number of occurences, saturated to the
 maximum 8-bit value (255).
 
 While a search process is running, the output "busy" is set to 1 and new input words
 are ignored.
 
 The output "ready" is set to 1 during a single clock cycle when the search process terminates.
 
 
*/
module seqsearch(
          input         clock,
		  input         reset,
		  input  [11:0] datain,        // Data input, 12 bits
		  input         datain_enable, // New data input is valid when datain_enable==1
		  
		  output        busy,          // high while the search process is running
		  output        ready,         // output data is ready: updated with the search results
		  output        found,         // 1 if found at least 1 time, 0 if not found
		  output [15:0] position,      // Index (ROM address) of first occurence
		  output [ 7:0] count          // Number of occurences, up to 255
		  );

//---------------------------------------------------------------------------

// List size
parameter MAXROM = 65536;
		 
// The ROM with the list of data to be searched:
reg [11:0] ROMlist[0:MAXROM-1];
integer i;
initial
begin
  // Intialize memory with some random data:
  for(i=0; i<MAXROM; i=i+1)
    ROMlist[i] = $random();
end



  
//---------------------------------------------------------------------------
// Registers of the datapath:
// register datain_r[11:0] holds the input data:
reg [11:0] datain_r;
// register count_r[7:0] counts the number of occurences
reg [ 7:0] count_r;
// Register loaded with the first position found:
reg [15:0] position_r;
// Register loaded with the found status:
reg        found_r;


//---------------------------------------------------------------------------
// Interface to the ROM memory:
reg [15:0] ROMaddress;
reg [11:0] ROMdataout;


//---------------------------------------------------------------------------
// Control signals from the FSM to the datapath:
// the first set are control signals used only internally:
reg reset_counter;
reg inc_counter;
reg reset_ROM_address;
reg inc_ROM_address;
reg load_outposition;
reg set_found;
reg reset_found;


// These are control signals connected directly to the outputs ready and busy
reg ready_c;
reg busy_c;

// The output from the equality comparator:
wire dataequal;


//---------------------------------------------------------------------------
// Memory read process, sync'd with clock:
always @(posedge clock)
  ROMdataout <= ROMlist[ ROMaddress ];
  
//-------------------------------------------------------
// The datapath:
always @(posedge clock)
if ( reset )
begin
  ROMaddress  <= 16'd0;
  datain_r    <= 12'd0;
  count_r     <=  8'd0;
  position_r  <= 16'd0;
  found_r     <=  1'b0;
end
else
begin
  if ( datain_enable )
    datain_r <= datain;
	
  if ( reset_counter )
    count_r <= 8'd0;
  else
    if ( inc_counter && count_r < 255 )
	  count_r <= count_r + 1;
	  
  if ( reset_ROM_address )
    ROMaddress <= 16'd0;
  else
    if ( inc_ROM_address )
	  ROMaddress <= ROMaddress + 1;
	  
  if ( load_outposition )
    position_r <= ROMaddress;

  if ( set_found )
    found_r <= 1'b1;
	
  if ( reset_found )
    found_r <= 1'b0;
	
end  

// The comparator (combinational):
assign dataequal = ROMdataout == datain_r;

//---------------------------------------------------------------------------
// The finite-state machine (controller)
// State register and next state combinational output:
reg [1:0] state;
reg [1:0] next_state;

// FSM states:
parameter IDLE      = 0,
          READ_DATA = 1,
		  COMPARE   = 2,
		  INCADDRESS= 3;

// State register:
always @(posedge clock)
if ( reset )
begin
  state <= IDLE;
end
else
begin
  state <= next_state;
end

// Outputs are the control lines to the datapath
// Mealy FSM: outputs are a combinational 
//            function of the current state and the inputs
always @*
begin
  // all control signals default to zero:
  reset_counter = 0;
  inc_counter = 0;
  reset_ROM_address = 0;
  inc_ROM_address = 0;
  load_outposition = 0;
  set_found = 0;
  reset_found = 0;
  ready_c = 0;
  busy_c = 0;
  
  // The default next state is always the current state:
  next_state = state;
  
  case (state)
    IDLE: 
	      begin
	        if ( datain_enable )
			begin
			  reset_ROM_address = 1;
			  reset_counter = 1;
			  reset_found = 1;
			  next_state = READ_DATA;
			end
	      end
    READ_DATA: // Load ROM output data from current address
	      begin
		    busy_c = 1;
			next_state = COMPARE;
		  end
    COMPARE:
	      begin
		    busy_c = 1;
		    if ( dataequal )
			begin
			  inc_counter = 1;
			  if ( found_r == 0 )
			  begin
			    set_found = 1;
				load_outposition = 1;
			  end
            end
			next_state = INCADDRESS;
		  end
	INCADDRESS:
	      begin
		    busy_c = 1;
		    if ( ROMaddress != MAXROM-1 )
			begin
			  inc_ROM_address = 1;
			  next_state = READ_DATA;
			end
			else
			begin
			  ready_c = 1;
			  next_state = IDLE;
			end			
		  end  
  endcase
end

// Connection to outputs:
assign ready    = ready_c;
assign busy     = busy_c;
assign position = position_r;
assign found    = found_r;
assign count    = count_r;

endmodule
