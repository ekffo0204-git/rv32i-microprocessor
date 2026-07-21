module IF_STAGE(
	 // PC_REG
    input wire clk,
    input wire rst_n,
	 
	 output wire [31:0] pc_out,
	 
	 //ADDER
    input wire stall,
	 output wire [31:0] next_pc,
	
    input wire [31:0] inst_out,
    
	 //TARGET_PC_UNIT
    input wire jalr,
    input wire signed [31:0] rs1,
    input wire signed [31:0] imm,
	 
    output wire signed [31:0] PC_or_rs1,
    output wire [31:0] Target_pc,
	 
	 //PC_SELECTING_MUX
    input wire jump, //from Control Unit in ID stage
    input wire Branch,
    input wire Branch_flag, //from Branch Unit in ID stage
	 
    output wire selecting_signal,
    output wire [31:0] selected_PC,
	 
	 //PIPELINE_IF_ID
	 output wire [31:0] pc_IF_ID,
	 output wire [31:0] inst_IF_ID
	 

);

//wire [31:0] next_pc;

//stall
wire pc_reg_en = ~stall;
wire en_IF_ID = ~stall;

wire rst_IF_ID;
assign rst_IF_ID = !selecting_signal; //reset when selecting_signal == 1

PC_REG u0( .clk(clk), .pc_rst(rst_n), .pc_reg_en(pc_reg_en), .next_pc(next_pc), .pc_out(pc_out));

ADDER u1( .stall(stall), .selected_PC(selected_PC), .next_pc(next_pc) );

//PC update
TARGET_PC_UNIT u4( .jalr(jalr), .PC(pc_IF_ID), .rs1(rs1), .imm(imm), .PC_or_rs1(PC_or_rs1), .Target_pc(Target_pc) );
PC_SELECTING_MUX u5(.next_pc(pc_out),  .Target_pc(Target_pc), 
					.jump(jump), .Branch(Branch), .Branch_flag(Branch_flag), //from Branch Unit in ID stage
					.stall(stall),
					.selecting_signal(selecting_signal), .selected_PC(selected_PC));
			
PIPELINE_IF_ID u_p0(.clk(clk), .pc(selected_PC), .inst(inst_out), .rst_IF_ID(rst_IF_ID), .en_IF_ID(en_IF_ID),
			.pc_IF_ID(pc_IF_ID), .inst_IF_ID(inst_IF_ID));


endmodule



module PC_REG(
    input wire clk,
    input wire pc_rst, 
    input wire pc_reg_en,
    input wire [31:0] next_pc,  // 다음 PC 값

    output reg [31:0] pc_out    // 현재 PC 값
);

always @(posedge clk or negedge pc_rst) begin
    if (!pc_rst) begin
        pc_out <= 0;
		  
    end 
	 
	 else if (pc_reg_en) begin
        pc_out <= next_pc ;
    end
end


endmodule


module ADDER(
    input wire stall,
    input wire [31:0] selected_PC,

    output wire [31:0] next_pc
);

assign next_pc = (stall)? selected_PC: selected_PC + 4;

endmodule


module TARGET_PC_UNIT( //for jump instruction
    input wire jalr, //selecting signal from Control Unit
    input wire signed [31:0] PC, //pipelined from IF_ID
    input wire signed [31:0] rs1, //from ID stage
    input wire signed [31:0] imm,
    
    output wire signed [31:0] PC_or_rs1,
    output wire [31:0] Target_pc

);

assign PC_or_rs1 = (jalr)? rs1 : PC;
assign Target_pc = PC_or_rs1 + imm;

endmodule


module PC_SELECTING_MUX(
    input wire [31:0] next_pc, //from PC_REGISTER pc_out (현재 PC + 4)
    input wire [31:0] Target_pc, //from TARGET_PC_UNIT
    input wire jump, //from Control Unit in ID stage
    input wire Branch,
    input wire Branch_flag, //from Branch Unit in ID stage
	 input wire stall,

    output wire selecting_signal,
    output wire [31:0] selected_PC
);


assign selecting_signal = (jump | (Branch & Branch_flag)) & (!stall);
assign selected_PC = (stall)                ? (next_pc - 4) :  // stall 걸리면 현재 PC 유지
                     (selecting_signal)     ? Target_pc    :  // jump or branch 성공
                                               next_pc;       // 일반적인 경우
endmodule



/*
module PC_SELECTING_MUX(
    input wire [31:0] next_pc, //from PC_REGISTER pc_out (현재 PC + 4)
    input wire [31:0] Target_pc, //from TARGET_PC_UNIT
    input wire jump, //from Control Unit in ID stage
    input wire Branch,
    input wire Branch_flag, //from Branch Unit in ID stage
	 input wire stall,

    output wire selecting_signal,
    output wire [31:0] selected_PC
);


assign selecting_signal = (jump | (Branch & Branch_flag)) & (!stall);

assign selected_PC = (stall)                ? (next_pc - 4) :  // stall 걸리면 현재 PC 유지
                     (selecting_signal)     ? Target_pc    :  // jump or branch 성공
                                               next_pc;       // 일반적인 경우
endmodule

*/


module PIPELINE_IF_ID(
    input wire clk,
	 
    input wire [31:0] pc, //selected_PC from PC_SELECTING_MUX
    input wire [31:0] inst, //from inst_mem
    input wire rst_IF_ID,
    input wire en_IF_ID,

    output reg [31:0] pc_IF_ID,
    output reg [31:0] inst_IF_ID
);

reg [31:0] pc_delayed_IF_ID; // To store the delayed PC

//PC: 2 cycle output
always @(posedge clk) begin
    if(en_IF_ID) begin
        if(!rst_IF_ID) begin // when reset == 0
            inst_IF_ID <= 0;   // Clear outputs
            pc_IF_ID <= 0;
            pc_delayed_IF_ID <= pc; 
        end
        else begin
            inst_IF_ID <= inst;
            pc_delayed_IF_ID <= pc;       // Delay PC update
            pc_IF_ID <= pc_delayed_IF_ID; // Update pc_IF_ID one cycle later
        end
    end
end

endmodule

