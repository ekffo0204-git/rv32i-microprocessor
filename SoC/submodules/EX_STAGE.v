module EX_STAGE(
	 input  wire        clk,
    input  wire [3:0]  ALUop,
   
	 
    input  wire [31:0] inst,
    input  wire        Reg_write,
    input  wire        Data_transfer_inst_signal,
	 
	 //FORWARDING_UNIT
    input wire Reg_write_from_MEM_WB,
    input wire [31:0] inst_MEM_WB,
	 
    output wire [1:0] forwarding_sig1,
    output wire [1:0] forwarding_sig2,
	 
	 //FORWARDING MUX
	 input wire signed [31:0] WB_forwarding_result1_ID_EX,
    input wire signed[31:0] WB_forwarding_result2_ID_EX,
	 
	 
    input wire signed [31:0] WB_output, //from WB_MUX in WB stage
	 
	 output wire signed[31:0] forward_result1,
    output wire signed[31:0] forward_result2,

    output wire signed [31:0] ALU_result,  // From ALU
	 
	 //ALU_MUX1
    input wire [31:0] PC,
    output wire [31:0] operand1,

	 
	 //ALU_MUX2
    input wire ALUsrc, //selecting signal
    input wire signed[31:0] imm, 
    output wire signed [31:0] operand2,
	 
	 //Byte Enable
	 output wire [3:0] ByteEnable,
	 
	 input wire        rden_ID_EX,
	 input wire 		 wren_ID_EX,
	 
	 output wire        rden_EX_MEM,
	 output wire 		  wren_EX_MEM,
	 output wire [3:0]  ByteEnable_EX_MEM,
    output wire [31:0] inst_EX_MEM,
    output wire signed [31:0] ALU_result_EX_MEM,
    output wire        Reg_write_EX_MEM,
    output wire        Data_transfer_inst_signal_EX_MEM

);


ALU alu (.ALUop(ALUop), .op1(operand1), .op2(operand2), .ALU_result(ALU_result));

FORWARDING_UNIT fu(
    .Reg_write_from_EX_MEM(Reg_write_EX_MEM), 
    .Reg_write_from_MEM_WB(Reg_write_from_MEM_WB),

    .inst_ID_EX(inst), .inst_EX_MEM(inst_EX_MEM), .inst_MEM_WB(inst_MEM_WB),

    .forwarding_sig1(forwarding_sig1), .forwarding_sig2(forwarding_sig2)
);

FORWARDING_MUX f_mux1(.forwarding_sig(forwarding_sig1),  
    .rs_data(WB_forwarding_result1_ID_EX),  //Do not forward
    .WB_output(WB_output),
    .ALU_result_EX_MEM(ALU_result_EX_MEM), 
    .forward_result(forward_result1)
);


FORWARDING_MUX f_mux2(.forwarding_sig(forwarding_sig2),  
    .rs_data(WB_forwarding_result2_ID_EX),  //Do not forward
    .WB_output(WB_output),
    .ALU_result_EX_MEM(ALU_result_EX_MEM), //from WB_MUX in MEM stage
    .forward_result(forward_result2)
);

ALU_MUX1 alu_mux1(.inst(inst), .PC(PC), .rs1(forward_result1), .operand1(operand1));

ALU_MUX2 alu_mux2 (.ALUsrc(ALUsrc), .rs2(forward_result2), .imm(imm), .operand2(operand2));

BYTE_ENABLE_UNIT BE(.inst(inst), .addr(ALU_result), .Data_transfer_inst_signal(Data_transfer_inst_signal), 
					.ByteEnable(ByteEnable)
);


PIPELINE_EX_MEM ex_mem_reg (
    .clk(clk),
    .inst(inst),
    .ALU_result(ALU_result),
    .Reg_write(Reg_write),
    .Data_transfer_inst_signal(Data_transfer_inst_signal),
	 
	 .ByteEnable(ByteEnable),
	 .rden_ID_EX(rden_ID_EX),
	 .wren_ID_EX(wren_ID_EX),
	 
	 .rden_EX_MEM(rden_EX_MEM),
	 .wren_EX_MEM(wren_EX_MEM),
	 .ByteEnable_EX_MEM(ByteEnable_EX_MEM),
	 
    .inst_EX_MEM(inst_EX_MEM),
    .ALU_result_EX_MEM(ALU_result_EX_MEM),
    .Reg_write_EX_MEM(Reg_write_EX_MEM),
    .Data_transfer_inst_signal_EX_MEM(Data_transfer_inst_signal_EX_MEM)
);

endmodule

module ALU (
    input wire [3:0] ALUop,
    input wire signed [31:0] op1,  //operand
    input wire signed [31:0] op2,

    output wire signed [31:0] ALU_result
);

