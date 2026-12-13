`timescale 1ns/1ps

// INTERMEDIATE RTL verification starter
// Clock/reset and interface wiring are provided. Complete the verification below.
// This starter performs no functional checks; finishing a run is not a pass verdict.
module flash_cache_ctrl_visible_tb;

    // DUT interface (default parameter configuration)
    logic clk;
    logic rst_n;
    logic req_valid;
    logic req_prio;
    logic [3:0] req_tag;
    logic [1:0] retry_limit;
    logic cache_ready;
    logic resp_ack;
    logic resp_err;
    wire ack_out;
    wire retry_out;
    wire fault_out;
    wire cache_act;
    wire [3:0] burst_cnt;
    wire [1:0] state_dbg;

    // Named parameter and port connections
    flash_cache_ctrl #(
        .TAG_WIDTH(4),
        .BURST_LEN(4)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .req_valid(req_valid),
        .req_prio(req_prio),
        .req_tag(req_tag),
        .retry_limit(retry_limit),
        .cache_ready(cache_ready),
        .resp_ack(resp_ack),
        .resp_err(resp_err),
        .ack_out(ack_out),
        .retry_out(retry_out),
        .fault_out(fault_out),
        .cache_act(cache_act),
        .burst_cnt(burst_cnt),
        .state_dbg(state_dbg)
    );

    // Capture signals for the built-in waveform viewer.
    initial begin
        $dumpfile("sim.vcd");
        $dumpvars(0, flash_cache_ctrl_visible_tb);
    end

    // 10 ns clock period
    always #5 clk = ~clk;

    initial begin
        // Initialize inputs and hold reset across active clock edges.
        clk = 1'b0;
        rst_n = 1'b0;
        req_valid = '0;
        req_prio = '0;
        req_tag = '0;
        retry_limit = '0;
        cache_ready = '0;
        resp_ack = '0;
        resp_err = '0;

        repeat (3) @(posedge clk);
        // Release reset away from the sampling edge to avoid a DUT/TB race.
        @(negedge clk);
        rst_n = 1'b1;

        // Verification work
        // INSTRUCTION: Write directed stimulus for each acceptance criterion in the specification.
        // INSTRUCTION: Derive expected outputs and check them; exercise hold and simultaneous inputs.
        // INSTRUCTION: Add boundary cases, reset recovery and legal parameter configurations.
        // INSTRUCTION: Use $error/$fatal on mismatches and report a verdict only after checking.
        // INSTRUCTION: Verify High-priority request asserted on the exact cycle a burst completes.
        // INSTRUCTION: Verify Response error occurring simultaneously with retry limit exhaustion.
        // INSTRUCTION: Verify Backpressure via cache_ready deassertion while in BURST state.
        // INSTRUCTION: Verify Rapid back-to-back requests with alternating priorities.
        // Drive on negedge clk; sample after posedge clk and a #1 settling delay.
        // TODO: Add your stimulus and checking code here.

        // Replace this idle smoke-run window with your completed verification sequence.
        repeat (20) @(posedge clk);
        #1;
        $display("Starter smoke run finished; functional verification is still TODO.");
        $finish;
    end

endmodule
