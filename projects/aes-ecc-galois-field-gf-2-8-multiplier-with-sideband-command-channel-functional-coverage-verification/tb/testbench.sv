// VLSI Arena Functional Coverage verification architecture
// Provided DUT: aes_ecc_gf256_mult   Difficulty: advanced

interface aes_ecc_gf256_mult_if;
  logic clk;
  logic rst_n;
  logic cmd_valid;
  logic [1:0] cmd_op;
  logic restart_req;
  logic [7:0] a_in;
  logic [7:0] b_in;
  logic [7:0] prod_out;
  logic out_valid;
  logic err_flag;
  logic busy;
endinterface

class aes_ecc_gf256_mult_transaction;
  rand logic cmd_valid;
  rand logic [1:0] cmd_op;
  rand logic restart_req;
  rand logic [7:0] a_in;
  rand logic [7:0] b_in;
  logic [7:0] prod_out;
  logic out_valid;
  logic err_flag;
  logic busy;
  int unsigned __sva_reset_phase;
  int unsigned __sva_check_id;

  function new();
    __sva_reset_phase = 0;
    __sva_check_id = 0;
  endfunction

  constraint c_legal {
    cmd_valid dist {1'b1 := 65, 1'b0 := 35};
    cmd_op dist {2'b00 := 35, 2'b01 := 25, 2'b10 := 25, 2'b11 := 15};
    restart_req dist {1'b0 := 50, 1'b1 := 50};
  }

  function string sprint();
    return $sformatf(
      "rst_phase=%0d cmd_valid=%0b cmd_op=%0d restart_req=%0b a_in=0x%02h b_in=0x%02h | prod_out=0x%02h out_valid=%0b err_flag=%0b busy=%0b",
      __sva_reset_phase, cmd_valid, cmd_op, restart_req, a_in, b_in,
      prod_out, out_valid, err_flag, busy
    );
  endfunction
endclass

