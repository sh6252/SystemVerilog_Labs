import typedefs::*;

module alu
(
    input [7:0] accum,
    input [7:0] data,
    input opcode_t opcode, // שימוש ב-opcode_t במקום [2:0]
    input clk,
    output logic [7:0] out,
    output logic zero
);
    timeunit 1ns;
    timeprecision 100ps;

    
    always_comb begin
          zero <= (accum === 8'b0);
    end

    always_ff @(posedge clk) begin
        case (opcode)
            HLT, SKZ, STO, JMP: out <= accum;
            LDA: out <= data;
            ADD: out <= data + accum;
            AND: out <= data & accum;
            XOR: out <= data ^ accum;
            default: out <= accum;
        endcase
    end
endmodule
