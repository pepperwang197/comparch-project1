`timescale 10ns/10ns
`include "top.sv"

module proj1_tb;

    logic clk = 0;
    logic LED, RGB_R, RGB_G, RGB_B;

    top u0 (
        .clk            (clk), 
        .LED            (LED), 
        .RGB_R          (RGB_R), 
        .RGB_G          (RGB_G), 
        .RGB_B          (RGB_B)
    );

    // clock toggles every 50 ns
    always #5 clk = ~clk;


    initial begin
        $dumpfile("proj1.vcd");
        $dumpvars(0, proj1_tb);

        repeat (300)@(negedge clk); //repeating much longer bc its longer thing now

        check_reg("Initial ADDI", 1, 32'd10);
        check_reg("Negative ADDI", 2, 32'hFFFFFFF8);
        
        check_reg("ADDI",  3, 32'h0000000F);
        check_reg("SLTI",  4, 32'h00000001);
        check_reg("SLTIU", 5, 32'h00000000);

        check_reg("XORI", 6, 32'h00000009);
        check_reg("ORI",  7, 32'h0000000B);
        check_reg("ANDI", 8, 32'h00000002);

        check_reg("SLLI", 9,  32'h00000028);
        check_reg("SRLI", 10, 32'h7FFFFFFC);
        check_reg("SRAI", 11, 32'hFFFFFFFC);

        check_reg("SW and LW", 14, 32'd42);

        check_reg("SH and LH", 15, 32'hFFFFFFFC);
        check_reg("LHU", 16, 32'h0000FFFC);

        check_reg("SB and LB", 17, 32'hFFFFFFFC);
        check_reg("LBU", 18, 32'h000000FC);

        check_reg("LUI", 19, 32'h12345000);

        check_reg("AUIPC", 20, 32'h12346060);

        check_reg("JAL return address", 21, 32'h0000106C);
        check_reg("JAL skipped instruction", 22, 32'd0);
        check_reg("JAL reached target", 23, 32'd42);

        check_reg("JALR return address", 25, 32'h00001080);
        check_reg("JALR skipped instruction", 26, 32'd0);
        check_reg("JALR reached target", 27, 32'd42);

        $finish;
    end

    task check_reg(
        input string test_name,
        input logic [4:0] reg_num,
        input logic [31:0] expected
    );
        if (u0.registers.regs[reg_num] === expected) begin
            $display("%s works!! ^-^ | expected: %h | actual: %h", 
            test_name,
            expected,
            u0.registers.regs[reg_num]);
        end
        else begin
            $error("%s is upset :( | expected: %h | actual: %h", 
            test_name,
            expected,
            u0.registers.regs[reg_num]);
        end
    endtask

endmodule
