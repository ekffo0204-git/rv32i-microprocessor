// Simple pass-through glue logic
// Added to maintain a modular design structure and allow future extensions

module glue (
    // Fundamental Signals
    input wire [31:0] address_m,    
    input wire        read_m,         // Read request
    input wire        write_m,         // Write request
    input wire [31:0] writedata_m,  
    input wire [3:0]  byteenable_m,
	//input wire 		  chip_select_m,

    output  wire [31:0] address,     
    output  wire        read,        
    output  wire        write,      
    output  wire [31:0] writedata,       
    output  wire [3:0]  byteenable,      
	//output  wire 			chip_select
    // If you use writebyteenable instead of write + byteenable, comment above two and use below:
    // input  wire [3:0]  writebyteenable,
    // input  wire        begintransfer    // First cycle of transfer (optional, peripheral-specific)
);

//Master랑 Fabric만 stall. Slave는 stall되지 않음?????????
//Chip-select is handled by Platform Designer.
// The interconnect decodes the address and automatically selects the target slave.
assign address = address_m;
assign read = read_m;
assign write = write_m;
assign writedata = writedata_m;
assign byteenable = byteenable_m;
//assign chip_select = chip_select_m;

endmodule