wire [31:0] sum, sub, out_and, out_or, out_xor, shift_left, shift_right_logical, shift_right_arith, set_slt, set_sltu, return_addr, lui_result;

assign sum = op1 + op2;  // ADD, AUIPC
assign sub = op1 - op2; // SUB
assign out_and = op1 & op2;       // AND
assign out_or = op1 | op2;        // OR
assign out_xor = op1 ^ op2;       // XOR
assign shift_left = op1 << op2[4:0];  // SLL (Shift Left Logical)
assign shift_right_logical = op1 >> op2[4:0];  // SRL (Shift Right Logical)
assign shift_right_arith = $signed(op1) >>> op2[4:0]; // SRA (Shift Right Arithmetic)
assign set_slt = ($signed(op1) < $signed(op2)) ? 32'b1 : 32'b0; // Set Less Than (signed)
assign set_sltu = (op1 < op2) ? 32'b1 : 32'b0; // Set Less Than Unsigned (unsigned)
assign return_addr = op1 + 4; //jump return address == pc + 4
assign lui_result = op2;


assign ALU_result = (ALUop == 4'b1111) ? 32'bz :       // NOP (high-impedance)
                (ALUop == 4'b0000) ? out_and :     // AND
                (ALUop == 4'b0001) ? out_or :      // OR
                (ALUop == 4'b0010) ? sum :         // ADD or AUIPC
                (ALUop == 4'b0011) ? out_xor :     // XOR
                (ALUop == 4'b0110) ? sub :         // SUB
                (ALUop == 4'b0100) ? shift_left :  // SLL (Shift Left Logical)
                (ALUop == 4'b0101) ? shift_right_logical : // SRL (Shift Right Logical)
                (ALUop == 4'b0111) ? shift_right_arith :   // SRA (Shift Right Arithmetic)
                (ALUop == 4'b1000) ? set_slt :     // SLT (Set Less Than, signed)
                (ALUop == 4'b1001) ? set_sltu :    // SLTU (Set Less Than, unsigned)
                (ALUop == 4'b1010) ? return_addr : //jump
                (ALUop == 4'b1011) ? lui_result : //lui
                32'b0;                             // default
endmodule



module FORWARDING_UNIT(
    input wire Reg_write_from_EX_MEM, //MEM STAGE write back
    input wire Reg_write_from_MEM_WB,

    input wire [31:0] inst_ID_EX,
    input wire [31:0] inst_EX_MEM,
    input wire [31:0] inst_MEM_WB,

    output reg [1:0] forwarding_sig1,
    output reg [1:0] forwarding_sig2
);

wire [4:0] rs1_num_ID_EX;
wire [4:0] rs2_num_ID_EX;
wire [4:0] rd_EX_MEM;
wire [4:0] rd_MEM_WB;

assign rs1_num_ID_EX = inst_ID_EX[19:15];
assign rs2_num_ID_EX = inst_ID_EX[24:20];
assign rd_EX_MEM = inst_EX_MEM[11:7];
assign rd_MEM_WB = inst_MEM_WB[11:7];


always @(*) begin
    //MEM stage forwarding
    if ( (Reg_write_from_EX_MEM)&&(rs1_num_ID_EX==rd_EX_MEM)&&(rd_EX_MEM!=0) ) begin
    forwarding_sig1 = 2'b01;
    end
    //WB stage forwarding
    else if ((Reg_write_from_MEM_WB)&&(rs1_num_ID_EX==rd_MEM_WB)&&(rd_MEM_WB!=0)) begin
    forwarding_sig1 = 2'b10;
    end
    //None
    else begin
    forwarding_sig1= 2'b00;
    end
end

always @(*) begin
    //MEM stage forwarding
    if ( (Reg_write_from_EX_MEM==1)&&(rs2_num_ID_EX==rd_EX_MEM)&&(rd_EX_MEM!=0) ) begin
    forwarding_sig2 = 2'b01;
    end
    //WB stage forwarding
    else if ((Reg_write_from_MEM_WB==1)&&(rs2_num_ID_EX==rd_MEM_WB)&&(rd_MEM_WB!=0)) begin
    forwarding_sig2 = 2'b10;
    end
    //None
    else begin
    forwarding_sig2= 2'b00;
    end
end


endmodule



module FORWARDING_MUX( //이거 수정 ver임
    input wire [1:0] forwarding_sig,   // selecting signal
    input wire signed [31:0] rs_data,  //Do not forward
    input wire signed [31:0] WB_output,  //pipelined from MEM_WB
    input wire signed [31:0] ALU_result_EX_MEM, //from WB_MUX in MEM stage
    output wire signed [31:0] forward_result
);

assign forward_result = (forwarding_sig==2'b01)? ALU_result_EX_MEM: //MEM stage forwarding 
                        (forwarding_sig==2'b10)? WB_output: 
                        //MEM 에 있던 MUX를 WB stage로 이동시킨 거
                        (forwarding_sig==2'b00)? rs_data : 32'hFFFFFFF; //None
endmodule


module ALU_MUX1(
input wire [31:0] inst, //opcode = selecting signal
input wire [31:0] PC,
input wire signed [31:0] rs1,

output wire signed [31:0] operand1
);

wire [6:0] opcode;
assign opcode = inst[6:0];

assign operand1 = (opcode == 7'b0010111 || opcode == 7'b1101111 || opcode == 7'b1100111)? PC : rs1; //AUIPC or JUMP

endmodule


module ALU_MUX2(
input wire ALUsrc, //selecting signal
input wire signed [31:0] rs2,
input wire signed [31:0] imm, //immgen output

output wire signed [31:0] operand2
);

assign operand2 = (ALUsrc==1) ? imm: rs2;

endmodule




module BYTE_ENABLE_UNIT(
    input wire [31:0] inst,
    input wire [31:0] addr, // from ALU
    input wire Data_transfer_inst_signal, // enable signal

    output reg [3:0] ByteEnable
);

wire [2:0] funct3;
wire [1:0] offset;

assign funct3 = inst[14:12];
assign offset = addr[1:0];

always @(*) begin
    ByteEnable = 4'b0000;  //default

    if (Data_transfer_inst_signal) begin
        case(funct3)
            3'b000: begin // byte
                case(offset)
                    2'b00: ByteEnable = 4'b0001;
                    2'b01: ByteEnable = 4'b0010;
                    2'b10: ByteEnable = 4'b0100;
                    2'b11: ByteEnable = 4'b1000;
                    default: ByteEnable = 4'bxxxx; // invalid
                endcase
            end
            3'b001: begin // half word
                case(offset)
                    2'b00: ByteEnable = 4'b0011; // 하위 half word
                    2'b10: ByteEnable = 4'b1100; // 상위 half word
                    default: ByteEnable = 4'bxxxx; // invalid
                endcase
            end
            3'b010: begin // word
                ByteEnable = 4'b1111;
            end
            3'b100: begin // byte unsigned
                case(offset)
                    2'b00: ByteEnable = 4'b0001;
                    2'b01: ByteEnable = 4'b0010;
                    2'b10: ByteEnable = 4'b0100;
                    2'b11: ByteEnable = 4'b1000;
                    default: ByteEnable = 4'bxxxx; // invalid
                endcase
            end
            3'b101: begin // half word unsigned
                case(offset)
                    2'b00: ByteEnable = 4'b0011; // 하위 half word
                    2'b10: ByteEnable = 4'b1100; // 상위 half word
                    default: ByteEnable = 4'bxxxx; // invalid
                endcase
            end
            default: ByteEnable = 4'bxxxx; // invalid funct3
        endcase
    end
end
endmodule

module PIPELINE_EX_MEM(
    input wire clk,
    input wire [31:0] inst,
    input wire signed [31:0] ALU_result,
    //Control Unit Signal
    input wire Reg_write,
    input wire Data_transfer_inst_signal,
	 
	 input wire [3:0] ByteEnable,
	 input wire rden_ID_EX,
	 input wire wren_ID_EX,
	 
	 output reg        rden_EX_MEM,
	 output reg        wren_EX_MEM,
	 output reg [3:0]  ByteEnable_EX_MEM,
    
    output reg [31:0] inst_EX_MEM,
    output reg signed [31:0] ALU_result_EX_MEM,
    output reg Reg_write_EX_MEM, 
    output reg Data_transfer_inst_signal_EX_MEM //Do not transfer?
);

wire rst_EX_MEM;
wire en_EX_MEM;

assign rst_EX_MEM = 1;
assign en_EX_MEM = 1;

 always @(posedge clk or negedge rst_EX_MEM) begin
		if (!rst_EX_MEM) begin
        ALU_result_EX_MEM <=0; 
        Reg_write_EX_MEM <=0;
        inst_EX_MEM <=0;
        Data_transfer_inst_signal_EX_MEM <=0;
		  
		  rden_EX_MEM <=0;
	     wren_EX_MEM <=0;
	     ByteEnable_EX_MEM<=0;
		  
        end

        else if (en_EX_MEM) begin
        ALU_result_EX_MEM <= ALU_result;
        Reg_write_EX_MEM <= Reg_write;
        inst_EX_MEM <= inst;
        Data_transfer_inst_signal_EX_MEM <= Data_transfer_inst_signal;
		  
		  rden_EX_MEM <=rden_ID_EX;
	     wren_EX_MEM <=wren_ID_EX;
	     ByteEnable_EX_MEM<=ByteEnable;
		end
end

endmodule
