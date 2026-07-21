`timescale 1ns / 1ps

module IF_STAGE(
    //PC_REG
    input wire clk,
    output wire pc_reg_en,
    input wire pc_rst,
    output wire [31:0] next_pc,
    output wire [31:0] pc_out,

    //SRAM
    output wire [31:0] inst_out,
    output wire [9:0] addr,
    output wire chip_select,

    //ADDER
    input wire stall,
    output wire [31:0] pc_plus_4,

    //TARGET_PC_UNIT
    input wire jalr,
    input wire [31:0] rs1,
    input wire signed [31:0] imm,
    output wire [31:0] PC_or_rs1,
    output wire [31:0] Target_pc,

    //PC_SELECTING_MUX
    input wire jump, //from Control Unit in ID stage
    input wire Branch,
    input wire Branch_flag, //from Branch Unit in ID stage
    output wire selecting_signal,
    output wire [31:0] selected_PC,

    //PIPELINE_IF_ID
    output wire rst_IF_ID,
    output wire en_IF_ID,
    output wire [31:0] pc_IF_ID,
    output wire [31:0] inst_IF_ID
);
//Instruction Memory
wire [31:0] input_data;
wire [3:0] byte_enable;
wire read_write;
assign byte_enable = 4'bxxxx;
assign read_write = 0; //read
assign input_data = 32'bxxxx;

//PC update
//assign selected_pc = pc_out; //No MUX (selected pc == MUX result)
assign addr = selected_PC >> 2; //Do not use low 2bit
assign next_pc = pc_plus_4;
assign rst_IF_ID = !selecting_signal; //reset when selecting_signal == 1

//stall
assign chip_select = ~stall;
assign en_IF_ID = ~stall;
assign pc_reg_en = ~stall;


PC_REG u0( .clk(clk), .next_pc(next_pc), .pc_reg_en(pc_reg_en), .pc_rst(pc_rst), .pc_out(pc_out) ); 
SRAM u1( .clk(clk), .byte_enable(byte_enable), .read_write(read_write), .chip_select(chip_select), .addr(addr), .input_data(input_data), .output_data(inst_out));
ADDER u2( .stall(stall), .selected_pc(selected_PC), .pc_plus_4(pc_plus_4) ); 
//PC update
TARGET_PC_UNIT u4( .jalr(jalr), .PC(pc_IF_ID), .rs1(rs1), .imm(imm), .PC_or_rs1(PC_or_rs1), .Target_pc(Target_pc) );
PC_SELECTING_MUX u5( .next_pc(pc_out), .Target_pc(Target_pc), .jump(jump), .Branch(Branch), .Branch_flag(Branch_flag), .selecting_signal(selecting_signal), .selected_PC(selected_PC) );

PIPELINE_IF_ID u3( .clk(clk), .pc(selected_PC), .inst(inst_out), .rst_IF_ID(rst_IF_ID), .en_IF_ID(en_IF_ID), .pc_IF_ID(pc_IF_ID), .inst_IF_ID(inst_IF_ID) );

endmodule


module PC_REG(
    input wire clk,
    input wire pc_reg_en,
    input wire pc_rst,
    input wire [31:0] next_pc, //pc input for PC_REG
    
    output reg [31:0] pc_out //pc output from PC_REG == current pc
);

//assign pc_reg_en = 1;

always @(posedge clk or negedge pc_rst) begin
    if(!pc_rst) begin //when pc_rst == 0 (first take)
        #1
        pc_out <= 32'h00000068; //reset pc_out to 0
    end
    else if(pc_reg_en) begin //when pc_rst == 1
        #1 pc_out <= next_pc; //update pc with delay
    end
end
endmodule


module ADDER(
    input wire stall,
    input wire [31:0] selected_pc,
    output wire [31:0] pc_plus_4
);
assign pc_plus_4 = (stall)? selected_pc : selected_pc + 4;
endmodule

module TARGET_PC_UNIT( //for jump instruction
    input wire jalr, //selecting signal from Control Unit
    input wire [31:0] PC, //pipelined from IF_ID
    input wire [31:0] rs1, //from ID stage
    input wire signed [31:0] imm,
    
    output wire [31:0] PC_or_rs1,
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

    output reg selecting_signal,
    output wire [31:0] selected_PC
);

initial begin
selecting_signal = 0;
end

always @(*) begin
selecting_signal = jump | ( Branch & Branch_flag ); //when Jump or Branch
end
assign selected_PC = (selecting_signal)? Target_pc : next_pc;
endmodule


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
            #1
            inst_IF_ID <= 0;   // Clear outputs
            pc_IF_ID <= 0;
            pc_delayed_IF_ID <= pc; 
        end
        else begin
            #1
            inst_IF_ID <= inst;
            pc_delayed_IF_ID <= pc;       // Delay PC update
            pc_IF_ID <= pc_delayed_IF_ID; // Update pc_IF_ID one cycle later
        end
    end
end
endmodule

