module immed_gen (
    input logic [31:0] imm,
    input logic [6:0] op,
    output logic [31:0] extended
);

    always_comb begin
        extended = 32'bx;
        case (op)
            7'b0110111, // lui
            7'b0010111: // auipc
                extended = { imm[31:12], 12'b0 }; // U-type
            7'b0010011: begin
                if ( imm[14:12] == 3'b001 | imm[14:12] == 3'b101 )
                    extended = { 27'b0, imm[24:20] }; // I-type but for shift
                else
                    extended = { {20{imm[31]}}, imm[31:20] }; // I-type
            end
            7'b1100111, // jalr
            7'b0000011: begin
                extended = { {20{imm[31]}}, imm[31:20] }; // I-type
            end
            7'b0100011:
                extended = { {20{imm[31]}}, imm[31:25], imm[11:7] }; // S-type
            7'b1100011:
                extended = { {20{imm[31]}}, imm[7], imm[30:25], imm[11:8], 1'b0 }; // B-type
            7'b1101111:
                extended = { {12{imm[31]}}, imm[19:12], imm[20], imm[30:21], 1'b0 }; // J-type
        endcase
    end

endmodule