class aes_ecc_gf256_mult_generator;
  mailbox #(aes_ecc_gf256_mult_transaction) gen2drv;
  int unsigned num_transactions;

  function new(mailbox #(aes_ecc_gf256_mult_transaction) gen2drv, int unsigned num_transactions = 8);
    this.gen2drv = gen2drv;
    this.num_transactions = num_transactions;
  endfunction

  task push_vec(
    int unsigned rst_phase,
    logic cmd_valid,
    logic [1:0] cmd_op,
    logic restart_req,
    logic [7:0] a_in,
    logic [7:0] b_in
  );
    aes_ecc_gf256_mult_transaction tr = new();
    tr.__sva_reset_phase = rst_phase;
    tr.cmd_valid   = cmd_valid;
    tr.cmd_op      = cmd_op;
    tr.restart_req = restart_req;
    tr.a_in        = a_in;
    tr.b_in        = b_in;
    gen2drv.put(tr);
  endtask

  task run();
    aes_ecc_gf256_mult_transaction tr;
    int unsigned directed_cnt = 0;

    // SC1 + Verification Checks: reset_clears_mult -> 0x57 * 0x83 = 0xC1 -> illegal_cmd_sets_err
    push_vec(1, 1'b1, 2'd0, 1'b0, 8'd87,  8'd131); directed_cnt++; // reset overrides active cmd
    push_vec(0, 1'b1, 2'd0, 1'b0, 8'd87,  8'd131); directed_cnt++; // start_gf_mul (IDLE -> STAGE2)
    push_vec(0, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // finish_gf_mul (prod=0xC1)
    push_vec(0, 1'b1, 2'd3, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // illegal_cmd_sets_err (IDLE)

    // SC2: Squaring mode 0x80^2 = 0x9A (mid bin)
    push_vec(1, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++;
    push_vec(0, 1'b1, 2'd1, 1'b0, 8'd128, 8'd255); directed_cnt++; // SQR (IDLE)
    push_vec(0, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // finish (prod=0x9A)

    // SC3: Cancel in-flight without restart (busy=1, op=2, restart=0)
    push_vec(1, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++;
    push_vec(0, 1'b1, 2'd0, 1'b0, 8'd83,  8'd202); directed_cnt++; // MUL -> busy=1
    push_vec(0, 1'b1, 2'd2, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // CANCEL without restart
    push_vec(0, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // IDLE hold

    // SC4: Concurrent cancel + restart (busy=1, op=2, restart=1) -> 0x13 * 0x02 = 0x26 (low bin)
    push_vec(1, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++;
    push_vec(0, 1'b1, 2'd0, 1'b0, 8'd87,  8'd131); directed_cnt++; // MUL -> busy=1
    push_vec(0, 1'b1, 2'd2, 1'b1, 8'd19,  8'd2  ); directed_cnt++; // CANCEL + restart
    push_vec(0, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // finish (prod=0x26)

    // Cross closure: busy=0 with CANCEL (restart=0 & restart=1)
    push_vec(0, 1'b1, 2'd2, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // IDLE + CANCEL(0)
    push_vec(0, 1'b1, 2'd2, 1'b1, 8'hFF,  8'h01 ); directed_cnt++; // IDLE + CANCEL(1) -> launches 0xFF*0x01
    push_vec(0, 1'b0, 2'd0, 1'b0, 8'd0,   8'd0  ); directed_cnt++; // finish (prod=0xFF, max bin)

    // Cross closure: busy=1 with MUL, SQR, ILLEGAL + prod_out=0x00 (zero bin)
    push_vec(0, 1'b1, 2'd0, 1'b0, 8'h00,  8'h57 ); directed_cnt++; // MUL 0x00*0x57 -> busy=1
    push_vec(0, 1'b1, 2'd0, 1'b0, 8'h11,  8'h22 ); directed_cnt++; // busy=1 + MUL (completes 0x00)
    push_vec(0, 1'b1, 2'd0, 1'b0, 8'h33,  8'h44 ); directed_cnt++; // MUL -> busy=1
    push_vec(0, 1'b1, 2'd1, 1'b0, 8'h55,  8'h66 ); directed_cnt++; // busy=1 + SQR (completes)
    push_vec(0, 1'b1, 2'd1, 1'b0, 8'h77,  8'h88 ); directed_cnt++; // SQR -> busy=1
    push_vec(0, 1'b1, 2'd3, 1'b0, 8'h00,  8'h00 ); directed_cnt++; // busy=1 + ILLEGAL (aborts, err=1)
    push_vec(0, 1'b0, 2'd0, 1'b0, 8'h00,  8'h00 ); directed_cnt++; // IDLE settle

    // Constrained-random traffic for remaining transactions
    repeat (num_transactions - directed_cnt) begin
      tr = new();
      if (!tr.randomize()) begin
        $display("[GEN] randomization failed");
        continue;
      end
      gen2drv.put(tr);
    end
  endtask
endclass

class aes_ecc_gf256_mult_driver;
  virtual aes_ecc_gf256_mult_if vif;
  mailbox #(aes_ecc_gf256_mult_transaction) gen2drv;
  int unsigned num_transactions;

  function new(virtual aes_ecc_gf256_mult_if vif, mailbox #(aes_ecc_gf256_mult_transaction) gen2drv, int unsigned num_transactions = 8);
    this.vif = vif;
    this.gen2drv = gen2drv;
    this.num_transactions = num_transactions;
  endfunction

  task reset_inputs();
    vif.cmd_valid   = '0;
    vif.cmd_op      = '0;
    vif.restart_req = '0;
    vif.a_in        = '0;
    vif.b_in        = '0;
  endtask

  task run();
    aes_ecc_gf256_mult_transaction tr;
    reset_inputs();
    repeat (num_transactions) begin
      gen2drv.get(tr);
      @(negedge vif.clk);
      vif.rst_n       = (tr.__sva_reset_phase == 1) ? 1'b0 : 1'b1;
      vif.cmd_valid   = tr.cmd_valid;
      vif.cmd_op      = tr.cmd_op;
      vif.restart_req = tr.restart_req;
      vif.a_in        = tr.a_in;
      vif.b_in        = tr.b_in;
    end
    @(posedge vif.clk);
    #2;
  endtask
endclass

class aes_ecc_gf256_mult_monitor;
  virtual aes_ecc_gf256_mult_if vif;
  mailbox #(aes_ecc_gf256_mult_transaction) mon2sb;
  int unsigned num_transactions;

  function new(virtual aes_ecc_gf256_mult_if vif, mailbox #(aes_ecc_gf256_mult_transaction) mon2sb, int unsigned num_transactions = 8);
    this.vif = vif;
    this.mon2sb = mon2sb;
    this.num_transactions = num_transactions;
  endfunction

  task run();
    aes_ecc_gf256_mult_transaction tr;
    repeat (num_transactions) begin
      @(posedge vif.clk);
      #1;
      tr = new();
      tr.__sva_reset_phase = (vif.rst_n == 1'b0);
      tr.cmd_valid   = vif.cmd_valid;
      tr.cmd_op      = vif.cmd_op;
      tr.restart_req = vif.restart_req;
      tr.a_in        = vif.a_in;
      tr.b_in        = vif.b_in;
      tr.prod_out    = vif.prod_out;
      tr.out_valid   = vif.out_valid;
      tr.err_flag    = vif.err_flag;
      tr.busy        = vif.busy;
      mon2sb.put(tr);
    end
  endtask
endclass

class aes_ecc_gf256_mult_scoreboard;
  mailbox #(aes_ecc_gf256_mult_transaction) mon2sb;
  int unsigned num_transactions;
  int unsigned checks;
  int unsigned errors;

  logic       exp_busy;
  logic [7:0] exp_a_reg;
  logic [7:0] exp_b_reg;
  logic [7:0] exp_acc;
  logic [7:0] exp_prod_out;
  logic       exp_out_valid;
  logic       exp_err_flag;

  function new(mailbox #(aes_ecc_gf256_mult_transaction) mon2sb, int unsigned num_transactions = 8);
    this.mon2sb = mon2sb;
    this.num_transactions = num_transactions;
    this.checks        = 0;
    this.errors        = 0;
    this.exp_busy      = 1'b0;
    this.exp_a_reg     = 8'd0;
    this.exp_b_reg     = 8'd0;
    this.exp_acc       = 8'd0;
    this.exp_prod_out  = 8'd0;
    this.exp_out_valid = 1'b0;
    this.exp_err_flag  = 1'b0;
  endfunction

  function automatic void gf_step4(
    input  logic [7:0] ai,
    input  logic [7:0] bi,
    input  logic [7:0] acci,
    output logic [7:0] ao,
    output logic [7:0] bo,
    output logic [7:0] acco
  );
    logic [7:0] ta, tb, tacc;
    ta   = ai;
    tb   = bi;
    tacc = acci;
    for (int i = 0; i < 4; i++) begin
      if (tb[0]) tacc = tacc ^ ta;
      ta = ta[7] ? ((ta << 1) ^ 8'h1B) : (ta << 1);
      tb = tb >> 1;
    end
    ao   = ta;
    bo   = tb;
    acco = tacc;
  endfunction

  function void expect64(string what, logic [63:0] got, logic [63:0] want);
    checks++;
    if (got !== want) begin
      errors++;
      $display("[SB] MISMATCH %s: got=%0d want=%0d", what, got, want);
    end
  endfunction

  task run();
    aes_ecc_gf256_mult_transaction tr;
    logic [7:0] s1_a, s1_b, s1_acc;
    logic [7:0] s2_a, s2_b, s2_acc;
    logic [7:0] op_b;

    repeat (num_transactions) begin
      mon2sb.get(tr);
      op_b = (tr.cmd_op == 2'd1) ? tr.a_in : tr.b_in;
      gf_step4(tr.a_in, op_b, 8'd0, s1_a, s1_b, s1_acc);
      gf_step4(exp_a_reg, exp_b_reg, exp_acc, s2_a, s2_b, s2_acc);

      if (tr.__sva_reset_phase) begin
        exp_busy      = 1'b0;
        exp_a_reg     = 8'd0;
        exp_b_reg     = 8'd0;
        exp_acc       = 8'd0;
        exp_prod_out  = 8'd0;
        exp_out_valid = 1'b0;
        exp_err_flag  = 1'b0;
      end else begin
        exp_out_valid = 1'b0;
        exp_err_flag  = 1'b0;
        if (tr.cmd_valid && tr.cmd_op == 2'd3) begin
          exp_err_flag = 1'b1;
          exp_busy     = 1'b0;
        end else if (tr.cmd_valid && tr.cmd_op == 2'd2) begin
          if (tr.restart_req) begin
            exp_a_reg = s1_a;
            exp_b_reg = s1_b;
            exp_acc   = s1_acc;
            exp_busy  = 1'b1;
          end else begin
            exp_busy  = 1'b0;
            exp_a_reg = 8'd0;
            exp_b_reg = 8'd0;
            exp_acc   = 8'd0;
          end
        end else if (exp_busy) begin
          exp_prod_out  = s2_acc;
          exp_out_valid = 1'b1;
          exp_busy      = 1'b0;
        end else if (tr.cmd_valid && (tr.cmd_op == 2'd0 || tr.cmd_op == 2'd1)) begin
          exp_a_reg = s1_a;
          exp_b_reg = s1_b;
          exp_acc   = s1_acc;
          exp_busy  = 1'b1;
        end
      end

      expect64("busy",      tr.busy,      exp_busy);
      expect64("out_valid", tr.out_valid, exp_out_valid);
      expect64("err_flag",  tr.err_flag,  exp_err_flag);
      expect64("prod_out",  tr.prod_out,  exp_prod_out);
    end
  endtask

  function void report();
    $display("[SB] %0d checks, %0d errors", checks, errors);
    if (errors != 0) $display("[SB] RESULT: FAIL");
    else $display("[SB] RESULT: PASS");
  endfunction
endclass

class aes_ecc_gf256_mult_coverage;
  virtual aes_ecc_gf256_mult_if vif;

  covergroup cg @(posedge vif.clk);
    option.per_instance = 1;

    cp_rst_n: coverpoint vif.rst_n {
      bins in_reset = {1'b0};
      bins active   = {1'b1};
    }

    cp_busy: coverpoint vif.busy iff (vif.rst_n) {
      bins idle   = {1'b0};
      bins stage2 = {1'b1};
    }

    cp_cmd_valid: coverpoint vif.cmd_valid iff (vif.rst_n) {
      bins idle  = {1'b0};
      bins valid = {1'b1};
    }

    cp_cmd_op: coverpoint vif.cmd_op iff (vif.rst_n && vif.cmd_valid) {
      bins mul        = {2'b00};
      bins sqr        = {2'b01};
      bins cancel     = {2'b10};
      bins illegal_op = {2'b11};
    }

    cp_restart_req: coverpoint vif.restart_req iff (vif.rst_n && vif.cmd_valid && vif.cmd_op == 2'b10) {
      bins cancel_only    = {1'b0};
      bins cancel_restart = {1'b1};
    }

    cp_out_valid: coverpoint vif.out_valid iff (vif.rst_n) {
      bins low  = {1'b0};
      bins high = {1'b1};
    }

    cp_err_flag: coverpoint vif.err_flag iff (vif.rst_n) {
      bins ok  = {1'b0};
      bins err = {1'b1};
    }

    cp_prod_out: coverpoint vif.prod_out iff (vif.rst_n && vif.out_valid) {
      bins zero    = {8'h00};
      bins low     = {[8'h01:8'h3F]};
      bins mid     = {[8'h40:8'hBF]};
      bins high    = {[8'hC0:8'hFE]};
      bins max_val = {8'hFF};
    }

    // Mode/control x busy-state cross
    cx_busy_x_cmd_op: cross cp_busy, cp_cmd_op;

    // Concurrent cancel/restart x busy-state cross
    cx_busy_x_restart: cross cp_busy, cp_restart_req;

    // Protocol mutual-exclusion check: out_valid and err_flag must never co-assert
    cx_out_valid_x_err: cross cp_out_valid, cp_err_flag {
      illegal_bins both_high = binsof(cp_out_valid.high) && binsof(cp_err_flag.err);
    }
  endgroup

  function new(virtual aes_ecc_gf256_mult_if vif);
    this.vif = vif;
    cg = new();
  endfunction

  function void report();
    $display("[COV] overall = %0.2f%%", cg.get_inst_coverage());
  endfunction
endclass

class aes_ecc_gf256_mult_environment;
  virtual aes_ecc_gf256_mult_if vif;
  aes_ecc_gf256_mult_generator  gen;
  aes_ecc_gf256_mult_driver     drv;
  aes_ecc_gf256_mult_monitor    mon;
  aes_ecc_gf256_mult_scoreboard scb;
  aes_ecc_gf256_mult_coverage   cov;
  mailbox #(aes_ecc_gf256_mult_transaction) gen2drv;
  mailbox #(aes_ecc_gf256_mult_transaction) mon2sb;
  int unsigned num_transactions;

  function new(virtual aes_ecc_gf256_mult_if vif);
    this.vif = vif;
    this.num_transactions = 0;
  endfunction

  task run();
    int unsigned transaction_count = 64;
    gen2drv = new();
    mon2sb  = new();
    gen = new(gen2drv, transaction_count);
    drv = new(vif, gen2drv, transaction_count);
    mon = new(vif, mon2sb, transaction_count + 1);
    scb = new(mon2sb, transaction_count + 1);
    cov = new(vif);
    fork
      gen.run();
      drv.run();
      mon.run();
      scb.run();
    join
    scb.report();
    cov.report();
  endtask
endclass

`timescale 1ns/1ps
module tb_aes_ecc_gf256_mult;
  aes_ecc_gf256_mult_if vif();

  aes_ecc_gf256_mult dut (
    .clk(vif.clk),
    .rst_n(vif.rst_n),
    .cmd_valid(vif.cmd_valid),
    .cmd_op(vif.cmd_op),
    .restart_req(vif.restart_req),
    .a_in(vif.a_in),
    .b_in(vif.b_in),
    .prod_out(vif.prod_out),
    .out_valid(vif.out_valid),
    .err_flag(vif.err_flag),
    .busy(vif.busy)
  );

  initial begin
    vif.clk = 1'b0;
    forever #5 vif.clk = ~vif.clk;
  end

  aes_ecc_gf256_mult_environment env;

  initial begin
    vif.rst_n = 1'b0;
    repeat (3) @(posedge vif.clk);
    @(negedge vif.clk);
    vif.rst_n = 1'b1;
    env = new(vif);
    env.run();
    $display("[TB] done");
    $finish;
  end

endmodule