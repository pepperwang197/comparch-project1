# ~~~~~~~~~~~~~~~~~
# ALU I TYPE TESTS
# ~~~~~~~~~~~~~~~~~

addi x1, x0, 10
addi x2, x0, -8

# adding & setting
addi  x3, x1, 5
slti  x4, x2, 3
sltiu x5, x2, 3

# comparing
xori x6, x1, 3
ori  x7, x1, 3
andi x8, x1, 3

# shifting
slli x9, x1, 2
srli x10, x2, 1
srai x11, x2, 1

# ~~~~~~~~~~~~~~
# SW & LW TESTS
# ~~~~~~~~~~~~~~

addi x12, x0, 100
addi x13, x0, 42

sw x13, 0(x12)
lw x14, 0(x12)

# ~~~~~~~~~~~~~~~~~~~~
# SH, LH, & LHU TESTS
# ~~~~~~~~~~~~~~~~~~~~

addi x13, x0, -4

sh  x13, 4(x12)
lh  x15, 4(x12)
lhu x16, 4(x12)

# ~~~~~~~~~~~~~~~~~~~~
# SB, LB, & LBU TESTS
# ~~~~~~~~~~~~~~~~~~~~

addi x13, x0, -4

sb  x13, 8(x12)
lb  x17, 8(x12)
lbu x18, 8(x12)

# ~~~~~~~~~~~~~~~~~~~~
# OTHER TESTS
# ~~~~~~~~~~~~~~~~~~~~
lui x19, 0x12345

auipc x20, 0x12345

addi x22, x0, 0
jal x21, jump_target
addi x22, x0, 99
jump_target:
    addi x23, x0, 42

lui x24, 0x1
addi x24, x24, 0x84

jalr x25, 0(x24)
addi x26, x0, 99
addi x27, x0, 42

done:
    jal x0, done