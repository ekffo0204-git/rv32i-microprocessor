module Core(
	input wire clk,
    input wire rst_n,
	 
	input wire [31:0] PM_read_data,
	input wire [31:0] MEM_read_data,
	
    output wire [31:0] PM_addr,
	output wire [31:0] MEM_addr,
	 
	output wire MEM_read,
	output wire MEM_write,
	 
	output wire [31:0] MEM_writedata,
	output wire [3:0] MEM_byteEnable
);


/*
module Top(
	input wire clk,
    input wire rst_n,

    output wire [31:0] selected_PC, //PM_addr__

    output wire [31:0]ALU_result, //MEM_addr__
    output wire rden_ID_EX, //MEM_read__
    output wire wren_ID_EX, //MEM_write__
    output wire [31:0] storedata, //MEM_writedata__
    output wire [3:0] ByteEnable, //MEM_byteEnable__
	

    input wire [31:0] inst_out, //PM_read_data__
    input wire [31:0] load_data, //MEM_read_data__
	 
	 output wire Data_transfer_inst_signal_ID_EX, //MEM_chipselect
	 output wire stall //PM_chipselect

);
*/

wire [31:0] storedata; //from store_masking module
wire [3:0] ByteEnable; //from store_masking module

assign PM_addr = selected_PC; 
assign MEM_addr = ALU_result; 

assign MEM_read = rden_ID_EX;
assign MEM_write = wren_ID_EX;

assign MEM_writedata = storedata;
assign MEM_byteEnable = ByteEnable;

assign inst_out = PM_read_data;
assign load_data = MEM_read_data;

wire stall;

wire [31:0] inst_out, inst_IF_ID, inst_ID_EX, inst_EX_MEM, inst_MEM_WB;
wire signed [31:0] WB_forwarding_result1_ID_EX,WB_forwarding_result2_ID_EX;

wire [31:0] selected_PC, pc_out, pc_IF_ID, PC_ID_EX;
wire [31:0] Target_pc, next_pc;

wire signed [31:0] ALU_result, ALU_result_EX_MEM, ALU_result_MEM_WB;
wire signed [31:0] WB_output;

wire Data_transfer_inst_signal_ID_EX, Data_transfer_inst_signal_EX_MEM, Data_transfer_inst_signal_MEM_WB;
wire Reg_write_ID_EX, Reg_write_EX_MEM, Reg_write_MEM_WB;
wire ALUsrc_ID_EX;

wire  rden_ID_EX, rden_EX_MEM;
wire  wren_ID_EX, wren_EX_MEM;

wire signed [31:0] WB_result_x4, WB_result_x5;

wire signed [31:0] WB_forwarding_result1, WB_forwarding_result2;
wire [1:0] WB_forwarding_sig_ID1, WB_forwarding_sig_ID2;

wire [3:0] ALUop_ID_EX;
wire signed [31:0] operand1, operand2;

wire [4:0] rd_WB;
assign rd_WB = inst_MEM_WB[11:7];

wire [1:0] forwarding_sig1, forwarding_sig2;

wire signed [31:0] imm_out, imm_ID_EX;
wire signed [31:0] forward_result1, forward_result2;

wire Branch_flag;
wire Branch_forwarding_signal1, Branch_forwarding_signal2;
wire signed [31:0] Branch_input1, Branch_input2;

wire jump, jalr_signal, Branch;
wire signed [31:0] PC_or_rs1;
wire selecting_signal;

wire [3:0] ByteEnable_EX_MEM;

wire [31:0] load_data, load_data_MEM_WB, aligned_load_data;


IF_STAGE IF (
	// PC_REG
    .clk(clk),
    .rst_n(rst_n),
	 
	.pc_out(pc_out),
	 
	//ADDER
    .stall(stall),
	.next_pc(next_pc),

    .inst_out(inst_out),
	 
	//TARGET_PC_UNIT
    .jalr(jalr_signal), .rs1(Branch_input1), .imm(imm_out),
	 
    .PC_or_rs1(PC_or_rs1), .Target_pc(Target_pc),
	 
	//PC_SELECTING_MUX
    .jump(jump), .Branch(Branch), .Branch_flag(Branch_flag), 
	 
    .selecting_signal(selecting_signal), .selected_PC(selected_PC),
	
	.pc_IF_ID(pc_IF_ID),
	.inst_IF_ID(inst_IF_ID)

);



