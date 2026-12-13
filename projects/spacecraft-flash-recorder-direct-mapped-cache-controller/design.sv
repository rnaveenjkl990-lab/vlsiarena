module flash_cache_ctrl #(
    parameter integer TAG_WIDTH = 4,
    parameter integer BURST_LEN = 4
) (
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic                 req_valid,
    input  logic                 req_prio,
    input  logic [TAG_WIDTH-1:0] req_tag,
    input  logic [2-1:0]         retry_limit,
    input  logic                 cache_ready,
    input  logic                 resp_ack,
    input  logic                 resp_err,
    output logic                 ack_out,
    output logic                 retry_out,
    output logic                 fault_out,
    output logic                 cache_act,
    output logic [4-1:0]         burst_cnt,
    output logic [2-1:0]         state_dbg
);

    localparam logic [2-1:0] ST_IDLE      = 2'd0;
    localparam logic [2-1:0] ST_BURST     = 2'd1;
    localparam logic [2-1:0] ST_INTERRUPT = 2'd2;
    localparam logic [2-1:0] ST_RETRY     = 2'd3;

    // Control FSM: 4 states from the public transition table.
    typedef enum logic [1:0] {
        IDLE        = 2'd0,
        BURST       = 2'd1,
        INTERRUPTED = 2'd2,
        RETRY       = 2'd3
    } state_t;

    state_t      state_reg;
    state_t      next_state;
    logic [1:0]  retry_cnt;
    logic        fault_reg;

    // Next-state logic and combinational outputs
    always_comb begin
        next_state = state_reg;
        ack_out    = 1'b0;
        retry_out  = (state_reg == RETRY);
        fault_out  = fault_reg;
        cache_act  = (state_reg == BURST) || (state_reg == INTERRUPTED);
        state_dbg  = state_reg;

        case (state_reg)
            IDLE: begin
                if (req_valid && !req_prio) begin
                    next_state = BURST;       // F1
                end else if (req_valid && req_prio) begin
                    next_state = INTERRUPTED; // F2
                end else if (resp_err && (retry_cnt >= retry_limit)) begin
                    next_state = RETRY;       // Fault entry on exhausted retries
                end else begin
                    next_state = IDLE;
                end
            end

            BURST: begin
                if (req_prio) begin
                    next_state = INTERRUPTED; // F3 (Priority 1)
                end else if (resp_err && (retry_cnt < retry_limit)) begin
                    next_state = RETRY;       // F4 (Priority 2)
                end else if ((burst_cnt == 4'd1) && cache_ready && resp_ack) begin
                    next_state = IDLE;        // F5 (Priority 3)
                    ack_out    = 1'b1;
                end else if (resp_err && (retry_cnt >= retry_limit)) begin
                    next_state = RETRY;       // F6 (Priority 4)
                end else begin
                    next_state = BURST;
                end
            end

            INTERRUPTED: begin
                next_state = IDLE;            // F7
            end

            RETRY: begin
                if (fault_reg) begin
                    next_state = RETRY;       // Latched until synchronous reset
                end else begin
                    next_state = BURST;       // F8
                end
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

    // Synchronous state and datapath registers
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state_reg <= IDLE;
            burst_cnt <= 4'd0;
            retry_cnt <= 2'd0;
            fault_reg <= 1'b0;
        end else begin
            state_reg <= next_state;

            case (state_reg)
                IDLE: begin
                    if (req_valid) begin
                        burst_cnt <= BURST_LEN[3:0]; // U1 (F1, F2)
                        retry_cnt <= 2'd0;
                    end else if (resp_err && (retry_cnt >= retry_limit)) begin
                        fault_reg <= 1'b1;
                    end
                end

                BURST: begin
                    if (req_prio) begin
                        // Preempted: hold burst_cnt and retry_cnt
                    end else if (resp_err && (retry_cnt < retry_limit)) begin
                        retry_cnt <= retry_cnt + 2'd1; // U2 (F4)
                    end else if ((burst_cnt == 4'd1) && cache_ready && resp_ack) begin
                        burst_cnt <= 4'd0;             // D1 / F5 completion
                        retry_cnt <= 2'd0;
                    end else if (resp_err && (retry_cnt >= retry_limit)) begin
                        fault_reg <= 1'b1;             // F6 fault latch
                    end else if (cache_ready && resp_ack && (burst_cnt > 4'd0)) begin
                        burst_cnt <= burst_cnt - 4'd1; // D1 (B5)
                    end
                end

                INTERRUPTED: begin
                    // Unconditional return to IDLE (F7)
                end

                RETRY: begin
                    // Hold counters; return to BURST (F8) unless fault_reg is set
                end

                default: begin
                    state_reg <= IDLE;
                end
            endcase
        end
    end

endmodule