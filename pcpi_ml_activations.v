// Integer-only ML activation coprocessor for PicoRV32 PCPI.
// Implements Q16.16 RELU, L_RELU, SIGM_APPROX, TANH_APPROX.

module pcpi_ml_activations (
	input             clk,
	input             resetn,
	input             pcpi_valid,
	input      [31:0] pcpi_insn,
	input      [31:0] pcpi_rs1,
	input      [31:0] pcpi_rs2,
	output reg        pcpi_wr,
	output reg [31:0] pcpi_rd,
	output reg        pcpi_wait,
	output reg        pcpi_ready
);
	localparam [6:0] OPCODE_CUSTOM0 = 7'b0001011;
	localparam [2:0] F3_ACT = 3'b000;

	localparam [6:0] F7_RELU = 7'd0;
	localparam [6:0] F7_LRELU = 7'd1;
	localparam [6:0] F7_SIGM = 7'd2;
	localparam [6:0] F7_TANH = 7'd3;

	localparam signed [31:0] Q16_ZERO = 32'sd0;
	localparam signed [31:0] Q16_HALF = 32'sd32768;     // 0.5
	localparam signed [31:0] Q16_ONE = 32'sd65536;      // 1.0
	localparam signed [31:0] Q16_NEG_ONE = -32'sd65536; // -1.0
	localparam signed [31:0] Q16_TWO = 32'sd131072;     // 2.0
	localparam signed [31:0] Q16_NEG_TWO = -32'sd131072;

	localparam [1:0] ST_IDLE = 2'd0;
	localparam [1:0] ST_SQUARE = 2'd1;
	localparam [1:0] ST_CUBE = 2'd2;
	localparam [1:0] ST_DONE = 2'd3;

	localparam [1:0] OP_RELU = 2'd0;
	localparam [1:0] OP_LRELU = 2'd1;
	localparam [1:0] OP_SIGM = 2'd2;
	localparam [1:0] OP_TANH = 2'd3;

	wire dec_custom = pcpi_insn[6:0] == OPCODE_CUSTOM0;
	wire dec_f3 = pcpi_insn[14:12] == F3_ACT;
	wire [6:0] dec_f7 = pcpi_insn[31:25];

	wire instr_relu = dec_custom && dec_f3 && dec_f7 == F7_RELU;
	wire instr_lrelu = dec_custom && dec_f3 && dec_f7 == F7_LRELU;
	wire instr_sigm = dec_custom && dec_f3 && dec_f7 == F7_SIGM;
	wire instr_tanh = dec_custom && dec_f3 && dec_f7 == F7_TANH;
	wire instr_any = instr_relu || instr_lrelu || instr_sigm || instr_tanh;

	reg [1:0] state;
	reg [1:0] op;
	reg signed [31:0] x_reg;
	reg signed [31:0] x_sq;
	reg signed [31:0] result;
	wire signed [63:0] square_mul = $signed(x_reg) * $signed(x_reg);
	wire signed [63:0] cube_mul = $signed(x_sq) * $signed(x_reg);
	wire signed [31:0] cube_now = cube_mul >>> 16;

	wire signed [31:0] rs1_s = pcpi_rs1;
	wire signed [31:0] lrelu_scaled = rs1_s >>> 3; // alpha = 1/8

	function signed [31:0] clamp_s32;
		input signed [31:0] value;
		input signed [31:0] min_value;
		input signed [31:0] max_value;
		begin
			if (value < min_value)
				clamp_s32 = min_value;
			else if (value > max_value)
				clamp_s32 = max_value;
			else
				clamp_s32 = value;
		end
	endfunction

	always @(posedge clk) begin
		pcpi_wr <= 0;
		pcpi_rd <= 32'bx;
		pcpi_ready <= 0;

		if (!resetn) begin
			state <= ST_IDLE;
			pcpi_wait <= 0;
			op <= OP_RELU;
			x_reg <= 32'sd0;
			x_sq <= 32'sd0;
			result <= 32'sd0;
		end else begin
			case (state)
				ST_IDLE: begin
					if (pcpi_valid && instr_any) begin
						pcpi_wait <= 1;
						x_reg <= rs1_s;
						if (instr_relu) begin
							op <= OP_RELU;
							result <= (rs1_s > 0) ? rs1_s : Q16_ZERO;
							state <= ST_DONE;
						end else if (instr_lrelu) begin
							op <= OP_LRELU;
							result <= (rs1_s > 0) ? rs1_s : lrelu_scaled;
							state <= ST_DONE;
						end else if (instr_sigm) begin
							op <= OP_SIGM;
							state <= ST_SQUARE;
						end else if (instr_tanh) begin
							op <= OP_TANH;
							state <= ST_SQUARE;
						end
					end else begin
						pcpi_wait <= 0;
					end
				end

				ST_SQUARE: begin
					pcpi_wait <= 1;
					x_sq <= square_mul >>> 16;
					state <= ST_CUBE;
				end

				ST_CUBE: begin
					pcpi_wait <= 1;
					case (op)
						OP_SIGM: begin
							if (x_reg <= Q16_NEG_TWO)
								result <= Q16_ZERO;
							else if (x_reg >= Q16_TWO)
								result <= Q16_ONE;
							else begin
								result <= clamp_s32(Q16_HALF + (x_reg >>> 2) - (cube_now >>> 6), Q16_ZERO, Q16_ONE);
							end
						end
						OP_TANH: begin
							if (x_reg <= Q16_NEG_TWO)
								result <= Q16_NEG_ONE;
							else if (x_reg >= Q16_TWO)
								result <= Q16_ONE;
							else begin
								result <= clamp_s32(x_reg - (x_reg >>> 3) - (cube_now >>> 3), Q16_NEG_ONE, Q16_ONE);
							end
						end
						default: result <= Q16_ZERO;
					endcase
					state <= ST_DONE;
				end

				ST_DONE: begin
					pcpi_wr <= 1;
					pcpi_rd <= result;
					pcpi_ready <= 1;
					pcpi_wait <= 1;
					state <= ST_IDLE;
				end
			endcase
		end
	end

	// Silence lint for currently unused rs2 in this instruction family.
	wire _unused_ok = &{1'b0, pcpi_rs2, 1'b0};

endmodule
