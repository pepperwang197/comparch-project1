addi x1, x0, 8  # 0000........1000
addi x2, x0, 2  # 0000........0010
addi x3, x0, -8 # 1111........1000

# ~~~~~~~~~~~~~~~~~
# R TYPE TESTS
# ~~~~~~~~~~~~~~~~~

add  x4, x1, x2 # 10
sub  x5, x1, x2 # 6
sub  x6, x2, x1 # -6

slt  x7, x1, x3 # 0
sltu x8, x1, x3 # 1

sll  x9, x1, x2 # 32
srl  x10, x1, x2 # 2
sra  x11, x3, x2 # -2

and  x12, x1, x3 # 8
or   x13, x2, x3 # b1111........1010 = -6
xor  x14, x1, x2 # b1010 = d10

# ~~~~~~~~~~~~~~~~~
# B TYPE TESTS
# ~~~~~~~~~~~~~~~~~

beq  x1, x1, beq1_target
addi x15, x0, 5 # should be 0
beq1_target:

beq  x1, x2, beq2_target
addi x16, x0, 5 # should be 5
beq2_target:

bne  x1, x2, bne1_target
addi x17, x0, 5 # should be 0
bne1_target:

bne  x1, x1, bne2_target
addi x18, x0, 5 # should be 5
bne2_target:

blt  x2, x1, blt1_target
addi x19, x0, 5 # should be 0
blt1_target:

blt  x1, x2, blt2_target
addi x20, x0, 5 # should be 5
blt2_target:

bge  x1, x1, bge1_target
addi x21, x0, 5 # should be 0
bge1_target:

bge  x2, x1, bge2_target
addi x22, x0, 5 # should be 5
bge2_target:

bltu  x2, x3, bltu1_target
addi x23, x0, 5 # should be 0
bltu1_target:

bltu  x3, x2, bltu2_target
addi x24, x0, 5 # should be 5
bltu2_target:

bgeu  x3, x2, bgeu1_target
addi x25, x0, 5 # should be 0
bgeu1_target:

bgeu  x2, x1, bgeu2_target
addi x26, x0, 5 # should be 5
bgeu2_target:
