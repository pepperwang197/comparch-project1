`include "memory.sv"
`include "registers.sv"
`include "alu.sv"
`include "immed_gen.sv"

module top(
    input logic clk,
    output logic LED, 
    output logic RGB_R, 
    output logic RGB_G, 
    output logic RGB_B
);

    localparam [1:0] FETCH  = 2'b00;
    localparam [1:0] DO_STUFF = 2'b01;
    localparam [1:0] WRITE_BACK = 2'b10;

    logic [1:0] state;
    logic [1:0] state_next;

    logic [2:0] funct3;
    logic dmem_wren = 1'b0;
    logic [31:0] dmem_address = 31'd0;
    logic [31:0] dmem_data_in = 31'd0;
    logic [31:0] dmem_data_out;
    // logic [31:0] imem_address = 31'h1000;
    logic [31:0] instruction;

    logic [31:0] pc = 31'h1000;
    logic [31:0] pc_next;

    always_comb begin
        state_next <= 2'bxx;
        case (state)
            FETCH:
                state_next <= DO_STUFF;
            DO_STUFF:
                state_next <= WRITE_BACK;
            WRITE_BACK:
                state_next <= FETCH;
        endcase
    end

    always_ff @( posedge clk ) begin
        state = next_state;
        if(state == WRITE_BACK) begin
            pc = pc_next;
        end
    end

    memory #(
        .IMEM_INIT_FILE_PREFIX  ("rv32i_test")
    ) u1 (
        .clk            (clk), 
        .funct3         (funct3), 
        .dmem_wren      (dmem_wren), 
        .dmem_address   (dmem_address), 
        .dmem_data_in   (dmem_data_in), 
        .imem_address   (pc), 
        .imem_data_out  (instruction), 
        .dmem_data_out  (dmem_data_out), 
        .reset          (reset), 
        .led            (led), 
        .red            (red), 
        .green          (green), 
        .blue           (blue)
    );

    logic wren;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;
    logic [31:0] rdv;
    logic [31:0] rs1v;
    logic [31:0] rs2v;

    registers registers (
        .clk (clk),
        .wren (wren),
        .rs1 (rs1),
        .rs2 (rs2),
        .rd (rd),
        .rdv (rdv),
        .rs1v (rs1v),
        .rs2v (rs2v)
    );

    logic [31:0] op1;
    logic [31:0] op2;
    // funct3 is declared up above where the memory is
    logic [6:0] funct7;
    logic [31:0] result;

    assign funct7 = instruction[31:25];
    assign rs2 = instruction[24:20];
    assign rs1 = instruction[19:15];
    assign funct3 = instruction[14:12];
    assign rd = instruction[11:7];

    logic [31:0] imm;

    alu alu (
        .op1 (op1),
        .op2 (op2),
        .opcode (instruction[6:0]),
        .funct3 (funct3),
        .funct7 (funct7),
        .result (result)
    );

    immed_gen immed_gen (
        .imm (instruction),
        .op (instruction[6:0]),
        .extended (imm)
    );

    always_comb begin
        wren = 1'b0;
        op1 = 32'b0;
        op2 = 32'b0;
        rdv = 32'b0;
        pc_next = pc + 32'd4;

        case (instruction[6:0])
            7'b0110011: begin // R type
                case (state)
                    DO_STUFF: begin
                        op1 = rs1v;
                        op2 = rs2v;
                    end
                    WRITE_BACK: begin
                        wren = 1'b1;
                        rdv = result;
                    end
                endcase
            end
            7'b0010011: begin // I type ALU
                case (state)
                    DO_STUFF: begin
                        op1 = rs1v;
                        op2 = imm;
                    end
                    WRITE_BACK: begin
                        wren = 1'b1;
                        rdv = result;
                    end
                endcase
            end
            7'b0000011: begin // I type load
                case (state)
                    DO_STUFF:
                        dmem_address = imm + rs1v;
                    WRITE_BACK: begin
                        wren = 1'b1;
                        rdv = dmem_data_out;
                    end
                endcase
            end
            7'b0100011: begin // S (store) type
                case (state)
                    DO_STUFF: begin
                        dmem_address = imm + rs1v;
                        dmem_data_in = rs2v; 
                    end
                    WRITE_BACK: 
                        dmem_wren = 1'b1;
                endcase                
            end
            7'b1100011: begin // B type
                if(
                    (funct3 == 3'b000 & rs1v == rs2v) |
                    (funct3 == 3'b001 & rs1v != rs2v) |
                    (funct3 == 3'b100 & $signed(rs1v) < $signed(rs2v)) | // will double check if this shld be signed later
                    (funct3 == 3'b101 & $signed(rs1v) >= $signed(rs2v)) |
                    (funct3 == 3'b110 & rs1v < rs2v) |
                    (funct3 == 3'b111 & rs1v >= rs2v)
                ) begin
                    pc_next = pc + imm;
                end
            end
            7'b0110111: begin // lui U type
                if(state == WRITE_BACK) begin
                    wren = 1'b1;
                    rdv = imm;
                end
            end
            7'b0010111: begin // auipc U type
                if(state == WRITE_BACK) begin
                    wren = 1'b1;
                    rdv = imm + pc;
                end
            end
            7'b1101111: begin // jal J type
                case (state)
                    DO_STUFF: 
                        pc_next = pc + imm;
                    WRITE_BACK: begin
                        wren = 1'b1;
                        rdv = pc + 3'd4;
                    end
                endcase
            end
            7'b1100111: begin // jalr I type
                case (state)
                    DO_STUFF: 
                        pc_next = rs1v + imm;
                    WRITE_BACK: begin
                        wren = 1'b1;
                        rdv = (pc + 3'd4) & 32'hFFFFFFFE;
                    end
                endcase
            end
            default: begin
                
            end
        endcase
    end

endmodule
