module Load_Masking (
	 input  wire [31:0] data_in,
	 input wire Data_transfer_inst_signal,
	 input wire rden,
	 input wire [31:0] inst, //for funct3
    input  wire [3:0]  byteena,     // 바이트 인에이블 신호
    output reg  [31:0] data_out     // 출력값 (byteena에 따라 달라짐)
);

	 wire [2:0] funct3;
	 assign funct3 = inst[14:12];
 

    always @(*) begin
    data_out = 32'b0;  // 기본값 설정 (모든 조건에서 커버됨)

    if(Data_transfer_inst_signal && (rden)) begin
        case (byteena)
            4'b0001: //lb, lbu
                data_out = (funct3==3'b000) ? {{24{data_in[7]}}, data_in[7:0]} : {24'b0, data_in[7:0]};
            4'b0010: //lb, lbu
                data_out = (funct3==3'b000) ? {{24{data_in[15]}}, data_in[15:8]} : {24'b0, data_in[15:8]};
            4'b0100: //lb, lbu
                data_out = (funct3==3'b000) ? {{24{data_in[23]}}, data_in[23:16]} : {24'b0, data_in[23:16]};
            4'b1000: //lb, lbu
                data_out = (funct3==3'b000) ? {{24{data_in[31]}}, data_in[31:24]} : {24'b0, data_in[31:24]};
            4'b0011: //lh, lhu
                data_out = (funct3==3'b001) ? {{16{data_in[15]}}, data_in[15:0]} : {16'b0, data_in[15:0]};
            4'b1100: //lh, lhu
                data_out = (funct3==3'b001) ? {{16{data_in[31]}}, data_in[31:16]} : {16'b0, data_in[31:16]};
            4'b1111: //lw
                data_out = data_in;
            default:
                data_out = 32'b0;
        endcase
    end
end

endmodule
