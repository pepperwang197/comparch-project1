module alu (
    input logic [31:0] op1,
    input logic [31:0] op2,
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic [6:0] funct7,
    output logic [31:0] result
);

    always_comb begin
        unique case (funct3)
            3'b000:
                if (funct7 == 7'b0000000 || opcode == 7'b0010011)
                    result = op1 + op2; // add & addi
                else
                    result = op1 - op2; // sub
            3'b100:
                result = op1 ^ op2; // xor & xori
            3'b110:
                result = op1 | op2; // or & ori
            3'b111:
                result = op1 & op2; // and & andi
            3'b001:
                result = op1 << op2; // left shift
            3'b101:
                if (funct7 == 7'b0100000)
                    result = $signed(op1) >>> op2[4:0]; // right shift arithmetic
                else
                    result = op1 >> op2[4:0]; // right shift logical
            3'b010:
                result = $signed(op1) < $signed(op2); // less than (slt)
            3'b011:
                result = op1 < op2[4:0]; // less than unsigned (sltu)
        endcase
    end
endmodule
