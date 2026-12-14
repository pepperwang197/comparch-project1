`include "memory.sv"
`include "registers.sv"
`include "alu.sv"
`include "muldiv.sv"
`include "immed_gen.sv"

module top #(
    parameter IMEM_INIT_FILE_PREFIX = ""
)(
    input logic clk
);

    localparam [1:0] FETCH  = 2'b00;
    localparam [1:0] DO_STUFF = 2'b01;
    localparam [1:0] WRITE_BACK = 2'b10;

    logic [1:0] state = FETCH;
    logic [1:0] state_next;

    logic [2:0] funct3;
    logic dmem_wren = 1'b0;
    logic [31:0] dmem_address = 31'd0;
    logic [31:0] dmem_data_in = 31'd0;
    logic [31:0] dmem_data_out;
    logic [31:0] instruction;

    logic [31:0] pc = 31'h1000;
    logic [31:0] pc_next;

    always_comb begin
        state_next = 2'bxx;
        case (state)
            FETCH:
                state_next = DO_STUFF;
            DO_STUFF:
                state_next = WRITE_BACK;
            WRITE_BACK:
                state_next = FETCH;
        endcase
    end

    always_ff @( posedge clk ) begin
        state <= state_next;
        if(state == WRITE_BACK) begin
            pc <= pc_next;
        end
    end

    memory #(
        .IMEM_INIT_FILE_PREFIX  (IMEM_INIT_FILE_PREFIX)
    ) mem (
        .clk            (clk), 
        .funct3         (funct3), 
        .dmem_wren      (dmem_wren), 
        .dmem_address   (dmem_address), 
        .dmem_data_in   (dmem_data_in), 
        .imem_address   (pc), 
        .imem_data_out  (instruction), 
        .dmem_data_out  (dmem_data_out), 
        .reset          (reset), 
        .led            (LED), 
        .red            (RGB_R), 
        .green          (RGB_G), 
        .blue           (RGB_B)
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
    logic [6:0] funct7;
    logic [31:0] alu_result;
    logic [31:0] muldiv_result;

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
        .result (alu_result)
    );

    muldiv muldiv (
        .op1 (op1),
        .op2 (op2),
        .funct3 (funct3),
        .result (muldiv_result)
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
        dmem_wren = 1'b0;
        dmem_address = 32'b0;
        dmem_data_in = 32'b0;

        case (instruction[6:0])
            7'b0110011: begin // R type -- this includes multiplication + division, so adding case statements here
                op1 = rs1v;
                op2 = rs2v;

                if(state==WRITE_BACK) begin
                    wren = 1'b1;

                    if (funct7 == 7'b0000001) begin
                        rdv = muldiv_result;
                    end
                    else begin
                        rdv = alu_result;
                    end
                end
            end
            7'b0010011: begin // I type ALU
                op1 = rs1v;
                op2 = imm;
                
                if(state==WRITE_BACK) begin
                    wren = 1'b1;
                    rdv = alu_result;
                end
            end
            7'b0000011: begin // I type load
                dmem_address = imm + rs1v;

                if (state == WRITE_BACK) begin
                    wren = 1'b1;
                    rdv = dmem_data_out;
                end
            end
            7'b0100011: begin // S (store) type
                dmem_address = imm + rs1v;
                dmem_data_in = rs2v; 
                
                if (state == WRITE_BACK) begin
                    dmem_wren = 1'b1;
                end                
            end
            7'b1100011: begin // B type
                if(
                    (funct3 == 3'b000 & rs1v == rs2v) |
                    (funct3 == 3'b001 & rs1v != rs2v) |
                    (funct3 == 3'b100 & $signed(rs1v) < $signed(rs2v)) |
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
                pc_next = pc + imm;

                if (state == WRITE_BACK) begin
                    wren = 1'b1;
                    rdv = pc + 3'd4;
                end
            end
            7'b1100111: begin // jalr I type
                pc_next = (rs1v + imm) & 32'hFFFFFFFE;
                
                if (state == WRITE_BACK) begin
                    wren = 1'b1;
                    rdv = pc + 3'd4;
                end
            end
        endcase
    end

endmodule
