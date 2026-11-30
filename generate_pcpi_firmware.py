#!/usr/bin/env python3
"""
Generate RISC-V machine code for testing PCPI ML Activation module
Loads 31 test values and processes them through RELU operation
Stores results to data memory [0:29]
"""

# Test values (31 Q16.16 fixed-point values)
test_values = [
    0x00000000,  # 0: near zero
    0x00000001,  # 1: near zero
    0xFFFFFFFF,  # 2: -1 (fixed point)
    0x00010000,  # 3: 1.0
    0xFFFF0000,  # 4: -1.0
    0x00008000,  # 5: 0.5
    0xFFFF8000,  # 6: -0.5
    0x00080000,  # 7: 8.0
    0xFFF80000,  # 8: -8.0
    0x7FFFFD71,  # 9: near max positive
    0x80000000,  # 10: min negative
    0xFFFE4631,  # 11: mid-range neg 1
    0xFFFFC7B0,  # 12: mid-range neg 2
    0xFFFFA3E9,  # 13: mid-range neg 3
    0x0003C903,  # 14: mid-range pos 1
    0x000031A1,  # 15: mid-range pos 2
    0x00041025,  # 16: mid-range pos 3
    0x0001F7C9,  # 17: mid-range pos 4
    0xFFFFD07F,  # 18: mid-range neg 4
    0x0001235A,  # 19: mid-range pos 5
    0x0003CC47,  # 20: mid-range pos 6
    0x0001A8B7,  # 21: mid-range pos 7
    0x0002E8D3,  # 22: mid-range pos 8
    0xFFFBCADD,  # 23: mid-range neg 5
    0xFFFCFDFE,  # 24: mid-range neg 6
    0xFFFB7FD2,  # 25: mid-range neg 7
    0xFFFEDBCE,  # 26: mid-range neg 8
    0xFFFE48FC,  # 27: mid-range neg 9
    0xFFFC3F8E,  # 28: mid-range neg 10
    0x0001B8A5,  # 29: mid-range pos 9
    0xFFFCEFFB,  # 30: mid-range neg 11
]

def encode_custom_insn(rd, rs1, funct7):
    """
    Encode PicoRV32 custom-0 instruction
    Format: [31:25] funct7, [24:20] rs2, [19:15] rs1, [14:12] funct3, [11:7] rd, [6:0] opcode
    For PCPI: funct7 selects operation, rs1 holds input, rd holds destination
    """
    opcode = 0x0B  # custom-0
    funct3 = 0x0
    rs2 = 0x0
    insn = (funct7 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
    return insn & 0xFFFFFFFF

def encode_li(rd, value):
    """
    Encode 'li rd, value' instruction (load immediate)
    Uses auipc + addi for 32-bit immediate
    """
    # For simplicity, truncate to 12-bit immediate (works for smaller values)
    imm = value & 0xFFF
    if value > 0x7FF:
        # Use upper immediate + addi
        upper = ((value + 0x800) >> 12) & 0xFFFFF
        # lui rd, upper
        lui_insn = (upper << 12) | (rd << 7) | 0x37
        # addi rd, rd, lower
        lower = value & 0xFFF
        if lower > 0x7FF:
            lower = lower - 0x1000
        addi_insn = ((lower & 0xFFF) << 20) | (rd << 15) | (rd << 7) | 0x13
        return [lui_insn, addi_insn]
    else:
        # addi rd, x0, value
        imm = value & 0xFFF
        if imm > 0x7FF:
            imm = imm - 0x1000
        insn = ((imm & 0xFFF) << 20) | (0 << 15) | (0 << 12) | (rd << 7) | 0x13
        return [insn & 0xFFFFFFFF]

def encode_sw(rs1, offset, rs2):
    """
    Encode 'sw rs2, offset(rs1)' instruction (store word)
    S-type: [31:25] imm[11:5], [24:20] rs2, [19:15] rs1, [14:12] funct3, [11:7] imm[4:0], [6:0] opcode
    """
    funct3 = 0x2  # S-word
    imm_hi = (offset >> 5) & 0x7F
    imm_lo = offset & 0x1F
    insn = (imm_hi << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_lo << 7) | 0x23
    return insn & 0xFFFFFFFF

def encode_lw(rd, offset, rs1):
    """
    Encode 'lw rd, offset(rs1)' instruction (load word)
    I-type: [31:20] imm[11:0], [19:15] rs1, [14:12] funct3, [11:7] rd, [6:0] opcode
    """
    funct3 = 0x2  # I-word
    imm = offset & 0xFFF
    if imm > 0x7FF:
        imm = imm - 0x1000
    insn = ((imm & 0xFFF) << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | 0x03
    return insn & 0xFFFFFFFF

def encode_addi(rd, rs1, imm):
    """
    Encode 'addi rd, rs1, imm' instruction
    """
    funct3 = 0x0
    imm_val = imm & 0xFFF
    if imm_val > 0x7FF:
        imm_val = imm_val - 0x1000
    insn = ((imm_val & 0xFFF) << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | 0x13
    return insn & 0xFFFFFFFF

# Generate instructions for testing all 30 values with all 4 activations
# RELU (funct7=0), LRELU (funct7=1), SIGMOID (funct7=2), TANH (funct7=3)
# x1: operand value
# x2: result destination
# x4: data base address

instructions = []

# Initialize: x4 = 0 (data base address)
instructions.extend(encode_li(4, 0))

# 4 activation functions in sequence
activations = [
    (0, "RELU", 0),      # funct7=0, name, base_offset
    (1, "LRELU", 120),   # funct7=1, name, base_offset (30*4=120 bytes)
    (2, "SIGMOID", 240), # funct7=2, name, base_offset (60*4=240 bytes)
    (3, "TANH", 360),    # funct7=3, name, base_offset (90*4=360 bytes)
]

for funct7, act_name, base_offset in activations:
    # Loop through 30 test values for each activation
    for idx, val in enumerate(test_values[:30]):
        # Load value into x1
        instructions.extend(encode_li(1, val))
        
        # Execute activation operation: custom-0, funct7=funct7, rs1=x1, rd=x2
        act_insn = encode_custom_insn(2, 1, funct7)  # x2 = ACT(x1)
        instructions.append(act_insn)
        
        # Store result to data_mem at appropriate offset
        # base_offset + idx*4
        store_offset = base_offset + idx * 4
        instructions.append(encode_sw(4, store_offset, 2))

# End program with infinite loop
# j -4 (jump back 4 bytes = 1 instruction)
j_insn = 0xFF1FF06F  # j -4 (branch offset -1)
instructions.append(j_insn)

# Print results
print("\nGenerated Instructions (Verilog format):")
print("=" * 60)
for i, insn in enumerate(instructions):
    print(f"memory[{i:3d}] = 32'h{insn:08X};  // {i}")

print(f"\nTotal instructions: {len(instructions)}")

# Also print for easy copy-paste into Verilog
print("\n\nFor testbench_ez_pcpi.v initial block:")
print("-" * 60)
print("initial begin")
for i, insn in enumerate(instructions):
    print(f"\tmemory[{i}] = 32'h{insn:08X};")
print("end")

# Generate hex dump for potential use with hex2bin tools
print("\n\nHex dump:")
print("-" * 60)
for i, insn in enumerate(instructions):
    print(f"{insn:08X}")
