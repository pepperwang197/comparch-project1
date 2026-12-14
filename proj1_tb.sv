`timescale 10ns/10ns
`include "top.sv"

module proj1_tb;

    logic clk = 0;

    top #(
        .IMEM_INIT_FILE_PREFIX  ("tests/test1_")
    ) u0 (
        .clk (clk)
    );

    top #(
        .IMEM_INIT_FILE_PREFIX  ("tests/test2_")
    ) u1 (
        .clk (clk)
    );

    top #(
        .IMEM_INIT_FILE_PREFIX ("tests/test3_")
    ) u2 (
        .clk (clk)
    );

    // clock toggles every 50 ns
    always #5 clk = ~clk;

    initial begin
        $dumpfile("proj1.vcd");
        $dumpvars(0, proj1_tb);

        repeat (100)@(negedge clk);

        check_reg("Initial ADDI", u0.registers.regs[1], 32'd10);
        check_reg("Negative ADDI", u0.registers.regs[2], 32'hFFFFFFF8);
        
        check_reg("ADDI",  u0.registers.regs[3], 32'h0000000F);
        check_reg("SLTI",  u0.registers.regs[4], 32'h00000001);
        check_reg("SLTIU", u0.registers.regs[5], 32'h00000000);

        check_reg("XORI", u0.registers.regs[6], 32'h00000009);
        check_reg("ORI",  u0.registers.regs[7], 32'h0000000B);
        check_reg("ANDI", u0.registers.regs[8], 32'h00000002);

        check_reg("SLLI", u0.registers.regs[9],  32'h00000028);
        check_reg("SRLI", u0.registers.regs[10], 32'h7FFFFFFC);
        check_reg("SRAI", u0.registers.regs[11], 32'hFFFFFFFC);

        check_reg("SW and LW", u0.registers.regs[14], 32'd42);

        check_reg("SH and LH", u0.registers.regs[15], 32'hFFFFFFFC);
        check_reg("LHU", u0.registers.regs[16], 32'h0000FFFC);

        check_reg("SB and LB", u0.registers.regs[17], 32'hFFFFFFFC);
        check_reg("LBU", u0.registers.regs[18], 32'h000000FC);

        check_reg("LUI", u0.registers.regs[19], 32'h12345000);

        check_reg("AUIPC", u0.registers.regs[20], 32'h12346060);

        check_reg("JAL return address", u0.registers.regs[21], 32'h0000106C);
        check_reg("JAL skipped instruction", u0.registers.regs[22], 32'd0);
        check_reg("JAL reached target", u0.registers.regs[23], 32'd42);

        check_reg("JALR return address", u0.registers.regs[25], 32'h00001080);
        check_reg("JALR skipped instruction", u0.registers.regs[26], 32'd0);
        check_reg("JALR reached target", u0.registers.regs[27], 32'd42);

        //////////////////////////////////////

        check_reg("ADD", u1.registers.regs[4], 32'd10);
        check_reg("SUB", u1.registers.regs[5], 32'd6);
        check_reg("SUB", u1.registers.regs[6], -32'sd6);

        check_reg("SLT", u1.registers.regs[7], 32'b0);
        check_reg("SLTU", u1.registers.regs[8], 32'b1);

        check_reg("SLL", u1.registers.regs[9], 32'd32);
        check_reg("SRL", u1.registers.regs[10], 32'd2);
        check_reg("SRA", u1.registers.regs[11], -32'sd2);

        check_reg("AND", u1.registers.regs[12], 32'd8);
        check_reg("OR", u1.registers.regs[13], -32'sd6);
        check_reg("XOR", u1.registers.regs[14], 32'd10);

        check_reg("BEQ branch", u1.registers.regs[15], 32'd0);
        check_reg("BEQ no branch", u1.registers.regs[16], 32'd5);
        
        check_reg("BNE branch", u1.registers.regs[17], 32'd0);
        check_reg("BNE no branch", u1.registers.regs[18], 32'd5);

        check_reg("BLT branch", u1.registers.regs[19], 32'd0);
        check_reg("BLT no branch", u1.registers.regs[20], 32'd5);

        check_reg("BGE branch", u1.registers.regs[21], 32'd0);
        check_reg("BGE no branch", u1.registers.regs[22], 32'd5);

        check_reg("BLTU branch", u1.registers.regs[23], 32'd0);
        check_reg("BLTU no branch", u1.registers.regs[24], 32'd5);

        check_reg("BGEU branch", u1.registers.regs[25], 32'd0);
        check_reg("BGEU no branch", u1.registers.regs[26], 32'd5);

        ///////////////////////////////////////////

        check_reg("Initial ADDI 1", u2.registers.regs[1], 32'd5);
        check_reg("Initial ADDI 2", u2.registers.regs[2], 32'd2);
        check_reg("Negative ADDI", u2.registers.regs[3], -32'sd30);
        check_reg("Initial LUI", u2.registers.regs[4], 32'd4096);

        check_reg("MUL positive", u2.registers.regs[5], 32'd10);
        check_reg("MULH positive", u2.registers.regs[6], 32'h00000000);

        check_reg("MUL negative", u2.registers.regs[7], -32'sd150);
        check_reg("MULH negative", u2.registers.regs[8], 32'hFFFFFFFF);

        check_reg("MULHSU", u2.registers.regs[9], 32'h00000001);

        check_reg("MULHU", u2.registers.regs[10], 32'h00000000);

        check_reg("DIV positive", u2.registers.regs[11], 32'd2);
        check_reg("DIV negative", u2.registers.regs[12], -32'sd3);

        check_reg("DIV by zero", u2.registers.regs[13], 32'hFFFFFFFF);
        check_reg("DIVU by zero", u2.registers.regs[14], 32'hFFFFFFFF);

        check_reg("REM", u2.registers.regs[15], 32'd1);
        check_reg("REM large dividend", u2.registers.regs[16], 32'd1);

        check_reg("REM by zero", u2.registers.regs[17], 32'd5);
        check_reg("REMU by zero", u2.registers.regs[18], 32'd5);
 
        check_reg("DIVU unsigned", u2.registers.regs[19], 32'h7FFFFFF1);
        check_reg("REMU unsigned", u2.registers.regs[20], 32'd1);
        check_reg("MULHU nonzero upper bits", u2.registers.regs[21], 32'd1);

        check_reg("REM negative exact", u2.registers.regs[22], 32'd0);
        check_reg("REM negative nonzero", u2.registers.regs[23], -32'sd30);

        check_reg("MULHSU negative signed", u2.registers.regs[24], 32'hFFFFFFFF);

        check_reg("DIV signed overflow", u2.registers.regs[27], 32'h80000000);
        check_reg("REM signed overflow", u2.registers.regs[28], 32'd0);

        $finish;
    end

    task check_reg(
        input string test_name,
        input logic [31:0] actual,
        input logic [31:0] expected
    );
        if (actual === expected) begin
            $display("%s works!! ^-^ | expected: %h | actual: %h", 
            test_name,
            expected,
            actual);
        end
        else begin
            $error("%s is upset :( | expected: %h | actual: %h", 
            test_name,
            expected,
            actual);
        end
    endtask

endmodule
