module glue (
    // Fundamental Signals
    input wire [31:0] address_m,      // Address lines (max 32-bit)
    input wire        read_m,         // Read request
    input wire        write_m,         // Write request
    input wire [31:0] writedata_m,  // 필요하면 추가
    input wire [3:0]  byteenable_m,
	 input wire 		 chip_select_m,


    //output  wire        chipselect,  // Chip-select signal
    output  wire [31:0] address,     // Address lines (max 32-bit)
    output  wire        read,        // Read request from master
    output  wire        write,        // Write request from master
    output  wire [31:0] writedata,       // Write data from master
    output  wire [3:0]  byteenable,      // Byte enable (example: 4 for 32-bit bus)
	 output  wire 			chip_select
    // If you use writebyteenable instead of write + byteenable, comment above two and use below:
    // input  wire [3:0]  writebyteenable,
    //input  wire        begintransfer    // First cycle of transfer (optional, peripheral-specific)
);

//Master랑 Fabric만 stall. Slave는 stall되지 않음

assign address = address_m;
assign read = read_m;
assign write = write_m;
assign writedata = writedata_m;
assign byteenable = byteenable_m;
assign chip_select = chip_select_m;




endmodule



