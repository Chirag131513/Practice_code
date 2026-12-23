// Code your testbench here
// or browse Examples
interface alu_interface;
  logic [7:0] a, b;
  logic [1:0] op;
  logic [8:0] out;

  modport drv (output a, b, op, input out);
  modport mon (input a, b, op, out);
endinterface

class transaction;
  rand bit [7:0] a;
  rand bit [7:0] b;
  rand bit [1:0] op;
       bit [8:0] out;

  constraint op_dist {
    op dist {
      2'b00 := 40,
      2'b01 := 30,
      2'b11 := 10,
      2'b10 := 20
    };
  }

  constraint ab_range_c {
    a inside {[10:200]};
    b inside {[1:50]};
  }

  function void display(string tag = "");
    $display("[%0t] %s | a=%0d b=%0d op=%b | out=%0d", $time, tag, a, b, op, out);
  endfunction
endclass

class generator;
  transaction tr;
  mailbox #(transaction) gen2driv;
  int count;

  function new(mailbox #(transaction) gen2driv, int count);
    this.count = count;
    this.gen2driv = gen2driv;
  endfunction

  task run();
    repeat (count) begin
      tr = new();
      if (!tr.randomize()) $fatal(1, "some error ");
      gen2driv.put(tr);
    end
  endtask
endclass : generator

class driver;
  virtual alu_interface vif;
  transaction tr;
  mailbox #(transaction) gen2driv;

  function new(mailbox #(transaction) gen2driv, virtual alu_interface vif);
    this.gen2driv = gen2driv;
    this.vif = vif;
  endfunction

  task run();
    forever begin
      gen2driv.get(tr);
      vif.a  = tr.a;
      vif.b  = tr.b;
      vif.op = tr.op;
      #2;
    end
  endtask
endclass : driver

class monitor;
  virtual alu_interface vif;
  transaction tr;
  mailbox #(transaction) mon2scb;

  function new(virtual alu_interface vif, mailbox #(transaction) mon2scb);
    this.vif = vif;
    this.mon2scb = mon2scb;
  endfunction

  task run();
    forever begin
      #1; // sample in the middle of the driver's #2 window
      tr     = new();
      tr.a   = vif.a;
      tr.b   = vif.b;
      tr.op  = vif.op;
      tr.out = vif.out;
      mon2scb.put(tr);
      #1;
    end
  endtask
endclass

class scoreboard;
  transaction tr;
  mailbox #(transaction) mon2scb;
  int pass_cnt = 0;
  int fail_cnt = 0;

  function new(mailbox #(transaction) mon2scb);
    this.mon2scb = mon2scb;
  endfunction

  task run();
    bit [8:0] expected;
    forever begin
      mon2scb.get(tr);
      case (tr.op)
        2'b00:   expected = tr.a + tr.b;
        2'b01:   expected = tr.a - tr.b;
        2'b10:   expected = tr.a & tr.b;
        2'b11:   expected = tr.a | tr.b;
        default: expected = 0;
      endcase

      if (tr.out === expected) begin
        pass_cnt++;
        $display("[%0t] SCB PASS | a=%0d b=%0d op=%b | exp=%0d got=%0d",
                 $time, tr.a, tr.b, tr.op, expected, tr.out);
      end else begin
        fail_cnt++;
        $error("[%0t] SCB FAIL | a=%0d b=%0d op=%b | exp=%0d got=%0d",
               $time, tr.a, tr.b, tr.op, expected, tr.out);
      end
    end
  endtask
endclass

class environment;
  generator gen;
  driver driv;
  monitor mon;
  scoreboard scb;

  mailbox #(transaction) gen2driv;
  mailbox #(transaction) mon2scb;

  virtual alu_interface vif;
  int count;

  function new(virtual alu_interface vif, int count);
    this.vif = vif;
    this.count = count;
    mon2scb = new();
    gen2driv = new();

    gen = new(gen2driv, count);
    driv = new(gen2driv, vif);
    mon = new(vif, mon2scb);
    scb = new(mon2scb);
  endfunction

  task test();
    fork
      gen.run();
      driv.run();
      mon.run();
      scb.run();
    join_none
  endtask

  task run();
    test();
    wait (scb.pass_cnt + scb.fail_cnt == count);
    $display("TEST DONE | PASS=%0d FAIL=%0d", scb.pass_cnt, scb.fail_cnt);
    $finish;
  endtask
endclass

module alu_tb_top();
  alu_interface intf();

  alu_dut dut(.a(intf.a), .b(intf.b), .op(intf.op), .out(intf.out));
  environment env;

  initial begin
    env = new(intf, 20);
    env.run();
  end
endmodule
