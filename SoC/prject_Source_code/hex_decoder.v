// 7세그먼트 디스플레이 디코더 모듈
module hex_decoder(
    input wire [7:0] hex_digit,  // 16진수 입력 (4비트)
    output reg [6:0] segments    // 7세그먼트 출력 (g, f, e, d, c, b, a 순서)
);

always @(*) begin
    case (hex_digit)
        8'h0: segments = 7'b1000000; // 0
        8'h1: segments = 7'b1111001; // 1
        8'h2: segments = 7'b0100100; // 2
        8'h3: segments = 7'b0110000; // 3
        8'h4: segments = 7'b0011001; // 4
        8'h5: segments = 7'b0010010; // 5
        8'h6: segments = 7'b0000010; // 6
        8'h7: segments = 7'b1111000; // 7
        8'h8: segments = 7'b0000000; // 8
        8'h9: segments = 7'b0010000; // 9
        8'hA: segments = 7'b0001000; // A
        8'hB: segments = 7'b0000011; // B
        8'hC: segments = 7'b1000110; // C
        8'hD: segments = 7'b0100001; // D
        8'hE: segments = 7'b0000110; // E
        8'hF: segments = 7'b0001110; // F

        8'h52: segments = 7'b0101111; // R
        8'h49: segments = 7'b1111001; // I
        8'hFF: segments = 7'b0111111; // -
        8'h53: segments = 7'b0010010; // S
        8'h56: segments = 7'b1100011; // v

        default: segments = 7'b1111111; // 빈 상태 (모두 끄기)
    endcase
end

endmodule
