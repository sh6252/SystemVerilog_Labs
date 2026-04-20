module control (
  output logic load_ac,   // Load Accumulator
  output logic mem_rd,    // Memory Read
  output logic mem_wr,    // Memory Write
  output logic inc_pc,    // Increment Program Counter
  output logic load_pc,   // Load Program Counter
  output logic load_ir,   // Load Instruction Register
  output logic halt,      // Halt CPU
  input  logic zero,      // Zero flag from ALU
  input  cpu_pkg::opcode_t opcode,  // Current opcode
  input  logic clk,       // Clock
  input  logic rst_       // Active-low reset
);
timeunit 1ns;
timeprecision 100ps;

  import cpu_pkg::*;
  
  // Current state register
  state_t state, next_state;
  
  // Sequential logic - state register
  always_ff @(posedge clk or negedge rst_) begin
    if (!rst_)
      state <= INST_ADDR;
    else
      state <= next_state;
  end
  
  // Combinational logic - next state and output logic
  always_comb begin
    // Default assignments
    load_ac = 1'b0;
    mem_rd = 1'b0;
    mem_wr = 1'b0;
    inc_pc = 1'b0;
    load_pc = 1'b0;
    load_ir = 1'b0;
    halt = 1'b0;
    next_state = state;
    
    case (state)
      // ========================================
      // Instruction Fetch Cycle
      // ========================================
      INST_ADDR: begin
        mem_rd = 1'b1;
        next_state = INST_FETCH;
      end
      
      INST_FETCH: begin
        mem_rd = 1'b1;
        next_state = INST_LOAD;
      end
      
      INST_LOAD: begin
        mem_rd = 1'b1;
        load_ir = 1'b1;
        next_state = INST_ADDR; // תיקון: מעבר ישיר ל-INST_ADDR
      end
      
      // ========================================
      // Decode and Execute
      // ========================================
      IDLE: begin
        next_state = INST_ADDR;
        case (opcode)
          HLT: begin
            halt = 1'b1;
            next_state = IDLE;
          end
          
          SKZ: begin
            inc_pc = 1'b1;
            next_state = INST_ADDR;
          end
          
          JMP: begin
            load_pc = 1'b1;
            next_state = INST_ADDR;
          end
          
          ADD, AND, XOR, LDA: begin
            mem_rd = 1'b1;
            next_state = OP_ADDR;
          end
          
          STO: begin
            mem_rd = 1'b1;
            next_state = OP_ADDR;
          end
          
          default: begin
            next_state = INST_ADDR;
          end
        endcase
      end
      
      // ========================================
      // Operand Fetch Cycle
      // ========================================
      OP_ADDR: begin
        mem_rd = 1'b1;
        next_state = OP_FETCH;
      end
      
      OP_FETCH: begin
        if (opcode == STO)
          mem_rd = 1'b0;
        else
          mem_rd = 1'b1;
        next_state = ALU_OP;
      end
      
      // ========================================
      // Execute Operation
      // ========================================
      ALU_OP: begin
        case (opcode)
          ADD, AND, XOR, LDA: begin
            load_ac = 1'b1;
            inc_pc = 1'b1;
            next_state = INST_ADDR;
          end
          
          STO: begin
            mem_wr = 1'b1;
            next_state = STORE;
          end
          
          default: begin
            inc_pc = 1'b1;
            next_state = INST_ADDR;
          end
        endcase
      end
      
      // ========================================
      // Store Cycle
      // ========================================
      STORE: begin
        mem_wr = 1'b1;
        inc_pc = 1'b1;
        next_state = INST_ADDR;
      end
      
      default: begin
        next_state = INST_ADDR;
      end
    endcase
  end

endmodule
