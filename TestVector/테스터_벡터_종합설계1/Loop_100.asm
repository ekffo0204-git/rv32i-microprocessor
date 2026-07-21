addi x4, x0, 1
addi x5, x0, 11

LOOP:
add x3, x3, x4
addi x4, x4, 1
bne x4, x5, LOOP
sw x3, 0(x0)
lw x7, 0(x0)