ID_STAGE ID (
    .clk(clk),
    .rst_n(rst_n),

    .jump(jump),
    .jalr_signal(jalr_signal),
    .Branch(Branch),

    .inst(inst_out),
    .write_data(WB_output),
    .rd_WB(rd_WB),
    .Reg_write_WB(Reg_write_MEM_WB),

    // IMM_GEN
    .imm_out(imm_out),

    .WB_result_x4(WB_result_x4),
    .WB_result_x5(WB_result_x5),

    // WB_FORWARDING_MUX
    .inst_MEM_WB(inst_MEM_WB),
    .Reg_write_MEM_WB(Reg_write_MEM_WB),
    .WB_forwarding_result1(WB_forwarding_result1),
    .WB_forwarding_result2(WB_forwarding_result2),
    .WB_forwarding_sig_ID1(WB_forwarding_sig_ID1),
    .WB_forwarding_sig_ID2(WB_forwarding_sig_ID2),

    // BRANCH_UNIT
    .Branch_flag(Branch_flag),

    // BRANCH_FORWARDING_UNIT
    .Reg_write_EX_MEM(Reg_write_EX_MEM),
    .inst_EX_MEM(inst_EX_MEM),
    .Branch_forwarding_signal1(Branch_forwarding_signal1),
    .Branch_forwarding_signal2(Branch_forwarding_signal2),

    // BRANCH_FORWARDING_MUX
    .ALU_result_EX_MEM(ALU_result_EX_MEM),
    .Branch_input1(Branch_input1),
    .Branch_input2(Branch_input2),

    // HAZARD UNIT
    .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM),
    .stall(stall),

    // PIPELINE_ID_EX
    .inst_IF_ID(inst_IF_ID),
    .pc_IF_ID(pc_IF_ID),
    .Reg_write_ID_EX(Reg_write_ID_EX),
    
    .ALUsrc_ID_EX(ALUsrc_ID_EX),
    .Data_transfer_inst_signal_ID_EX(Data_transfer_inst_signal_ID_EX),
    .ALUop_ID_EX(ALUop_ID_EX),
    .rden_ID_EX(rden_ID_EX),
	.wren_ID_EX(wren_ID_EX),
	 
    .inst_ID_EX(inst_ID_EX),
    .imm_ID_EX(imm_ID_EX),
    .PC_ID_EX(PC_ID_EX),
    .WB_forwarding_result1_ID_EX(WB_forwarding_result1_ID_EX),
    .WB_forwarding_result2_ID_EX(WB_forwarding_result2_ID_EX)
);



EX_STAGE EX(.clk(clk), .ALUop(ALUop_ID_EX), 
	.inst(inst_ID_EX), .Reg_write(Reg_write_ID_EX), .Data_transfer_inst_signal(Data_transfer_inst_signal_ID_EX),
	 
	//FORWARDING_UNIT
    .Reg_write_from_MEM_WB(Reg_write_MEM_WB),
    .inst_MEM_WB(inst_MEM_WB),
	 
    .forwarding_sig1(forwarding_sig1), .forwarding_sig2(forwarding_sig2),
	 
	//FORWARDING MUX
	.WB_forwarding_result1_ID_EX(WB_forwarding_result1_ID_EX),
    .WB_forwarding_result2_ID_EX(WB_forwarding_result2_ID_EX),
	 
	.WB_output(WB_output),
	 
	.forward_result1(forward_result1), .forward_result2(forward_result2),

    .ALU_result(ALU_result),  // From ALU
	 
	//ALU_MUX1
    .PC(PC_ID_EX), .operand1(operand1),
	 
	//ALU_MUX2
    .ALUsrc(ALUsrc_ID_EX), .imm(imm_ID_EX), .operand2(operand2),
	 
	.ByteEnable(ByteEnable),
	.rden_ID_EX(rden_ID_EX),
	.wren_ID_EX(wren_ID_EX),
	 
	.rden_EX_MEM(rden_EX_MEM),
	.wren_EX_MEM(wren_EX_MEM),
	.ByteEnable_EX_MEM(ByteEnable_EX_MEM),
    
	.inst_EX_MEM(inst_EX_MEM),
    .ALU_result_EX_MEM(ALU_result_EX_MEM),
    .Reg_write_EX_MEM(Reg_write_EX_MEM),
    .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM));
	 

store_masking(
	.wren(wren_ID_EX),
	.byteena(ByteEnable),
	.inputdata(forward_result2),
	.storedata(storedata)
);


MEM_STAGE MEM(.clk(clk), .rst_n(rst_n),
   .load_data(load_data),
   .aligned_load_data(aligned_load_data),
	
   .rden_EX_MEM(rden_EX_MEM),
   .ByteEnable_EX_MEM(ByteEnable_EX_MEM),
	
	//PIPELINE_MEM_WB
	.Reg_write(Reg_write_EX_MEM),
	.inst(inst_EX_MEM),
	.Data_transfer_inst_signal(Data_transfer_inst_signal_EX_MEM), 
	.ALU_result(ALU_result_EX_MEM),
	
	.Reg_write_MEM_WB(Reg_write_MEM_WB),
	.inst_MEM_WB(inst_MEM_WB),
 	.load_data_MEM_WB(load_data_MEM_WB),
	.Data_transfer_inst_signal_MEM_WB(Data_transfer_inst_signal_MEM_WB),
	.ALU_result_MEM_WB(ALU_result_MEM_WB)
);

WB_STAGE WB(.Data_transfer_inst_signal(Data_transfer_inst_signal_MEM_WB), //selecting signal
			.load_data(load_data_MEM_WB), .ALU_result(ALU_result_MEM_WB),
			.WB_output(WB_output)
);


endmodule
