`timescale 1 ns / 1 ps

module pcpi_ml_activations_tb;
	reg clk = 0;
	reg resetn = 0;
	reg pcpi_valid = 0;
	reg [31:0] pcpi_insn = 0;
	reg [31:0] pcpi_rs1 = 0;
	reg [31:0] pcpi_rs2 = 0;
	wire pcpi_wr;
	wire [31:0] pcpi_rd;
	wire pcpi_wait;
	wire pcpi_ready;

	integer pass_count = 0;
	integer fail_count = 0;
	integer i;
	reg [31:0] inst_mem [0:30];
	
	// Results storage memory (120 results: 30 values × 4 functions)
	reg [31:0] results_mem [0:119];  // results_mem[0-29]=RELU, [30-59]=LRELU, [60-89]=SIGMOID, [90-119]=TANH

	localparam [6:0] OPCODE_CUSTOM0 = 7'b0001011;
	localparam [2:0] F3_ACT = 3'b000;
	localparam [6:0] F7_RELU = 7'd0;
	localparam [6:0] F7_LRELU = 7'd1;
	localparam [6:0] F7_SIGM = 7'd2;
	localparam [6:0] F7_TANH = 7'd3;

	localparam signed [31:0] Q16_ZERO = 32'sd0;
	localparam signed [31:0] Q16_HALF = 32'sd32768;
	localparam signed [31:0] Q16_ONE = 32'sd65536;
	localparam signed [31:0] Q16_NEG_ONE = -32'sd65536;
	localparam signed [31:0] Q16_TWO = 32'sd131072;
	localparam signed [31:0] Q16_NEG_TWO = -32'sd131072;
	localparam signed [31:0] Q16_FOUR = 32'sd262144;
	localparam signed [31:0] Q16_NEG_FOUR = -32'sd262144;

	always #5 clk = ~clk;

	pcpi_ml_activations dut (
		.clk       (clk       ),
		.resetn    (resetn    ),
		.pcpi_valid(pcpi_valid),
		.pcpi_insn (pcpi_insn ),
		.pcpi_rs1  (pcpi_rs1  ),
		.pcpi_rs2  (pcpi_rs2  ),
		.pcpi_wr   (pcpi_wr   ),
		.pcpi_rd   (pcpi_rd   ),
		.pcpi_wait (pcpi_wait ),
		.pcpi_ready(pcpi_ready)
	);

	function [31:0] enc_act;
		input [6:0] f7;
		input [31:0] rs1;
		begin
			enc_act = {f7, 5'd0, rs1[4:0], F3_ACT, 5'd0, OPCODE_CUSTOM0};
		end
	endfunction

	function [31:0] relu_ref;
		input signed [31:0] x;
		begin
			relu_ref = (x > 0) ? x : Q16_ZERO;
		end
	endfunction

	function [31:0] lrelu_ref;
		input signed [31:0] x;
		begin
			lrelu_ref = (x > 0) ? x : (x >>> 3);
		end
	endfunction

	function [31:0] sigm_ref;
		input signed [31:0] x;
		reg signed [63:0] square;
		reg signed [63:0] cube;
		reg signed [31:0] result;
		begin
			if (x <= Q16_NEG_TWO)
				result = Q16_ZERO;
			else if (x >= Q16_TWO)
				result = Q16_ONE;
 			else begin
				square = $signed(x) * $signed(x);
				cube = (square >>> 16) * $signed(x);
				cube = cube >>> 16;
				result = Q16_HALF + (x >>> 2) - (cube >>> 6);
			end

			if (result < Q16_ZERO)
				result = Q16_ZERO;
			if (result > Q16_ONE)
				result = Q16_ONE;

			sigm_ref = result;
		end
	endfunction

	function [31:0] tanh_ref;
		input signed [31:0] x;
		reg signed [63:0] square;
		reg signed [63:0] cube;
		reg signed [31:0] result;
		begin
			if (x <= Q16_NEG_TWO)
				result = Q16_NEG_ONE;
			else if (x >= Q16_TWO)
				result = Q16_ONE;
 			else begin
				square = $signed(x) * $signed(x);
				cube = (square >>> 16) * $signed(x);
				cube = cube >>> 16;
				result = x - (x >>> 3) - (cube >>> 3);
			end

			if (result < Q16_NEG_ONE)
				result = Q16_NEG_ONE;
			if (result > Q16_ONE)
				result = Q16_ONE;

			tanh_ref = result;
		end
	endfunction

	task decode_q16;
		input [31:0] raw;
		reg signed [31:0] x;
		reg [31:0] mag;
		reg [31:0] frac_4dp;
		begin
			x = raw;
			if (x < 0)
				mag = -x;
			else
				mag = x;
			frac_4dp = ((mag[15:0] * 10000) >> 16);
			$display("VEC raw=0x%08x signed=%0d q16=%s%0d.%04d", raw, x, (x < 0) ? "-" : "", mag >> 16, frac_4dp);
		end
	endtask

	task check_case;
		input [1023:0] name;
		input [31:0] insn;
		input signed [31:0] x;
		input [31:0] expected;
		input expected_to_wait;
		input integer result_index;  // -1 = don't store, >=0 = store at this index
		integer cycles;
		reg saw_wait;
		reg ready_seen;
		reg wr_seen;
		reg [31:0] rd_seen;
		begin
			while (pcpi_ready) begin
				@(posedge clk);
				#1;
			end

			pcpi_insn = insn;
			pcpi_rs1 = x;
			pcpi_rs2 = 32'd0;
			pcpi_valid = 1'b1;
			saw_wait = 0;
			ready_seen = 0;
			wr_seen = 0;
			rd_seen = 32'd0;
			cycles = 0;
			while (!pcpi_ready && cycles < 16) begin
				@(posedge clk);
				#1;
				cycles = cycles + 1;
				if (pcpi_wait)
					saw_wait = 1;
				if (pcpi_ready) begin
					ready_seen = 1;
					wr_seen = pcpi_wr;
					rd_seen = pcpi_rd;
				end
			end
			pcpi_valid = 1'b0;

			// Store result in memory if index provided
			if (result_index >= 0 && result_index < 120)
				results_mem[result_index] = rd_seen;

			if (ready_seen && wr_seen && rd_seen === expected && saw_wait == expected_to_wait) begin
				pass_count = pass_count + 1;
				$display("PASS %-12s x=0x%08x rd=0x%08x cycles=%0d wait=%0d", name, x, rd_seen, cycles, saw_wait);
			end else begin
				fail_count = fail_count + 1;
				$display("FAIL %-12s x=0x%08x rd=0x%08x expected=0x%08x ready=%0d wr=%0d wait=%0d cycles=%0d", name, x, rd_seen, expected, ready_seen, wr_seen, saw_wait, cycles);
			end
		end
	endtask

	initial begin
		$display("Starting pcpi_ml_activations self-test");
		pcpi_insn = 0;
		pcpi_rs1 = 0;
		pcpi_rs2 = 0;
		pcpi_valid = 0;

		// User-provided vector memory (31 words).
		inst_mem[0]  = 32'h00000000;
		inst_mem[1]  = 32'h00000001;
		inst_mem[2]  = 32'hFFFFFFFF;
		inst_mem[3]  = 32'h00010000;
		inst_mem[4]  = 32'hFFFF0000;
		inst_mem[5]  = 32'h00008000;
		inst_mem[6]  = 32'hFFFF8000;
		inst_mem[7]  = 32'h00080000;
		inst_mem[8]  = 32'hFFF80000;
		inst_mem[9]  = 32'h7FFFFD71;
		inst_mem[10] = 32'h80000000;
		inst_mem[11] = 32'hFFFE4631;
		inst_mem[12] = 32'hFFFFC7B0;
		inst_mem[13] = 32'hFFFFA3E9;
		inst_mem[14] = 32'h0003C903;
		inst_mem[15] = 32'h000031A1;
		inst_mem[16] = 32'h00041025;
		inst_mem[17] = 32'h0001F7C9;
		inst_mem[18] = 32'hFFFFD07F;
		inst_mem[19] = 32'h0001235A;
		inst_mem[20] = 32'h0003CC47;
		inst_mem[21] = 32'h0001A8B7;
		inst_mem[22] = 32'h0002E8D3;
		inst_mem[23] = 32'hFFFBCADD;
		inst_mem[24] = 32'hFFFCFDFE;
		inst_mem[25] = 32'hFFFB7FD2;
		inst_mem[26] = 32'hFFFEDBCE;
		inst_mem[27] = 32'hFFFE48FC;
		inst_mem[28] = 32'hFFFC3F8E;
		inst_mem[29] = 32'h0001B8A5;
		inst_mem[30] = 32'hFFFCEFFB;

		repeat (2) @(posedge clk);
		resetn = 1'b1;
		repeat (1) @(posedge clk);

		check_case("relu_0",   enc_act(F7_RELU, 32'sd0),        32'sd0,        relu_ref(32'sd0),        1, -1);
		check_case("relu_pos", enc_act(F7_RELU, 32'sd65536),     32'sd65536,     relu_ref(32'sd65536),     1, -1);
		check_case("relu_neg", enc_act(F7_RELU, -32'sd500),      -32'sd500,      relu_ref(-32'sd500),      1, -1);

		check_case("lrelu_0",   enc_act(F7_LRELU, 32'sd0),       32'sd0,        lrelu_ref(32'sd0),       1, -1);
		check_case("lrelu_pos", enc_act(F7_LRELU, 32'sd65536),   32'sd65536,    lrelu_ref(32'sd65536),    1, -1);
		check_case("lrelu_neg", enc_act(F7_LRELU, -32'sd65536),  -32'sd65536,   lrelu_ref(-32'sd65536),   1, -1);

		check_case("sigm_neg2", enc_act(F7_SIGM, Q16_NEG_TWO), Q16_NEG_TWO, sigm_ref(Q16_NEG_TWO), 1, -1);
		check_case("sigm_mid",  enc_act(F7_SIGM, 32'sd0),      32'sd0,      sigm_ref(32'sd0),      1, -1);
		check_case("sigm_pos2", enc_act(F7_SIGM, Q16_TWO),     Q16_TWO,     sigm_ref(Q16_TWO),     1, -1);
		check_case("sigm_hi",   enc_act(F7_SIGM, 32'sd500000), 32'sd500000, sigm_ref(32'sd500000), 1, -1);
		check_case("sigm_lo",   enc_act(F7_SIGM, -32'sd500000), -32'sd500000, sigm_ref(-32'sd500000), 1, -1);

		check_case("tanh_neg2", enc_act(F7_TANH, Q16_NEG_TWO), Q16_NEG_TWO, tanh_ref(Q16_NEG_TWO), 1, -1);
		check_case("tanh_mid",  enc_act(F7_TANH, 32'sd0),      32'sd0,      tanh_ref(32'sd0),      1, -1);
		check_case("tanh_pos2", enc_act(F7_TANH, Q16_TWO),     Q16_TWO,     tanh_ref(Q16_TWO),     1, -1);
		check_case("tanh_hi",   enc_act(F7_TANH, 32'sd500000), 32'sd500000, tanh_ref(32'sd500000), 1, -1);
		check_case("tanh_lo",   enc_act(F7_TANH, -32'sd500000), -32'sd500000, tanh_ref(-32'sd500000), 1, -1);

		$display("Running user vectors from inst_mem...");
		for (i = 0; i < 31; i = i + 1) begin
			decode_q16(inst_mem[i]);
			check_case("vec_relu",  enc_act(F7_RELU,  inst_mem[i]), $signed(inst_mem[i]), relu_ref($signed(inst_mem[i])), 1, i);
			check_case("vec_lrelu", enc_act(F7_LRELU, inst_mem[i]), $signed(inst_mem[i]), lrelu_ref($signed(inst_mem[i])), 1, i + 30);
			check_case("vec_sigm",  enc_act(F7_SIGM,  inst_mem[i]), $signed(inst_mem[i]), sigm_ref($signed(inst_mem[i])), 1, i + 60);
			check_case("vec_tanh",  enc_act(F7_TANH,  inst_mem[i]), $signed(inst_mem[i]), tanh_ref($signed(inst_mem[i])), 1, i + 90);
		end

		$display("--------------------------------------------------");
		$display("Test summary: PASS=%0d FAIL=%0d", pass_count, fail_count);
		if (fail_count == 0) begin
			$display("ALL TESTS PASSED.");
			$finish;
		end else begin
			$display("TESTS FAILED.");
			$stop;
		end
	end

	// Dump results memory to file for inspection
	initial begin
		#5000; // Wait for tests to complete
		$display("Dumping results_mem to file...");
		$write("// Results Memory Dump (120 results)\n");
		$write("// RELU:    [0-29]\n");
		$write("// LRELU:   [30-59]\n");
		$write("// SIGMOID: [60-89]\n");
		$write("// TANH:    [90-119]\n");
		for (i = 0; i < 120; i = i + 1) begin
			if (i < 30)
				$display("results_mem[%3d] = 0x%08x; // RELU[%d]", i, results_mem[i], i);
			else if (i < 60)
				$display("results_mem[%3d] = 0x%08x; // LRELU[%d]", i, results_mem[i], i-30);
			else if (i < 90)
				$display("results_mem[%3d] = 0x%08x; // SIGMOID[%d]", i, results_mem[i], i-60);
			else
				$display("results_mem[%3d] = 0x%08x; // TANH[%d]", i, results_mem[i], i-90);
		end
	end
endmodule
