add x5, x7, x3
add x6, x3, x8
addi x5, x0, 11 
beq x5, x6, LABEL
sub x8, x3, x1
xor x10, x1, x2

LABEL:
slt x12, x3, x2
add x11, x4, x3

#branch forwarding from EX, MEM stage
