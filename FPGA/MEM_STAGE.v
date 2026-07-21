
module MEM_STAGE(
	input wire clk,
	input wire rst_n,

   	input wire [31:0] load_data,
	output wire [31:0] aligned_load_data,
	
	input wire rden_EX_MEM,
	input wire [3:0] ByteEnable_EX_MEM,
	
	//PIPELINE_MEM_WB
	input wire Reg_write,
	input wire [31:0] inst,
	input wire Data_transfer_inst_signal,
	input wire signed [31:0] ALU_result, 
	
	output wire Reg_write_MEM_WB,
	output wire [31:0] inst_MEM_WB,
 	output wire [31:0] load_data_MEM_WB,
	output wire Data_transfer_inst_signal_MEM_WB,
	output wire signed [31:0] ALU_result_MEM_WB  
);


Load_Masking lm_MEM (
    .data_in(load_data),     // 리틀 엔디안 입력
	 .Data_transfer_inst_signal(Data_transfer_inst_signal),
	 .rden(rden_EX_MEM),
	 .inst(inst), //for funct3
    .byteena(ByteEnable_EX_MEM),     // 바이트 인에이블 신호
    .data_out(aligned_load_data)     // 출력값 (byteena에 따라 달라짐)
);

PIPELINE_MEM_WB u2( .clk(clk), .Reg_write(Reg_write), .inst(inst), .load_data(aligned_load_data), .Data_transfer_inst_signal(Data_transfer_inst_signal),
					.ALU_result(ALU_result),
				.Reg_write_MEM_WB(Reg_write_MEM_WB), .inst_MEM_WB(inst_MEM_WB), .load_data_MEM_WB(load_data_MEM_WB),
				.Data_transfer_inst_signal_MEM_WB(Data_transfer_inst_signal_MEM_WB),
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
		load_data_MEM_WB <=0;
		Reg_write_MEM_WB <=0;
		inst_MEM_WB <=0;
		Data_transfer_inst_signal_MEM_WB <=0;
		ALU_result_MEM_WB <=0;  
      end

      else if (en_MEM_WB) begin
		load_data_MEM_WB <=load_data;
		Reg_write_MEM_WB <=Reg_write;
		inst_MEM_WB <=inst;
		Data_transfer_inst_signal_MEM_WB <= Data_transfer_inst_signal;
		ALU_result_MEM_WB <= ALU_result;
		end
end

endmodule
