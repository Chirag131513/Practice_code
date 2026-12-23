# Practice 1 — 8-bit ALU & Class-Based SystemVerilog Testbench

- **EDA Playground Link:** https://www.edaplayground.com/x/LLrw
- **Tool & Language:** `Cadence Xcelium 25.03` (`SystemVerilog/Verilog`, UVM: `None`)
- **Compile Options:** `-timescale 1ns/1ns -sysv`
- **Run Options:** `-access +rw`

## Files
- [`design.sv`](design.sv) — Parameterized `alu_dut` (`WIDTH = 8`), supporting `ADD` (`2'b00`), `SUB` (`2'b01`), `AND` (`2'b10`), and `OR` (`2'b11`) with a 9-bit output (`[WIDTH:0]`) to capture addition carry/overflow.
- [`testbench.sv`](testbench.sv) — Layered class-based SystemVerilog testbench (`alu_interface`, `transaction` with weighted `op_dist` & `ab_range_c` constraints, `generator`, `driver`, `monitor`, `scoreboard`, `environment`, `alu_tb_top`) running 20 randomized transactions.
