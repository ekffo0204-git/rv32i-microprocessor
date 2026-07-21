module WB_STAGE(
	input wire Data_transfer_inst_signal, //selecting signal
	input wire signed [31:0] load_data,
	input wire signed [31:0] ALU_result,
	
	output wire signed [31:0] WB_output
);




WB_MUX u1( .Data_transfer_inst_signal(Data_transfer_inst_signal), .load_data(load_data), .ALU_result(ALU_result), .WB_output(WB_output) );

endmodule


module WB_MUX(
	input wire Data_transfer_inst_signal, //selecting signal
	input wire signed [31:0] load_data,
	input wire signed [31:0] ALU_result,
	output wire signed [31:0] WB_output
);

assign WB_output = ( Data_transfer_inst_signal == 1 ) ? load_data : ALU_result;

endmodule
