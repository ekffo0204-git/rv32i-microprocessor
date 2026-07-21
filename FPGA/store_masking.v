module store_masking(
	input wire wren,
	input wire [3:0] byteena,
	input wire [31:0] inputdata,
	output reg [31:0] storedata
);

always @(*) begin
	if(wren) begin
		case(byteena)
			4'b0001: //store byte
			storedata <= inputdata[7:0];
			4'b0010:
			storedata <= (inputdata[7:0] << 8);
			4'b0100:
			storedata <= (inputdata[7:0] << 16);
			4'b1000:
			storedata <= (inputdata[7:0] << 24);
			
			4'b0011:
			storedata <= inputdata[15:0];
			4'b1100:
			storedata <= (inputdata[15:0] << 16);
			
			4'b1111:
			storedata <= inputdata;
			default  storedata<=0;
		endcase
	end
end

endmodule
