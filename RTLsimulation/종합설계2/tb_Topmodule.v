`timescale 1ns / 1ps

module tb_TOP_MODULE;

// IF_STAGE
    reg clk;
    wire pc_reg_en;
    reg pc_rst;
    wire [31:0] next_pc;
    wire [31:0] pc_out;
    // INST SRAM
    wire chip_select_IRAM;
    wire [9:0] addr_IF;
    wire [31:0] inst_out;
    // ADDER
    wire [31:0] pc_plus_4;
    //TARGET_PC_UNIT
    wire [31:0] PC_or_rs1;
    wire [31:0] Target_pc;
    //PC_SELECTING_MUX
    wire selecting_signal;
    wire [31:0] selected_PC;
    // PIPELINE_IF_ID
    wire rst_IF_ID;
    wire en_IF_ID;
    wire [31:0] pc_IF_ID;
    wire [31:0] inst_IF_ID;

// ID_STAGE
    // CONTROL_UNIT
    wire jump;
    wire jalr_signal;
    wire Branch;
    // IMM_GEN
    wire signed [31:0] imm_out;
    // ID_REGISTER
    wire ID_REG_en;
    wire [4:0] rd_WB;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    //BRANCH_UNIT
    wire Branch_flag;
    //BRANCH_FORWARDING_UNIT
    wire [1:0] Branch_forwarding_signal1;
    wire [1:0] Branch_forwarding_signal2;
    //BRANCH_FORWARIDNG_MUX
    wire [31:0] Branch_input1;
    wire [31:0] Branch_input2;
    //HAZARD_DETECTION_UNIT
    wire stall;
    //CONTROL_MUX: None
    //WB_FORWARDING_MUX
    wire [31:0] WB_forwarding_result1;
    wire [31:0] WB_forwarding_result2;
    wire WB_forwarding_sig_ID1;
    wire WB_forwarding_sig_ID2;
    // PIPELINE_ID_EX
    wire rst_ID_EX;
    reg en_ID_EX;
    wire Reg_write_ID_EX;
    wire chip_select_ID_EX;
    wire ALUsrc_ID_EX;
    wire Data_transfer_inst_signal_ID_EX;
    wire [3:0] ALUop_ID_EX;
    wire read_write_ID_EX;
    wire [31:0] inst_ID_EX;
    wire signed [31:0] imm_ID_EX;
    wire [31:0] PC_ID_EX;
    wire [31:0] rs1_data_ID_EX;
    wire [31:0] rs2_data_ID_EX;
    wire [31:0] WB_forwarding_result1_ID_EX;
    wire [31:0] WB_forwarding_result2_ID_EX;

// EX_STAGE
    //ALU
    wire [31:0] ALU_result; 
    //BYTE_ENABLE_UNIT
    wire [3:0] ByteEnable;
    //FORWARDING_UNIT
    wire [1:0] forwarding_sig1;
    wire [1:0] forwarding_sig2;
    //FORWARDING_MUX
    wire [31:0] forward_result1;
    wire [31:0] forward_result2;
    //ALU_MUX1
    wire[31:0] operand1;
    //ALU_MUX2
    wire [31:0] operand2;
    //PIPELINE_EX_MEM
    wire [31:0] inst_EX_MEM;
    wire [31:0] ALU_result_EX_MEM; 
    wire Reg_write_EX_MEM; 
    wire Data_transfer_inst_signal_EX_MEM;

//MEM_STAGE
    //SRAM_DATA
    wire [9:0] addr_MEM;
    wire [31:0] load_data;
    //WB_MUX
    wire [31:0] WB_output;
	//PIPELINE_MEM_WB
	wire Reg_write_MEM_WB;
	wire [31:0] inst_MEM_WB;
 	wire [31:0] load_data_MEM_WB;
    wire [31:0] WB_output_MEM_WB;


TOP_MODULE uut(
    //IF_STAGE
        .clk(clk),
        .pc_reg_en(pc_reg_en),
        .pc_rst(pc_rst),
        .next_pc(next_pc),
        .pc_out(pc_out),
        .chip_select_IRAM(chip_select_IRAM),
        .addr_IF(addr_IF),
        .inst_out(inst_out),
        .pc_plus_4(pc_plus_4),
        .rst_IF_ID(rst_IF_ID),
        .en_IF_ID(en_IF_ID),
        .pc_IF_ID(pc_IF_ID),
        .inst_IF_ID(inst_IF_ID),
        .PC_or_rs1(PC_or_rs1),
        .Target_pc(Target_pc),
        .selecting_signal(selecting_signal),
        .selected_PC(selected_PC),
    //ID_STAGE
        .jump(jump),
        .jalr_signal(jalr_signal),
        .Branch(Branch),
        .imm_out(imm_out),
        .ID_REG_en(ID_REG_en),
        .rd_WB(rd_WB),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .rst_ID_EX(rst_ID_EX),
        .en_ID_EX(en_ID_EX),
        .Reg_write_ID_EX(Reg_write_ID_EX),
        .chip_select_ID_EX(chip_select_ID_EX),
        .ALUsrc_ID_EX(ALUsrc_ID_EX),
        .Data_transfer_inst_signal_ID_EX(Data_transfer_inst_signal_ID_EX),
        .ALUop_ID_EX(ALUop_ID_EX),
        .read_write_ID_EX(read_write_ID_EX),
        .inst_ID_EX(inst_ID_EX),
        .imm_ID_EX(imm_ID_EX),
        .PC_ID_EX(PC_ID_EX),
        .rs1_data_ID_EX(rs1_data_ID_EX),
        .rs2_data_ID_EX(rs2_data_ID_EX),
        .WB_forwarding_result1_ID_EX(WB_forwarding_result1_ID_EX),
        .WB_forwarding_result2_ID_EX(WB_forwarding_result2_ID_EX),
        .stall(stall),
        //WB_MUX
        .WB_forwarding_result1(WB_forwarding_result1),
        .WB_forwarding_result2(WB_forwarding_result2),
        .WB_forwarding_sig_ID1(WB_forwarding_sig_ID1),
        .WB_forwarding_sig_ID2(WB_forwarding_sig_ID2),
        //BRANCH
        .Branch_flag(Branch_flag),
        .Branch_forwarding_signal1(Branch_forwarding_signal1),
        .Branch_forwarding_signal2(Branch_forwarding_signal2),
        .Branch_input1(Branch_input1),
        .Branch_input2(Branch_input2),
    //EX_STAGE
        .ALU_result(ALU_result),
        .ByteEnable(ByteEnable),
        .operand1(operand1),
        .operand2(operand2),
        .inst_EX_MEM(inst_EX_MEM),
        .ALU_result_EX_MEM(ALU_result_EX_MEM),
        .Reg_write_EX_MEM(Reg_write_EX_MEM),
        .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM),
        //FORWARDING
        .forwarding_sig1(forwarding_sig1),
        .forwarding_sig2(forwarding_sig2),
        .forward_result1(forward_result1),
        .forward_result2(forward_result2),
    //MEM_STAGE
        .addr_MEM(addr_MEM),
        .load_data(load_data),
	    .Reg_write_MEM_WB(Reg_write_MEM_WB),
	    .inst_MEM_WB(inst_MEM_WB),
 	    .load_data_MEM_WB(load_data_MEM_WB),
        .WB_output(WB_output),
        .WB_output_MEM_WB(WB_output_MEM_WB)
    );

// Clock generation
    always #5 clk = ~clk;  // Clock period = 10ns
    integer i;
    integer j;

    initial begin
        // Initialize inputs
        clk = 0;
        pc_rst = 1;
        en_ID_EX = 1;

        // Add your test vectors here
        // Example test sequence
        #1 pc_rst = 0; // Reset 활성화 (PC를 0으로 초기화)
        #1 pc_rst = 1; // Reset 비활성화 (정상 동작 시작)

        
        #3;
        for (i = 0; i <2000; i = i + 10) begin
            $display("time : %d - Status of Register...", i+5);
            for (j = 0; j < 32; j = j + 1) begin
            $display("reg_array[%0d] = %d", j, uut.u1.u2.reg_array[j]); //ID register
            end

            $display("time : %d - Status of Data Memory...", i+5);
            for (j = 0; j < 30; j = j + 1) begin
            $display("Data_array[%0d] = %h", j, uut.u3.u0.mem[j]); //data memory
            end
            #10;
        end
        $finish; // Finish after some time

    end

endmodule