# Practice 2 — 8-bit Synchronous FIFO

- **EDA Playground Link:** https://www.edaplayground.com/x/j2sg
- **Tool & Language:** `Cadence Xcelium 25.03` (`SystemVerilog/Verilog`, UVM: `None`)
- **Compile Options:** `-timescale 1ns/1ns -sysv`
- **Run Options:** `-access +rw`

## Files
- [`design.sv`](design.sv) — Exact `sync_fifo` SystemVerilog design from EDA Playground (`WIDTH = 8`, `Depth = 16`, active-low async `rst`, `full`/`empty` flags via 5-bit wrapping pointers).
- [`testbench.sv`](testbench.sv) — SystemVerilog layered testbench stub (to be built step by step: `fifo_intf`, `fifo_trans`, `fifo_gen`, `fifo_bfm`, `fifo_mon`, `fifo_scb`, `fifo_env`, `tb_top`).

## Design Notes
- `rst` is **active-low asynchronous** (`negedge rst` / `if (!rst)`).
- `wr_ptr` and `rd_ptr` are currently hardcoded to `[4:0]` and indexed with `[3:0]` (tuned for `Depth = 16`; parameterize with `$clog2(Depth)` if changing `Depth`).
- `data_out` is not cleared on reset (stays `X` until the first valid read).
