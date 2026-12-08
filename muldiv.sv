module muldiv (
    input logic [31:0] op1,
    input logic [31:0] op2,
    input logic [2:0] funct3,
    output logic [31:0] result
);

    always_comb begin
        unique case (funct3)
            3'b000: // mul (rs1 * rs2, use lower 32 bits)
            3'b001: // mulh (rs1 * rs2, use upper 32 bits)
            3'b010: // mulhsu (signed rs1 * unsigned rs2, use upper bits)
            3'b011: // mulhu (both unsigned, use upper bits)
            3'b100: // div (signed rs1/rs2, round towards 0)
            3'b101: // divu (unsigned rs1/rs2, round towards 0)
            3'b110: // rem (signed rs1 % rs2)
            3'b111: // remu (unsigned rs1 % rs2)
        endcase
    end
    
endmodule