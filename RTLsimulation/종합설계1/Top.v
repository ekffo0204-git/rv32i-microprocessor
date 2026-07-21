`timescale 1ns / 1ps

module TOP_MODULE(
//IF_STAGE
    //PC_REG
    input wire clk,
    input wire rst_n,

    output wire pc_reg_en,
    output wire [31:0] next_pc,
    output wire [31:0] pc_out,
    //INST SRAM
    output wire [31:0] inst_out,
    output wire [9:0] addr_IF,
    output wire chip_select_IRAM,
    
    //TARGET_PC_UNIT
    output wire [31:0] PC_or_rs1,
    output wire [31:0] Target_pc,
    //PC_SELECTING_MUX
    output wire selecting_signal,
    output wire [31:0] selected_PC,
    //PIPELINE_IF_ID
    output wire rst_IF_ID,
    output wire en_IF_ID,
    output wire [31:0] pc_IF_ID,
    output wire [31:0] inst_IF_ID,

//ID_STAGE
    //CONTROL_UNIT
    output wire jump,
    output wire jalr_signal,
    output wire Branch,
    //IMM_GEN
    output wire signed [31:0] imm_out,
    //ID_REGISTER
    output wire [31:0] inst_ID_REG,
    output wire [4:0] rd_WB,
    output wire signed [31:0] rs1_data,
    output wire signed [31:0] rs2_data,
    output wire ID_sig1, 
    output wire ID_sig2,
    
    //BRANCH_UNIT
    output wire Branch_flag,
    //BRANCH_FORWARDING_UNIT
    output wire Branch_forwarding_signal1,
    output wire Branch_forwarding_signal2,
    //BRANCH_FORWARIDNG_MUX
    output wire signed [31:0] Branch_input1,
    output wire signed [31:0] Branch_input2,
    //HAZARD_DETECTION_UNIT
    output wire stall,
    //CONTROL_MUX: None
    //WB_FORWARDING_MUX
    output wire signed [31:0] WB_forwarding_result1,
    output wire signed [31:0] WB_forwarding_result2,
    output wire WB_forwarding_sig_ID1,
    output wire WB_forwarding_sig_ID2,
    //PIPELINE_ID_EX
    output wire rst_ID_EX,
    output wire Reg_write_ID_EX,
    output wire chip_select_ID_EX,
    output wire ALUsrc_ID_EX,
    output wire Data_transfer_inst_signal_ID_EX,
    output wire [3:0] ALUop_ID_EX,
    output wire read_write_ID_EX,
    output wire [31:0] inst_ID_EX, //pipelined from IF_ID
    output wire signed [31:0] imm_ID_EX,
    output wire [31:0] PC_ID_EX,
    output wire signed [31:0] WB_forwarding_result1_ID_EX,
    output wire signed [31:0] WB_forwarding_result2_ID_EX,

//EX_STAGE
    //ALU
    output wire signed [31:0] ALU_result,
    //BYTE_ENABLE_UNIT
    output wire [3:0] ByteEnable,
    //FORWARDING_UNIT
    output wire [1:0] forwarding_sig1,
    output wire [1:0] forwarding_sig2,
    //FORWARDING_MUX
    output wire signed [31:0] forward_result1,
    output wire signed [31:0] forward_result2,
    //ALU_MUX1
    output wire signed [31:0] operand1,
    //ALU_MUX2
    output wire signed [31:0] operand2,
    //PIPELINE_EX_MEM
    output wire [31:0] inst_EX_MEM,
    output wire signed [31:0] ALU_result_EX_MEM,
    output wire Reg_write_EX_MEM,
    output wire Data_transfer_inst_signal_EX_MEM,

//MEM_STAGE
    //SRAM
    output wire [9:0] addr_MEM, //from ALU
    output wire signed [31:0] load_data,

	//PIPELINE_MEM_WB
	output wire Reg_write_MEM_WB,
	output wire [31:0] inst_MEM_WB,
    output wire signed [31:0] load_data_MEM_WB,
    output wire Data_transfer_inst_signal_MEM_WB,
    output wire signed [31:0] ALU_result_MEM_WB,
	
    output wire signed [31:0] WB_output

);

assign rd_WB = inst_MEM_WB[11:7];

wire signed [31:0] rs1_data_ID_EX, rs2_data_ID_EX;

assign addr_MEM = ALU_result[11:2];
assign rs1_data_ID_EX = WB_forwarding_result1_ID_EX;
assign rs2_data_ID_EX = WB_forwarding_result2_ID_EX;

IF_STAGE u0( .clk(clk), .rst_n(rst_n), .pc_reg_en(pc_reg_en), .next_pc(next_pc), .pc_out(pc_out), 
    .inst_out(inst_out),  .addr(addr_IF), .chip_select(chip_select_IRAM), 
    .stall(stall), 
    //pc update
    .jalr(jalr_signal), .rs1(Branch_input1), .imm(imm_out), .PC_or_rs1(PC_or_rs1), .Target_pc(Target_pc), .jump(jump), .Branch(Branch), .Branch_flag(Branch_flag),
    .selecting_signal(selecting_signal), .selected_PC(selected_PC),
    .rst_IF_ID(rst_IF_ID), .en_IF_ID(en_IF_ID), .pc_IF_ID(pc_IF_ID), .inst_IF_ID(inst_IF_ID)
     );

//IF->ID transfer signal: inst from SRAM, PipeLine-pc_IF_ID/ inst_IF_ID
//EX->ID transfer signal: Reg_write, ALU_result
ID_STAGE u1(.clk(clk), .rst_n(rst_n),
    .inst_IF_ID(inst_IF_ID), .jump(jump), .jalr_signal(jalr_signal), .Branch(Branch), 
    .imm_out(imm_out), .inst_ID_REG(inst_ID_REG),
    .inst(inst_out), .write_data(WB_output), .rd_WB(rd_WB), .rs1_data(rs1_data), .rs2_data(rs2_data),
    .inst_MEM_WB(inst_MEM_WB), .Reg_write_MEM_WB(Reg_write_MEM_WB), 
    .ID_sig1(ID_sig1), .ID_sig2(ID_sig2),
    .WB_forwarding_result1(WB_forwarding_result1), .WB_forwarding_result2(WB_forwarding_result2), 
    .WB_forwarding_sig_ID1(WB_forwarding_sig_ID1), .WB_forwarding_sig_ID2(WB_forwarding_sig_ID2),
     //Branch
    .Branch_flag(Branch_flag), .Reg_write_EX_MEM(Reg_write_EX_MEM),
    .inst_EX_MEM(inst_EX_MEM),   
    .ALU_result_EX_MEM(ALU_result_EX_MEM), .Branch_input1(Branch_input1), .Branch_input2(Branch_input2),
    .Branch_forwarding_signal1(Branch_forwarding_signal1), 
    .Branch_forwarding_signal2(Branch_forwarding_signal2),

    //stall
    .stall(stall),
    .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM),
   
    //pipeline
    .rst_ID_EX(rst_ID_EX), .PC(pc_IF_ID), .Reg_write_ID_EX(Reg_write_ID_EX),
    
    .chip_select_ID_EX(chip_select_ID_EX), .ALUsrc_ID_EX(ALUsrc_ID_EX),
    .Data_transfer_inst_signal_ID_EX(Data_transfer_inst_signal_ID_EX),
    .ALUop_ID_EX(ALUop_ID_EX), .read_write_ID_EX(read_write_ID_EX), 
    .inst_ID_EX(inst_ID_EX), .imm_ID_EX(imm_ID_EX),
    .PC_ID_EX(PC_ID_EX),
    .WB_forwarding_result1_ID_EX(WB_forwarding_result1_ID_EX),
    .WB_forwarding_result2_ID_EX(WB_forwarding_result2_ID_EX)
    );

//ID->EX transfer signal: PipeLine- Control Unit Sig/ rs1&rs2_data/ inst
EX_STAGE u2( .clk(clk), .ALUop(ALUop_ID_EX), .ALU_result(ALU_result), .ByteEnable(ByteEnable), 
    //FORWARDING_UNIT
    .Reg_write_from_MEM_WB(Reg_write_MEM_WB), .inst_MEM_WB(inst_MEM_WB), 
    .forwarding_sig1(forwarding_sig1), .forwarding_sig2(forwarding_sig2),

    //FORWARDING_MUX
    .WB_output(WB_output), 
    .forward_result1(forward_result1), .forward_result2(forward_result2),

   .PC(PC_ID_EX), .rs1(rs1_data_ID_EX), .operand1(operand1), 
    .ALUsrc(ALUsrc_ID_EX), .rs2(rs2_data_ID_EX), .imm(imm_ID_EX), .operand2(operand2),
    
    .inst(inst_ID_EX), .Reg_write(Reg_write_ID_EX),
    .Data_transfer_inst_signal(Data_transfer_inst_signal_ID_EX), .inst_EX_MEM(inst_EX_MEM), .ALU_result_EX_MEM(ALU_result_EX_MEM), 
    .Reg_write_EX_MEM(Reg_write_EX_MEM), .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM)
    
    );
  
//EX->MEM transfer signal: ByteEnable, ALUresult(for addr), PipeLine_ID_EX- ChipSelect/ read_write/ rs2 data(for store)
MEM_STAGE u3( .clk(clk), .byte_enable(ByteEnable), .read_write(read_write_ID_EX), .chip_select(chip_select_ID_EX), .addr(addr_MEM), .input_data(forward_result2), .load_data(load_data),
    .Reg_write_EX_MEM(Reg_write_EX_MEM), .inst_EX_MEM(inst_EX_MEM), .ALU_result_EX_MEM(ALU_result_EX_MEM),
    .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM), 
    
    .Reg_write_MEM_WB(Reg_write_MEM_WB), .inst_MEM_WB(inst_MEM_WB), 
    .load_data_MEM_WB(load_data_MEM_WB), .Data_transfer_inst_signal_MEM_WB(Data_transfer_inst_signal_MEM_WB),
    .ALU_result_MEM_WB(ALU_result_MEM_WB)
    );

WB_STAGE u4(
	.Data_transfer_inst_signal(Data_transfer_inst_signal_MEM_WB),
	.load_data(load_data_MEM_WB), .ALU_result(ALU_result_MEM_WB),
	
	.WB_output(WB_output)
);

endmodule
