// Wrapper module for the RV32I core
// Connects the core to the Program Memory and Data Memory interfaces through glue modules.

module Wrapper(
    input wire clk,
    input wire rst_n,
	
    // These signals are declared to satisfy Platform Designer requirements,
    // but are not used in this design.
    input wire wait_request_MEM,
	input wire wait_request_PM,
	
    // Data returned from Program Memory
	input wire [31:0] read_data_PM,

    // Data returned from Data memory
    input wire [31:0] read_data_MEM,

    // Program Memory interface
    output wire [31:0] address_PM,     
    output wire        read_PM,         
    output wire        write_PM,        
    output wire [31:0] writedata_PM,    
    output wire [3:0]  byteenable_PM,   

    // Data Memory interface
    output wire [31:0] address_MEM,     
    output wire        read_MEM,      
    output wire        write_MEM,       
    output wire [31:0] writedata_MEM,    
    output wire [3:0]  byteenable_MEM    
);

// Internal signals exported from the Core and connected to the Glue modules.
// Only PM_addr is required. Other PM signals are fixed because Program memory is read-only.
wire [31:0] PM_addr;

wire [31:0] MEM_addr;
wire MEM_read; 
wire MEM_write; 
wire [31:0] MEM_writedata;
wire [3:0] MEM_byteEnable; 

Core c0(
	.clk           (clk),
    .rst_n         (rst_n),
    
    .PM_read_data(read_data_PM),
	.MEM_read_data(read_data_MEM),
	
	.PM_addr(PM_addr),
	.MEM_addr(MEM_addr),
	 
	.MEM_read(MEM_read),
	.MEM_write(MEM_write),
	 
	.MEM_writedata(MEM_writedata),
	.MEM_byteEnable(MEM_byteEnable)
);

// Program Memory glue module.
// PM is read-only, so control signals are fixed and only the address varies.
glue pm0 (
    .address_m(PM_addr),   
    .read_m(1),       
    .write_m(0),        
    .writedata_m(32'b0),  
    .byteenable_m(4'b1111),
	
    .address(address_PM),    
    .read(read_PM),       
    .write(write_PM),        
    .writedata(writedata_PM),      
    .byteenable(byteenable_PM)
);

// DM supports both read and write operations, so all control signals vary.
glue dm0 (
    .address_m(MEM_addr),      
    .read_m(MEM_read),         
    .write_m(MEM_write),        
    .writedata_m(MEM_writedata),  
    .byteenable_m(MEM_byteEnable),

    .address(address_MEM),     
    .read(read_MEM),        
    .write(write_MEM),       
    .writedata(writedata_MEM),      
    .byteenable(byteenable_MEM)
);

endmodule

