module Wrapper(
    input wire clk,
    input wire rst_n,
	 
    input wire wait_request_MEM,
	 input wire wait_request_PM,
	 
	 input wire [31:0] read_data_PM,
    input wire [31:0] read_data_MEM,

    output wire [31:0] address_PM,     
    output wire        read_PM,         
    output wire        write_PM,        
    output wire [31:0] writedata_PM,    
    output wire [3:0]  byteenable_PM,   

    output wire [31:0] address_MEM,     
    output wire        read_MEM,      
    output wire        write_MEM,       
    output wire [31:0] writedata_MEM,    
    output wire [3:0]  byteenable_MEM    
);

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

