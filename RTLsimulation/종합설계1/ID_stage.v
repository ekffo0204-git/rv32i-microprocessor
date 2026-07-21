`timescale 1ns / 1ps

module ID_STAGE(
    input wire clk,
    input wire rst_n,

    //CONTROL_UNIT
    input wire [31:0] inst_IF_ID, //from pipeline_IF_ID
    output wire jump,
    output wire jalr_signal,
    output wire Branch,
    //IMM_GEN
    output wire signed [31:0] imm_out,

    output wire ID_sig1, 
    output wire ID_sig2,

    //ID_REGISTER
    output wire [31:0] inst_ID_REG,
    
    input wire [31:0] inst, //from SRAM
    input wire signed [31:0] write_data, //from WB_MUX output
    input wire [4:0] rd_WB,
   
    output wire signed [31:0] rs1_data,
    output wire signed [31:0] rs2_data,

    //WB_FORWARDING_MUX
    input wire [31:0] inst_MEM_WB,
    input wire Reg_write_MEM_WB,

    output wire [31:0] WB_forwarding_result1,
    output wire [31:0] WB_forwarding_result2,
    output wire WB_forwarding_sig_ID1,
    output wire WB_forwarding_sig_ID2,

    //BRANCH_UNIT
    output wire Branch_flag,
    //BRANCH_FORWARDING_UNIT
    input wire Reg_write_EX_MEM,
    input wire [31:0] inst_EX_MEM,
    output wire Branch_forwarding_signal1,
    output wire Branch_forwarding_signal2,

    //BRANCH_FORWARIDNG_MUX
    input wire [31:0] ALU_result_EX_MEM, //from ALU
    output wire [31:0] Branch_input1,
    output wire [31:0] Branch_input2,
    //HAZARD_DETECTION_UNIT
    output wire stall,
    input wire Data_transfer_inst_signal_EX_MEM,

    //PIPELINE_ID_EX
    output wire rst_ID_EX,
    input wire [31:0] PC, //pipelined from IF_ID
    output wire Reg_write_ID_EX,
    output wire chip_select_ID_EX,
    output wire ALUsrc_ID_EX,
    output wire Data_transfer_inst_signal_ID_EX,
    output wire [3:0] ALUop_ID_EX,
    output wire read_write_ID_EX,
    output wire [31:0] inst_ID_EX,
    output wire signed [31:0] imm_ID_EX,
    output wire [31:0] PC_ID_EX,
    output wire signed [31:0] WB_forwarding_result1_ID_EX,
    output wire signed [31:0] WB_forwarding_result2_ID_EX
);

wire Reg_write;
wire chip_select;
wire ALUsrc;
wire Data_transfer_inst_signal;
wire [3:0] ALUop;
wire read_write;

//FORWARDING MUX
wire [4:0] rs1_num_IF_ID;
wire [4:0] rs2_num_IF_ID;
assign rs1_num_IF_ID = inst_IF_ID[19:15];
assign rs2_num_IF_ID = inst_IF_ID[24:20];

//CONTROL MUX
wire Reg_write_out;
wire chip_select_out;
wire ALUsrc_out;
wire Data_transfer_inst_signal_out;
wire [3:0] ALUop_out;
wire read_write_out;

assign rst_ID_EX = ~Branch;

//pipelined inst: control unit, imm gen, pipeline_id_ex
CONTROL_UNIT u0( .inst(inst_IF_ID), .Reg_write(Reg_write), .chip_select(chip_select), .ALUsrc(ALUsrc), .jump(jump), .Data_transfer_inst_signal(Data_transfer_inst_signal),
    .ALUop(ALUop), .read_write(read_write), .jalr_signal(jalr_signal), .Branch(Branch) );

CONTROL_MUX u12( .stall(stall), .Reg_write(Reg_write), .chip_select(chip_select), .ALUsrc(ALUsrc), .Data_transfer_inst_signal(Data_transfer_inst_signal), .ALUop(ALUop), .read_write(read_write),
    .Reg_write_out(Reg_write_out), .chip_select_out(chip_select_out), .ALUsrc_out(ALUsrc_out), .Data_transfer_inst_signal_out(Data_transfer_inst_signal_out), .ALUop_out(ALUop_out), .read_write_out(read_write_out) );

Stall_Inst_Update stall_inst_update(
	.stall(stall),
	.inst_out(inst), .inst_IF_ID(inst_IF_ID),
	
	.inst_ID_REG(inst_ID_REG)
);

ID_reg_Signal_generator ID_reg_Sig_gen (
    .rd_WB(rd_WB), .Reg_write_WB(Reg_write_MEM_WB),
    .inst(inst_ID_REG), .ID_sig1(ID_sig1), .ID_sig2(ID_sig2));

ID_REGISTER u2( .clk(clk), .rst_n(rst_n), .write_data(write_data), .inst(inst_ID_REG),
     .rd_WB(rd_WB), .Reg_write_WB(Reg_write_MEM_WB), .rs1_data(rs1_data), .rs2_data(rs2_data),
     .ID_sig1(ID_sig1), .ID_sig2(ID_sig2));

IMM_GEN u1( .inst(inst_IF_ID), .imm_out(imm_out) );

WB_FORWARDING_MUX u4(  .rs_num_IF_ID(rs1_num_IF_ID), .inst_MEM_WB(inst_MEM_WB), .Reg_write_MEM_WB(Reg_write_MEM_WB), .rs_data(rs1_data), .WB_data(write_data), .WB_forwarding_result(WB_forwarding_result1), .WB_forwarding_sig_ID(WB_forwarding_sig_ID1) );
WB_FORWARDING_MUX u5(  .rs_num_IF_ID(rs2_num_IF_ID), .inst_MEM_WB(inst_MEM_WB), .Reg_write_MEM_WB(Reg_write_MEM_WB), .rs_data(rs2_data), .WB_data(write_data), .WB_forwarding_result(WB_forwarding_result2), .WB_forwarding_sig_ID(WB_forwarding_sig_ID2) );

//Branch
BRANCH_UNIT u6( .rs1_data(Branch_input1), .rs2_data(Branch_input2), .inst_IF_ID(inst_IF_ID), .en_BranchUnit(Branch), .Branch_flag(Branch_flag) );

BRANCH_FORWARDING_UNIT u7( .Reg_write_EX_MEM(Reg_write_EX_MEM), .Reg_write_MEM_WB(Reg_write_MEM_WB),
    .inst_EX_MEM(inst_EX_MEM), .inst_MEM_WB(inst_MEM_WB), .rs_num(rs1_num_IF_ID), .Branch_forwarding_signal(Branch_forwarding_signal1) );
BRANCH_FORWARDING_UNIT u8( .Reg_write_EX_MEM(Reg_write_EX_MEM), .Reg_write_MEM_WB(Reg_write_MEM_WB),
    .inst_EX_MEM(inst_EX_MEM), .inst_MEM_WB(inst_MEM_WB), .rs_num(rs2_num_IF_ID), .Branch_forwarding_signal(Branch_forwarding_signal2) );

BRANCH_FORWARDING_MUX u9( .Branch_forwarding_signal(Branch_forwarding_signal1), .ALU_result_EX_MEM(ALU_result_EX_MEM), .WB_forwarding_result(WB_forwarding_result1), .Branch_input(Branch_input1) );
BRANCH_FORWARDING_MUX u10( .Branch_forwarding_signal(Branch_forwarding_signal2), .ALU_result_EX_MEM(ALU_result_EX_MEM), .WB_forwarding_result(WB_forwarding_result2), .Branch_input(Branch_input2) );

//stall
HAZARD_DETECTION_UNIT u11( .Branch(Branch), .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM),
    .Data_transfer_inst_signal_ID_EX(Data_transfer_inst_signal_ID_EX), .Reg_write_ID_EX(Reg_write_ID_EX), 
    .Reg_write_EX_MEM(Reg_write_EX_MEM), .inst_EX_MEM(inst_EX_MEM), .inst_ID_EX(inst_ID_EX), .inst_IF_ID(inst_IF_ID), .stall(stall));


PIPELINE_ID_EX u3( .clk(clk), .rst_ID_EX(rst_ID_EX), .en_ID_EX(1'b1), .Reg_write(Reg_write_out), .chip_select(chip_select_out), .ALUsrc(ALUsrc_out),
    .Data_transfer_inst_signal(Data_transfer_inst_signal_out), .ALUop(ALUop_out), .read_write(read_write_out), .inst(inst_IF_ID), .imm(imm_out), .PC(PC), .WB_forwarding_result1(WB_forwarding_result1), .WB_forwarding_result2(WB_forwarding_result2),
    .Reg_write_ID_EX(Reg_write_ID_EX), .chip_select_ID_EX(chip_select_ID_EX), .ALUsrc_ID_EX(ALUsrc_ID_EX), .Data_transfer_inst_signal_ID_EX(Data_transfer_inst_signal_ID_EX),
    .ALUop_ID_EX(ALUop_ID_EX), .read_write_ID_EX(read_write_ID_EX), .inst_ID_EX(inst_ID_EX), .imm_ID_EX(imm_ID_EX), .PC_ID_EX(PC_ID_EX), .WB_forwarding_result1_ID_EX(WB_forwarding_result1_ID_EX), .WB_forwarding_result2_ID_EX(WB_forwarding_result2_ID_EX)
);
endmodule

module CONTROL_UNIT (
    input wire [31:0] inst,

    output reg Reg_write,
    output reg chip_select,
    output reg ALUsrc,
    output reg jump,
    output reg Data_transfer_inst_signal,
    output reg [3:0] ALUop,
    output reg read_write,
    output reg jalr_signal,
    output reg Branch
);

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire inst_30;

    assign opcode = inst[6:0];
    assign funct3 = inst[14:12];
    assign inst_30 = inst[30];

    always @(*) begin
        // default setting
        Reg_write = 0;
        chip_select = 0;
        ALUsrc = 0;
        jump = 0;
        Data_transfer_inst_signal = 0;
        read_write = 0;
        jalr_signal = 0;
        Branch = 0;
        ALUop = 4'b1111; // NOP  

        case (opcode)
            7'b0110011: begin // R-type
                Reg_write = 1;
                chip_select = 0;
                ALUsrc = 0;
                jump = 0;
                Data_transfer_inst_signal = 0;
                read_write = 0;
                jalr_signal = 0;
                Branch = 0;
                case (funct3)
                    3'b000: ALUop = (inst_30 == 0) ? 4'b0010 : 4'b0110; // ADD or SUB
                    3'b100: ALUop = 4'b0011; // XOR
                    3'b110: ALUop = 4'b0001; // OR
                    3'b111: ALUop = 4'b0000; // AND
                    3'b001: ALUop = 4'b0100; // SLL
                    3'b101: ALUop = (inst_30 == 0) ? 4'b0101 : 4'b0111; // SRL or SRA
                    3'b010: ALUop = 4'b1000; // SLT
                    3'b011: ALUop = 4'b1001; // SLTU
                endcase
            end
            7'b0010011: begin // I-type
                Reg_write = 1;
                chip_select = 0;
                ALUsrc = 1;
                jump = 0;
                Data_transfer_inst_signal = 0;
                read_write = 0;
                jalr_signal = 0;
                Branch = 0;
                case (funct3)
                    3'b000: ALUop = 4'b0010; // ADDI
                    3'b100: ALUop = 4'b0011; // XORI
                    3'b110: ALUop = 4'b0001; // ORI
                    3'b111: ALUop = 4'b0000; // ANDI
                    3'b001: ALUop = 4'b0100; // SLLI
                    3'b101: ALUop = (inst_30 == 0) ? 4'b0101 : 4'b0111; // SRLI or SRAI
                    3'b010: ALUop = 4'b1000; // SLTI
                    3'b011: ALUop = 4'b1001; // SLTIU
                endcase
            end
            7'b0000011: begin // Load
                Reg_write = 1;
                chip_select = 1;
                ALUsrc = 1;
                Data_transfer_inst_signal = 1;
                ALUop = 4'b0010;
            end
            7'b0100011: begin // Store
                Reg_write = 0;
                chip_select = 1;
                ALUsrc = 1;
                Data_transfer_inst_signal = 1;
                read_write = 1;
                ALUop = 4'b0010;
            end
            7'b1100011: begin // Branch
                Reg_write = 0;
                chip_select = 0;
                ALUsrc = 0;
                Branch = 1;
                ALUop = 4'b1111; // NOP
            end
            7'b1101111: begin // JAL (Jump and Link)
                Reg_write = 1;
                chip_select = 0;
                jump = 1;
                jalr_signal = 0;
                ALUop = 4'b1010; // PC + 4 (return address)
            end
            7'b1100111: begin // JALR (Jump and Link Register)
                Reg_write = 1;
                chip_select = 0;
                jump = 1;
                jalr_signal = 1;
                ALUop = 4'b1010; // PC + 4 (return address)
            end
            7'b0110111: begin // LUI
                Reg_write = 1;
                chip_select = 0;
                ALUsrc = 1;
                ALUop = 4'b1011; // lui
            end
            7'b0010111: begin // AUIPC
                Reg_write = 1;
                chip_select = 0;
                ALUsrc = 1;
                ALUop = 4'b0010; // ADD
            end
        endcase
    end
endmodule

module CONTROL_MUX(
    input wire stall,

    input wire Reg_write,
    input wire chip_select,
    input wire ALUsrc,
    input wire Data_transfer_inst_signal,
    input wire [3:0] ALUop,
    input wire read_write,

    output wire Reg_write_out,
    output wire chip_select_out,
    output wire ALUsrc_out,
    output wire Data_transfer_inst_signal_out,
    output wire [3:0] ALUop_out,
    output wire read_write_out
);

assign Reg_write_out = (stall)? 0 : Reg_write;
assign chip_select_out = (stall)? 0 : chip_select;
assign ALUsrc_out = (stall)? 0 : ALUsrc;
assign Data_transfer_inst_signal_out = (stall)? 0 : Data_transfer_inst_signal;
assign ALUop_out = (stall)? 4'b1111 : ALUop;
assign read_write_out = (stall)? 0 : read_write;

endmodule



module Stall_Inst_Update(
	input wire stall,
	input wire [31:0] inst_out, inst_IF_ID,
	
	output wire [31:0] inst_ID_REG
);

assign inst_ID_REG = (stall)? inst_IF_ID : inst_out;

endmodule

module ID_reg_Signal_generator(
    input wire [4:0] rd_WB,
    input wire Reg_write_WB,
    input wire [31:0] inst,

    output reg ID_sig1, 
    output reg ID_sig2
);

wire [4:0] rs1;
wire [4:0] rs2;
assign rs1 = inst[19:15];
assign rs2 = inst[24:20];

initial begin
ID_sig1 = 0;
ID_sig2 = 0;
end


always @(*) begin
    if ((Reg_write_WB) && (rd_WB != 0) && (rd_WB == rs1))
        ID_sig1 = 1;
    else
        ID_sig1 = 0;

    if ((Reg_write_WB) && (rd_WB != 0) && (rd_WB == rs2))
        ID_sig2 = 1;
    else
        ID_sig2 = 0;
end

endmodule

module ID_REGISTER(
  input wire clk,
  input wire rst_n,

  input wire [31:0] inst,
  input wire signed [31:0] write_data,
  input wire [4:0] rd_WB,
  input wire Reg_write_WB,

  output reg signed [31:0] rs1_data,
  output reg signed [31:0] rs2_data,

  input wire ID_sig1,
  input wire ID_sig2
);

wire [4:0] rs1;
wire [4:0] rs2;
assign rs1 = inst[19:15];
assign rs2 = inst[24:20];

reg signed [31:0] reg_array [0:31];

initial begin
    reg_array[0] = 32'h0; // 초기값 설정
    reg_array[1] = 32'h0;
    reg_array[2] = 32'h0;
    reg_array[3] = 32'h0;
    reg_array[4] = 32'h0;
    reg_array[5] = 32'h0;
    reg_array[6] = 32'h0;
    reg_array[7] = 32'h0;
    reg_array[8] = 32'h0;
    reg_array[9] = 32'h0;
    reg_array[10] = 32'h0;
    reg_array[11] = 32'h0;
    reg_array[12] = 32'h0;
end

always @(posedge clk or negedge rst_n) begin //when Reg_write = 1 => write 먼저 진행 후, 읽어야 함
	if(!rst_n) begin
    
	 reg_array[0] = 0;
	 reg_array[2] = 1000;
	
	 rs1_data <= 0;
	 rs2_data <= 0;
	end
	

   else begin
	  // write-back
    #1
	  if ((Reg_write_WB) && (rd_WB != 0)) begin
			reg_array[rd_WB] <= write_data;
	  end
     
     if (ID_sig1 == 1) begin
        rs1_data <= write_data;
     end else begin
        rs1_data <= reg_array[rs1];
     end

     if (ID_sig2 == 1) begin
        rs2_data <= write_data;
     end else begin
        rs2_data <= reg_array[rs2];		
    end
end
end

endmodule


module IMM_GEN(
    input wire [31:0] inst, //from pipeline_IF_ID
    output wire signed [31:0] imm_out
);

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [4:0] rs2;
    
    wire [11:0] imm_12;     // 12-bit immediate for I-type, Load, Store, Branch
    wire [19:0] imm_20;     // 20-bit immediate for LUI, AUIPC
    wire [4:0] shamt;        // 5-bit shift amount for I-type shift operations

    assign opcode = inst[6:0];
    assign funct3 = inst[14:12];

    // I-type
    wire [11:0] imm_i_type;
    assign imm_i_type = inst[31:20];

    // S-type
    wire [11:0] imm_s_type;
    assign imm_s_type = {inst[31:25], inst[11:7]};

    // B-type
    wire [11:0] imm_b_type;
    assign imm_b_type = {inst[31], inst[7], inst[30:25], inst[11:8]}<<1; //imm 12 | 11 | 10:5 | 4:1

    // J-type
    wire [19:0] imm_j_type;
    assign imm_j_type = {inst[31], inst[19:12], inst[20], inst[30:21]}<<1; //imm 20 | 19:12 | 11 | 10:1

    // LUI, AUIPC
    wire [19:0] imm_u_type;
    assign imm_u_type = inst[31:12];

    // Shift
    wire [4:0] shamt_type;
    assign shamt_type = inst[24:20];

    // Immediate Assignment
    assign imm_12 = (opcode == 7'b0010011) ? imm_i_type :  // I-type
		            (opcode == 7'b1100111) ? imm_i_type :   // JALR
                    (opcode == 7'b0000011) ? imm_i_type :   // Load I-type
                    (opcode == 7'b0100011) ? imm_s_type :   // Store (S-type)
                    (opcode == 7'b1100011) ? imm_b_type :   // Branch (B-type)
                    12'b0;

    assign imm_20 = (opcode == 7'b0110111 || opcode == 7'b0010111) ? imm_u_type : // LUI, AUIPC (U-type)
		     (opcode == 7'b1101111) ? imm_j_type : //JAL
		     20'b0;  

    assign shamt = (opcode == 7'b0010011 && (funct3 == 3'b001 || funct3 == 3'b101)) ? shamt_type : 5'b0;  // I-type shift 

    assign imm_out = ((opcode == 7'b0010011) ||(opcode == 7'b1100111)||(opcode == 7'b0000011)||(opcode == 7'b0100011)||(opcode == 7'b1100011))?{{20{imm_12[11]}},imm_12}:
                     ((opcode == 7'b0010111) || (opcode == 7'b0110111)) ? (imm_20<<12): 
                     ((opcode == 7'b1101111))?{{12{imm_20[19]}},imm_20}: //jal
                     ((opcode == 7'b0010011 && (funct3 == 3'b001 || funct3 == 3'b101))) ? {{27{shamt[4]}},shamt}:
                     0;
endmodule


module WB_FORWARDING_MUX(
    input wire [4:0] rs_num_IF_ID,
    input wire [31:0] inst_MEM_WB,
    input wire Reg_write_MEM_WB,
    input wire signed [31:0] rs_data, //rs data (Do not forward)
    input wire signed [31:0] WB_data, //forwarding data from WB stage
    output wire signed [31:0] WB_forwarding_result,
    output reg WB_forwarding_sig_ID
);
wire [4:0] MEM_WB_rd;
assign MEM_WB_rd = inst_MEM_WB[11:7];

initial begin
    WB_forwarding_sig_ID = 0;
end

always @(*) begin
    if(( Reg_write_MEM_WB && (rs_num_IF_ID == MEM_WB_rd ) && (MEM_WB_rd!=0))) begin
        WB_forwarding_sig_ID = 1;
    end
    else begin
        WB_forwarding_sig_ID = 0;
    end
end
assign WB_forwarding_result = (WB_forwarding_sig_ID) ? WB_data : rs_data;

endmodule

module BRANCH_UNIT (
    input wire [31:0] rs1_data, //ID stage Forwarding MUX output
    input wire [31:0] rs2_data,
    input wire [31:0] inst_IF_ID, //pipelined from IF_ID
    input wire en_BranchUnit, //Branch: enable signal (from Control Unit)
    output reg Branch_flag
);

    wire [2:0] funct3;
    assign funct3 = inst_IF_ID[14:12];

    always @(*) begin
        Branch_flag = 0;  // default (Do not Branch)
        if (en_BranchUnit == 1) begin
        case (funct3)
            3'b000: begin // BEQ (Equal)
                if ($signed(rs1_data) == $signed(rs2_data))
                    Branch_flag = 1;
            end
            3'b001: begin // BNE (Not Equal)
                if ($signed(rs1_data) != $signed(rs2_data))
                    Branch_flag = 1;
            end
            3'b100: begin // BLT (Less Than, Signed)
                if ($signed(rs1_data) < $signed(rs2_data))
                    Branch_flag = 1;
            end
            3'b101: begin // BGE (Greater or Equal, Signed)
                if ($signed(rs1_data) >= $signed(rs2_data))
                    Branch_flag = 1;
            end
            3'b110: begin // BLTU (Less Than, Unsigned)
                if (rs1_data < rs2_data)
                    Branch_flag = 1;
            end
            3'b111: begin // BGEU (Greater or Equal, Unsigned)
                if (rs1_data >= rs2_data)
                    Branch_flag = 1;
            end
            default: begin
                Branch_flag = 0; // 다른 경우 분기하지 않음
            end
        endcase
    end
    end
endmodule


module BRANCH_FORWARDING_UNIT(
    input wire Reg_write_EX_MEM,
    input wire Reg_write_MEM_WB,

    input wire [31:0] inst_EX_MEM,
    input wire [31:0] inst_MEM_WB,
    input wire [4:0] rs_num, //pipelined from IF_ID

    output reg Branch_forwarding_signal
);

wire [4:0] rd_EX_MEM;
wire [4:0] rd_MEM_WB;
assign rd_EX_MEM = inst_EX_MEM[11:7];
assign rd_MEM_WB = inst_MEM_WB[11:7];

initial begin
Branch_forwarding_signal = 0;
end

always@(*) begin
    //default
    Branch_forwarding_signal = 0;
	 
    if ((Reg_write_EX_MEM)&&(rd_EX_MEM==rs_num)&&(rd_EX_MEM!=0)) begin
    Branch_forwarding_signal = 1;
    end

end

endmodule


module BRANCH_FORWARDING_MUX(
    input wire Branch_forwarding_signal, //selecting signal
    input wire signed [31:0] ALU_result_EX_MEM, 
    input wire signed [31:0] WB_forwarding_result, //ID stage의 포워딩 먹스
	 
    output wire [31:0] Branch_input //goes into Branch Unit
);

assign Branch_input = (Branch_forwarding_signal==0)? WB_forwarding_result:
                      (Branch_forwarding_signal==1)? ALU_result_EX_MEM:
                      32'b0;
endmodule

module HAZARD_DETECTION_UNIT(
    input wire Branch,
    input wire Data_transfer_inst_signal_EX_MEM,  // Load in EX/MEM
    input wire Data_transfer_inst_signal_ID_EX,   // Load in ID/EX
    input wire Reg_write_ID_EX,
    input wire Reg_write_EX_MEM,
    input wire [31:0] inst_EX_MEM,  // EX/MEM stage
    input wire [31:0] inst_ID_EX,   // ID/EX stage
    input wire [31:0] inst_IF_ID,   // IF/ID stage
    output reg stall
);

initial begin
stall = 0;
end

    wire [4:0] rs1_IF_ID = inst_IF_ID[19:15];
    wire [4:0] rs2_IF_ID = inst_IF_ID[24:20];
    wire [4:0] rd_num_ID_EX = inst_ID_EX[11:7];
    wire [4:0] rd_num_EX_MEM = inst_EX_MEM[11:7];

    always @(*) begin
        stall = 0;

        // Load-use hazard with instruction in ID/EX
        if ((Data_transfer_inst_signal_ID_EX == 1) && (Reg_write_ID_EX == 1)) begin
            if ((rd_num_ID_EX != 0) && ((rd_num_ID_EX == rs1_IF_ID) || (rd_num_ID_EX == rs2_IF_ID))) begin
                stall = 1;
            end
        end

        // Branch depending on EX result (data hazard with ALU op)
        if ((Branch == 1) && (Reg_write_ID_EX == 1)) begin
            if ((rd_num_ID_EX != 0) && ((rd_num_ID_EX == rs1_IF_ID) || (rd_num_ID_EX == rs2_IF_ID))) begin
                stall = 1;
            end
        end

        // Branch depending on EX/MEM load result
        if ((Branch == 1) && (Data_transfer_inst_signal_EX_MEM == 1) && (Reg_write_EX_MEM == 1)) begin
            if ((rd_num_EX_MEM != 0) && ((rd_num_EX_MEM == rs1_IF_ID) || (rd_num_EX_MEM == rs2_IF_ID))) begin
                stall = 1;
            end
        end
    end

endmodule



module PIPELINE_ID_EX(
    //pipeline control signal
    input wire clk,
    input wire rst_ID_EX,
    input wire en_ID_EX,

    //control unit signal
    input wire Reg_write,
    input wire chip_select,
    input wire ALUsrc,
    input wire Data_transfer_inst_signal,
    input wire [3:0] ALUop,
    input wire read_write,

    input wire [31:0] inst,
    input wire signed [31:0] imm,
    input wire [31:0] PC,

    input wire [31:0] WB_forwarding_result1,
    input wire [31:0] WB_forwarding_result2,

    //control unit signal output 
    output reg Reg_write_ID_EX,
    output reg chip_select_ID_EX,
    output reg ALUsrc_ID_EX,
    output reg Data_transfer_inst_signal_ID_EX,
    output reg [3:0] ALUop_ID_EX,
    output reg read_write_ID_EX,

    output reg [31:0] inst_ID_EX,
    output reg signed [31:0] imm_ID_EX,
    output reg [31:0] PC_ID_EX,

    output reg [31:0] WB_forwarding_result1_ID_EX,
    output reg [31:0] WB_forwarding_result2_ID_EX
);


always @(posedge clk) begin
    if (!rst_ID_EX) begin //when reset signal == 0
        #1
        Reg_write_ID_EX <= 0;
        chip_select_ID_EX <= 0;
        ALUsrc_ID_EX <= 0;
        Data_transfer_inst_signal_ID_EX <= 0;
        ALUop_ID_EX <= 4'b1111;
        read_write_ID_EX <= 0;

        inst_ID_EX <= 0;
        imm_ID_EX <= 0;
        PC_ID_EX <= 0;

        WB_forwarding_result1_ID_EX <= 0;
        WB_forwarding_result2_ID_EX <= 0;
    end

    else if (en_ID_EX) begin //when reset signal == 1
        #1 
        Reg_write_ID_EX <= Reg_write;
        chip_select_ID_EX <= chip_select;
        ALUsrc_ID_EX <= ALUsrc;
        Data_transfer_inst_signal_ID_EX <= Data_transfer_inst_signal;
        ALUop_ID_EX <= ALUop;
        read_write_ID_EX <= read_write;

        inst_ID_EX<=inst;
        imm_ID_EX <= imm;
        PC_ID_EX <= PC;

        WB_forwarding_result1_ID_EX <= WB_forwarding_result1;
        WB_forwarding_result2_ID_EX <= WB_forwarding_result2;
    end
end
endmodule