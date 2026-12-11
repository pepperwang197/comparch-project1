addi x1, x0, 5 # 5
addi x2, x0, 2 # 2
addi x3, x0, -30 # -30
addi x4, x0, 4096 # 4096

# ~~~~~~~~~~~~~~~~~
# MULTIPLICATION TESTS
# ~~~~~~~~~~~~~~~~~
mul x5, x1, x2 # 10
mulh x6, x1, x2 # 32'h0

mul x7, x1, x3 # 32'hFFFFFF6A
mulh x8, x1, x3 # 32'hFFFFFFFF

mulhsu x9, x2, x3 # 32'hFFFFFFFF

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