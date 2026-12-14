addi x1, x0, 5 # 5
addi x2, x0, 2 # 2
addi x3, x0, -30 # -30
lui x4, 1 # 4096 -- ADDI is signed, so range is -2048 to 2047

# ~~~~~~~~~~~~~~~~~
# MULTIPLICATION TESTS
# ~~~~~~~~~~~~~~~~~
mul x5, x1, x2 # 10
mulh x6, x1, x2 # 32'h0

mul x7, x1, x3 # 32'hFFFFFF6A
mulh x8, x1, x3 # 32'hFFFFFFFF

mulhsu x9, x2, x3 # 32'h00000001 -- it's treating -30 as unsigned so like big ass number

mulhu x10, x1, x4 # 32'h0

# ~~~~~~~~~~~~~~~~~
# DIVISION TESTS
# ~~~~~~~~~~~~~~~~~
div x11, x1, x2 # 2
div x12, x3, x5 # -32'sd3

div x13, x1, x0 # 32'hFFFFFFFF
divu x14, x1, x0 # 32'hFFFFFFFF

rem x15, x1, x2 # 1
rem x16, x4, x1 # 1

rem x17, x1, x0 # 5
remu x18, x1, x0 # 5

# ~~~~~~~~~~~~~~~~~
# EXTRA TESTS
# ~~~~~~~~~~~~~~~~~
divu x19, x3, x2 # 32'h7FFFFFF1
remu x20, x3, x1 # 1
mulhu x21, x3, x2 # 1

rem x22, x3, x1 # 0
rem x23, x3, x7 # -30

mulhsu x24, x3, x2 # 32'hFFFFFFFF

lui x25, 0x80000
addi x26, x0, -1
div x27, x25, x26 # 32'h80000000
rem x28, x25, x26 # 0