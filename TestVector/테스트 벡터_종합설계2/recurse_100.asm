addi x4, x0, 100
addi x5, x0, 100

FINDSUM:
bne x4, x0, RECURSE
ret
              
RECURSE:
addi sp, sp, 8
sw x4, 0(sp)
sw x1, 4(sp)

addi x4, x4, -1
jal x1, FINDSUM

lw x1, 4(sp)
lw x4, 0(sp)
addi sp, sp, -8

add x3, x4, x3
beq x4, x5, EXIT
ret

EXIT:
sw x3, 0(x0)


