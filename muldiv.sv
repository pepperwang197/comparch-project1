module muldiv (
    input logic [31:0] op1,
    input logic [31:0] op2,
    input logic [2:0] funct3,
    output logic [31:0] result
);
    
    logic signed [63:0] product_signed;
    logic [63:0] product_unsigned;

    always_comb begin
        product_signed = 64'b0;
        product_unsigned = 64'b0;

        unique case (funct3)
            3'b000: begin // mul (rs1 * rs2, use lower 32 bits)
                product_signed = $signed(op1) * $signed(op2); // apparently iverilog doesn't let you slice result immediately, need intermediate variable
                result = product_signed[31:0];
            end

            3'b001: begin // mulh (rs1 * rs2, use upper 32 bits)
                product_signed = $signed(op1) * $signed(op2);
                result = product_signed[63:32];
            end

            3'b010: begin // mulhsu (signed rs1 * unsigned rs2, use upper bits)
                product_signed = $signed({{32{op1[31]}}, op1}) * $signed({32'b0, op2}); // apparently when mixed it like treats it as unsigned so we sign or zero extend
                result = product_signed[63:32]; 
            end

            3'b011: begin // mulhu (both unsigned, use upper bits)
                product_unsigned = op1 * op2;
                result = product_unsigned[63:32];
            end

            3'b100: // div (signed rs1/rs2, round towards 0)
                if (op2 == 32'b0) begin
                    result = -32'sd1;
                end
                else begin
                    result = ($signed(op1) / $signed(op2));
                end

            3'b101: // divu (unsigned rs1/rs2, round towards 0)
                if (op2 == 32'b0) begin
                    result = 32'hFFFFFFFF;
                end
                else begin
                    result = (op1 / op2);
                end

            3'b110: // rem (signed rs1 % rs2)
                if (op2 == 32'b0) begin
                    result = op1;
                end
                else begin
                    result = ($signed(op1) % $signed(op2));
                end

            3'b111: // remu (unsigned rs1 % rs2)
                if (op2 == 32'b0) begin
                    result = op1;
                end
                else begin
                    result = (op1 % op2);
                end

            default:
                result = 32'b0;
        endcase
    end
    
endmodule