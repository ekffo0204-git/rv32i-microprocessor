`timescale 1ns / 1ps

module MEM_STAGE(
	//SRAM
	input wire clk,
    input wire [3:0] byte_enable, //from Byte Enable Unit
    input wire read_write, //pipelined from ID_EX
    input wire chip_select, //pipelined from ID_EX
    input wire [9:0] addr, //from ALU
    input wire [31:0] input_data, //store data pipelined from ID_EX (rs2 data)
    output wire signed [31:0] load_data,

	//PIPELINE_MEM_WB
	input wire Reg_write_EX_MEM,
	input wire [31:0] inst_EX_MEM,
	input wire [31:0] ALU_result_EX_MEM,
	input wire Data_transfer_inst_signal_EX_MEM, //selecting signal

	output wire Reg_write_MEM_WB,
	output wire [31:0] inst_MEM_WB,
	output wire signed [31:0] load_data_MEM_WB,
	output wire Data_transfer_inst_signal_MEM_WB,
	output wire signed [31:0] ALU_result_MEM_WB
);

SRAM u0( .clk(clk), .byte_enable(byte_enable), .read_write(read_write), .chip_select(chip_select),
		 .addr(addr), .input_data(input_data), .output_data(load_data));

//고쳐야 함
PIPELINE_MEM_WB u2( .clk(clk), .Reg_write(Reg_write_EX_MEM), .inst(inst_EX_MEM), .load_data(load_data),
			 .Data_transfer_inst_signal(Data_transfer_inst_signal_EX_MEM),
			 .ALU_result(ALU_result_EX_MEM),
				
			 .Reg_write_MEM_WB(Reg_write_MEM_WB), .inst_MEM_WB(inst_MEM_WB),
			.load_data_MEM_WB(load_data_MEM_WB), .Data_transfer_inst_signal_MEM_WB(Data_transfer_inst_signal_MEM_WB),
				.ALU_result_MEM_WB(ALU_result_MEM_WB));

endmodule



module PIPELINE_MEM_WB(
	input wire clk,
	input wire Reg_write,
	input wire [31:0] inst,
	input wire [31:0] load_data, //from Data Memory
	input wire  Data_transfer_inst_signal,
	input wire signed [31:0] ALU_result,

	output reg Reg_write_MEM_WB,
	output reg [31:0] inst_MEM_WB,
 	output reg [31:0] load_data_MEM_WB,
	output reg Data_transfer_inst_signal_MEM_WB,
	output reg signed [31:0] ALU_result_MEM_WB 
);

wire rst_MEM_WB;
wire en_MEM_WB;
assign rst_MEM_WB = 1;
assign en_MEM_WB = 1;

always @(posedge clk or negedge rst_MEM_WB) begin
		if (!rst_MEM_WB) begin
		#1
		load_data_MEM_WB <=0;
		Reg_write_MEM_WB <=0;
		inst_MEM_WB <=0;
		Data_transfer_inst_signal_MEM_WB <=0;
		ALU_result_MEM_WB <=0;  
        end

        else if (en_MEM_WB) begin
        #1 
		load_data_MEM_WB <=load_data;
		Reg_write_MEM_WB <=Reg_write;
		inst_MEM_WB <=inst;
		Data_transfer_inst_signal_MEM_WB <= Data_transfer_inst_signal;
		ALU_result_MEM_WB <= ALU_result;
		end
end

endmodule

