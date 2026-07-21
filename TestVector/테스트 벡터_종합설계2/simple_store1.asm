add x2, x3, x4


jal x1, LABEL
or x3, x5, x2
slli x2, x6, 8
jal x1, LABEL2

LABEL:
lui x12, 304
sw x12, 10(x2)
lw  x10, 10(x2)
ret  

LABEL2: 
add x0, x0, x0
