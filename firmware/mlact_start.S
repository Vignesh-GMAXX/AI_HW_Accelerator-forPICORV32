// Minimal startup for ML activation PCPI demo.

	.section .text
	.global reset_vec
	.global mlact_demo

reset_vec:
	lui sp, (128*1024)>>12
	jal ra, mlact_demo

	// a0 == 0 means pass.
	beq a0, zero, pass

fail:
	lui a2, 0x10000000>>12
	addi a3, zero, 'F'
	addi a4, zero, 'A'
	addi a5, zero, 'I'
	addi a6, zero, 'L'
	addi a7, zero, '\n'
	sw a3, 0(a2)
	sw a4, 0(a2)
	sw a5, 0(a2)
	sw a6, 0(a2)
	sw a7, 0(a2)
	ebreak

pass:
	lui a2, 0x10000000>>12
	addi a3, zero, 'D'
	addi a4, zero, 'O'
	addi a5, zero, 'N'
	addi a6, zero, 'E'
	addi a7, zero, '\n'
	sw a3, 0(a2)
	sw a4, 0(a2)
	sw a5, 0(a2)
	sw a6, 0(a2)
	sw a7, 0(a2)

	li a2, 0x20000000
	li a3, 123456789
	sw a3, 0(a2)
	ebreak
