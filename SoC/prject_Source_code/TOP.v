module TOP(
	 input  wire MAX10_CLK1_50,
     input  wire [1:0]  KEY,
	 
	 output wire [6:0] HEX0, HEX1, HEX2,HEX3,HEX4, HEX5,
	 output wire [9:0] LEDR

);

wire [7:0] hex0_external_connection_export; // hex0_external_connection.export
wire [7:0] hex1_external_connection_export; // hex1_external_connection.export
wire [7:0] hex2_external_connection_export; // hex2_external_connection.export
wire [7:0] hex3_external_connection_export; // hex3_external_connection.export
wire [7:0] hex4_external_connection_export; // hex4_external_connection.export
wire [7:0] hex5_external_connection_export; // hex5_external_connection.export


SoC soc (
		.clock_bridge_0_in_clk_clk(MAX10_CLK1_50),       //    clock_bridge_0_in_clk.clk
		.hex0_external_connection_export(hex0_external_connection_export), // hex0_external_connection.export
		.hex1_external_connection_export(hex1_external_connection_export), // hex1_external_connection.export
		.hex2_external_connection_export(hex2_external_connection_export), // hex2_external_connection.export
		.hex3_external_connection_export(hex3_external_connection_export), // hex3_external_connection.export
		.hex4_external_connection_export(hex4_external_connection_export), // hex4_external_connection.export
		.hex5_external_connection_export(hex5_external_connection_export), // hex5_external_connection.export
		.ledr_external_connection_export(LEDR), // ledr_external_connection.export
		.reset_bridge_0_in_reset_reset_n(KEY[1])  //  reset_bridge_0_in_reset.reset_n
		
	);
	
hex_decoder h0 (.hex_digit(hex0_external_connection_export), .segments(HEX0));
hex_decoder h1 (.hex_digit(hex1_external_connection_export), .segments(HEX1));
hex_decoder h2 (.hex_digit(hex2_external_connection_export), .segments(HEX2));
hex_decoder h3 (.hex_digit(hex3_external_connection_export), .segments(HEX3));
hex_decoder h4 (.hex_digit(hex4_external_connection_export), .segments(HEX4));
hex_decoder h5 (.hex_digit(hex5_external_connection_export), .segments(HEX5));

endmodule
