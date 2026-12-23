module alu_dut #(parameter WIDTH = 8) (
  input  logic [WIDTH-1:0] a,
  input  logic [WIDTH-1:0] b,
  input  logic [1:0]       op,
  output logic [WIDTH:0]   out   // Extra bit holds carry/overflow from addition
);

  always_comb begin
    case (op)
      2'b00:   out = a + b;  // ADD
      2'b01:   out = a - b;  // SUB
      2'b10:   out = a & b;  // AND
      2'b11:   out = a | b;  // OR
      default: out = '0;
    endcase
  end

endmodule
