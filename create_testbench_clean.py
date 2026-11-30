#!/usr/bin/env python3
"""Create testbench with all 4 activation functions - CLEAN VERSION"""

# Read instructions with proper encoding
with open('mem_clean.txt', 'r', encoding='ascii') as f:
    instructions = f.readlines()

# Create complete testbench
content = """// PicoRV32 testbench with PCPI ML Activation Module
// Tests all 4 activations (RELU, LRELU, SIGMOID, TANH) with 30 values each
// Results stored to data_mem: RELU(0-119), LRELU(120-239), SIGMOID(240-359), TANH(360-479)

`timescale 1 ns / 1 ps
`include "picorv32.v"
`include "pcpi_ml_activations.v"

module testbench;
    reg clk = 1;
    reg resetn = 0;
    wire trap;

    always #5 clk = ~clk;

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("testbench_pcpi_all.vcd");
            $dumpvars(0, testbench);
        end
        repeat (100) @(posedge clk);
        resetn <= 1;
        repeat (15000) @(posedge clk);
        $finish;
    end

    wire mem_valid;
    wire mem_instr;
    reg mem_ready;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;
    reg  [31:0] mem_rdata;

    // PCPI signals
    wire pcpi_valid;
    wire [31:0] pcpi_insn;
    wire [31:0] pcpi_rs1;
    wire [31:0] pcpi_rs2;
    wire pcpi_wr;
    wire [31:0] pcpi_rd;
    wire pcpi_wait;
    wire pcpi_ready;

    always @(posedge clk) begin
        if (mem_valid && mem_ready) begin
            if (mem_instr)
                $display("ifetch 0x%08x: 0x%08x", mem_addr, mem_rdata);
            else if (mem_wstrb)
                $display("write  0x%08x: 0x%08x (wstrb=%b)", mem_addr, mem_wdata, mem_wstrb);
            else
                $display("read   0x%08x: 0x%08x", mem_addr, mem_rdata);
        end
    end

    picorv32 #(
        .ENABLE_PCPI(1)
    ) uut (
        .clk         (clk        ),
        .resetn      (resetn     ),
        .trap        (trap       ),
        .mem_valid   (mem_valid  ),
        .mem_instr   (mem_instr  ),
        .mem_ready   (mem_ready  ),
        .mem_addr    (mem_addr   ),
        .mem_wdata   (mem_wdata  ),
        .mem_wstrb   (mem_wstrb  ),
        .mem_rdata   (mem_rdata  ),
        .pcpi_valid  (pcpi_valid ),
        .pcpi_insn   (pcpi_insn  ),
        .pcpi_rs1    (pcpi_rs1   ),
        .pcpi_rs2    (pcpi_rs2   ),
        .pcpi_wr     (pcpi_wr    ),
        .pcpi_rd     (pcpi_rd    ),
        .pcpi_wait   (pcpi_wait  ),
        .pcpi_ready  (pcpi_ready )
    );

    pcpi_ml_activations pcpi_ml (
        .clk         (clk        ),
        .resetn      (resetn     ),
        .pcpi_valid  (pcpi_valid ),
        .pcpi_insn   (pcpi_insn  ),
        .pcpi_rs1    (pcpi_rs1   ),
        .pcpi_rs2    (pcpi_rs2   ),
        .pcpi_wr     (pcpi_wr    ),
        .pcpi_rd     (pcpi_rd    ),
        .pcpi_wait   (pcpi_wait  ),
        .pcpi_ready  (pcpi_ready )
    );

    reg [31:0] memory [0:2047];
    reg [31:0] data_mem [0:255];
    integer mem_idx;

    initial begin
        // Auto-generated firmware for all 4 activations
        // RELU (mem[0-119]), LRELU (mem[120-239]), SIGMOID (mem[240-359]), TANH (mem[360-479])
        // Processing all 30 test values through each activation function
        
"""

# Add all instructions
for i, line in enumerate(instructions):
    line = line.strip()
    if line:
        # Clean up spacing
        line = line.replace('  ', ' ')
        content += "        " + line + "\n"

content += """
    end

    always @(posedge clk) begin
        mem_ready <= 0;
        if (mem_valid && !mem_ready) begin
            if (mem_addr < 8192) begin
                mem_ready <= 1;
                mem_rdata <= memory[mem_addr >> 2];
                if (mem_wstrb[0]) memory[mem_addr >> 2][ 7: 0] <= mem_wdata[ 7: 0];
                if (mem_wstrb[1]) memory[mem_addr >> 2][15: 8] <= mem_wdata[15: 8];
                if (mem_wstrb[2]) memory[mem_addr >> 2][23:16] <= mem_wdata[23:16];
                if (mem_wstrb[3]) memory[mem_addr >> 2][31:24] <= mem_wdata[31:24];
            end
        end
    end

    // Monitor for results written to data memory
    always @(posedge clk) begin
        if (mem_valid && mem_ready && mem_wstrb != 4'h0) begin
            if (mem_addr[31:10] == 22'h000 && mem_addr[9:2] < 120) begin
                mem_idx = mem_addr[7:2];
                $display("Result[%3d] @ 0x%03x = 0x%08x", mem_idx, mem_addr, mem_wdata);
            end
        end
    end

endmodule
"""

with open('testbench_all_acts.v', 'w', encoding='ascii') as f:
    f.write(content)

print(f"Created testbench_all_acts.v with {len(instructions)} instructions")
print(f"File size: {len(content)} bytes")
