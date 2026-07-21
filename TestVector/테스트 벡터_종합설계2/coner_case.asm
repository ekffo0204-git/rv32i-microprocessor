#arithmetic instruction forwarding
#data dependency in x1
#add x1, x4, x2
#sub x9, x1, x7 #result x9: 1
#add x8, x1, x6 #result x8: 12

#sb x5, 32(x0) #stall 1: load > arithmetic
#lb x12, 32(x0)
#add x10, x12, x6
#sb x6, 40(x0) #stall 2: load > branch
#lb x11, 40(x0)
#beq x11, x6, LABEL
#sub x1, x4, x4
#xor x2, x5, x6

#LABEL: #Do Not use rd
#addi x0, x1, 10
#addi x0, x2, 3

#stall 1: arithmetic > branch
addi x13, x2, 2
beq x13, x4, LABEL
sub x1, x4, x4
xor x2, x5, x6

LABEL:
addi x0, x1, 10
addi x0, x2, 3

sh x13, 20(x0)
lh x15, 20(x0)
sw x15, 0(x20) #x20 == 0x80000000 > LEDR
sw x15, 0(x21) #x21 == 0xC0000000 > HEX0
srli x17, x15, 4
sw x17, 0(x22) #x22 == 0xC0000001 > HEX1
