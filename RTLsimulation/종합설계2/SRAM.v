`timescale 1ns / 1ps

module SRAM(
    input wire clk,
    input wire [3:0] byte_enable,
    input wire read_write,
    input wire chip_select,
    input wire [9:0] addr,
    input wire [31:0] input_data, //write data 
    output reg [31:0] output_data //instruction OR read data
);

reg [31:0] mem[0:1023]; //inst_mem: 32bit * 2^10

reg [7:0] data0[0:1023]; //byte_enable
reg [7:0] data1[0:1023];
reg [7:0] data2[0:1023];
reg [7:0] data3[0:1023];

//memory initialize
integer i;
initial begin
    $readmemh("C:/intelFPGA/23.1std/r_100.hex", mem);

for (i = 0; i < 1000; i = i + 1) begin
    data0[i] = mem[i][31:24];  
    data1[i] = mem[i][23:16];
    data2[i] = mem[i][15:8];
    data3[i] = mem[i][7:0];   

	mem[i][31:24] = data3[i];
	mem[i][23:16] = data2[i];
	mem[i][15:8] = data1[i];
	mem[i][7:0] = data0[i];
end
end

//INST MEMORY: instruction fetch
always @(posedge clk) begin
    if(chip_select) begin
    if(read_write == 0) begin //read
		data3[addr] = mem[addr][31:24];
		data2[addr] = mem[addr][23:16];  
		data1[addr] = mem[addr][15:8];   
		data0[addr] = mem[addr][7:0];    
		
			case(byte_enable)
			4'b1000: begin //1byte read
			#1 output_data <= data0[addr];
			end
			4'b0100: begin
			#1 output_data <= data1[addr];
			end
			4'b0010: begin
			#1 output_data <= data2[addr];
			end
			4'b0001: begin
			#1 output_data <= data3[addr];
			end
			4'b1100: begin //16bit half word read
			#1 output_data <= {data0[addr], data1[addr]};
			end
			4'b0011: begin
			#1 output_data <= {data2[addr], data3[addr]};
			end
			default: begin	
			#1 output_data <= {data0[addr], data1[addr], data2[addr], data3[addr]};
			end
			endcase    
	end
    else if(read_write == 1) begin //write 
        case(byte_enable)
			4'b1000: begin //1byte write
			data0[addr] = input_data[7:0];
			end
			4'b0100: begin
			data1[addr] = input_data[7:0];
			end
			4'b0010: begin
			data2[addr] = input_data[7:0];
			end
			4'b0001: begin
			data3[addr] = input_data[7:0];
			end

			4'b1100: begin //16bit half word write
			data0[addr] = input_data[15:8];
			data1[addr] = input_data[7:0];
			end
			4'b0011: begin
			data2[addr] = input_data[15:8];
			data3[addr] = input_data[7:0];
			end

			4'b1111:begin
			data0[addr] = input_data[31:24];
			data1[addr] = input_data[23:16];
			data2[addr] = input_data[15:8];
			data3[addr] = input_data[7:0];
			end
			endcase
			
		mem[addr][31:24] = data3[addr];  
		mem[addr][23:16] = data2[addr];  
		mem[addr][15:8] = data1[addr];  
		mem[addr][7:0] = data0[addr];  
    end
    end
end


endmodule
