module alu (
    input logic [31:0] op1,
    input logic [31:0] op2,
    input logic [2:0] funct3,
    input logic [6:0] funct7,
    output logic [31:0] result
);

    always_comb begin
        unique case (funct3)
            3'b000:
                if (funct7 == 7'b0100000)
                    result = op1 - op2; // sub & subi
                else
                    result = op1 + op2; // add & addi
            3'b100:
                result = op1 ^ op2; // xor & xori
            3'b110:
                result = op1 | op2; // or & ori
            3'b111:
                result = op1 & op2; // and
            3'b001:
                result = op1 << op2; // left shift
            3'b101:
                if (funct7 == 7'b0100000)
                    result = $signed(op1) >>> op2[4:0]; // right shift arithmetic; apparently need to mark when signed bc unsigned by default
                else
                    result = op1 >> op2; // right shift logical
            3'b010:
                result = $signed(op1) < $signed(op2); // less than (slt); same as above, unsigned by default
            3'b011:
                result = op1 < op2; // less than unsigned (sltu)
        endcase
    end
endmodule
