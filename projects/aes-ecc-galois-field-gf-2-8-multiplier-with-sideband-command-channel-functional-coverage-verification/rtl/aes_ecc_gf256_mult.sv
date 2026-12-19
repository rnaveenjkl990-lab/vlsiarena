module aes_ecc_gf256_mult (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       cmd_valid,
  input  logic [1:0] cmd_op,
  input  logic       restart_req,
  input  logic [7:0] a_in,
  input  logic [7:0] b_in,
  output logic [7:0] prod_out,
  output logic       out_valid,
  output logic       err_flag,
  output logic       busy
);
  logic [7:0] a_reg, b_reg, acc;

  task automatic gf_step4(
    input  logic [7:0] ai,
    input  logic [7:0] bi,
    input  logic [7:0] acci,
    output logic [7:0] ao,
    output logic [7:0] bo,
    output logic [7:0] acco
  );
    logic [7:0] ta, tb, tacc;
    integer i;
    begin
      ta   = ai;
      tb   = bi;
      tacc = acci;
      for (i = 0; i < 4; i = i + 1) begin
        if (tb[0]) tacc = tacc ^ ta;
        ta = ta[7] ? ((ta << 1) ^ 8'h1B) : (ta << 1);
        tb = tb >> 1;
      end
      ao   = ta;
      bo   = tb;
      acco = tacc;
    end
  endtask

  logic [7:0] stg1_a, stg1_b, stg1_acc;
  logic [7:0] stg2_a, stg2_b, stg2_acc;
  logic [7:0] op_b;

  always_comb begin
    op_b = (cmd_op == 2'd1) ? a_in : b_in;
    gf_step4(a_in, op_b, 8'd0, stg1_a, stg1_b, stg1_acc);
    gf_step4(a_reg, b_reg, acc, stg2_a, stg2_b, stg2_acc);
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      busy      <= 1'b0;
      a_reg     <= 8'd0;
      b_reg     <= 8'd0;
      acc       <= 8'd0;
      prod_out  <= 8'd0;
      out_valid <= 1'b0;
      err_flag  <= 1'b0;
    end else begin
      out_valid <= 1'b0;
      err_flag  <= 1'b0;
      if (cmd_valid && cmd_op == 2'd3) begin
        err_flag <= 1'b1;
        busy     <= 1'b0;
      end else if (cmd_valid && cmd_op == 2'd2) begin
        if (restart_req) begin
          a_reg <= stg1_a;
          b_reg <= stg1_b;
          acc   <= stg1_acc;
          busy  <= 1'b1;
        end else begin
          busy  <= 1'b0;
          a_reg <= 8'd0;
          b_reg <= 8'd0;
          acc   <= 8'd0;
        end
      end else if (busy) begin
        prod_out  <= stg2_acc;
        out_valid <= 1'b1;
        busy      <= 1'b0;
      end else if (cmd_valid && (cmd_op == 2'd0 || cmd_op == 2'd1)) begin
        a_reg <= stg1_a;
        b_reg <= stg1_b;
        acc   <= stg1_acc;
        busy  <= 1'b1;
      end
    end
  end
endmodule