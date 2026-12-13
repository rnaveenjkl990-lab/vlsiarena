# Spacecraft Flash Recorder Direct-Mapped Cache Controller

## Submission outcome

- **Category:** vlsi
- **Verdict:** AC
- **Score:** 100
- **Evidence:** Native verified

## Full task specification

### Architecture

1. FSM Controller tracking transaction phases (IDLE, BURST, INTERRUPTED, RETRY).
2. Burst and Retry Counter datapath managing transfer lengths and retry ceilings.
3. Priority Arbiter intercepting ongoing bursts upon receiving high-priority requests.

### Arithmetic Models


### Behavior Rules

- **B1**
  - **Rule:** In IDLE, assertion of req_valid transitions to BURST, loading burst counter with BURST_LEN.

  - **Type:** protocol

- **B2**
  - **Rule:** If req_prio is asserted during BURST, controller immediately transitions to INTERRUPTED state regardless of burst progress.

  - **Type:** priority

- **B3**
  - **Rule:** If resp_err is received, controller transitions to RETRY and increments retry counter if below retry_limit.

  - **Type:** protocol

- **B4**
  - **Rule:** If retry counter exceeds retry_limit, controller transitions to FAULT state and asserts fault_out.

  - **Type:** error

- **B5**
  - **Rule:** Burst counter decrements on every cycle where cache_ready and resp_ack are active in BURST state.

  - **Type:** data


### Behavior Tables

- **BT1**
  - **Inputs:**
    - **Req prio:** 0
    - **Req valid:** 1


  - **Next State:** BURST

  - **Outputs:**
    - **Cache act:** 1
    - **State dbg:** 1


  - **Transition Id:** F1


### Category

rtl_design

### Clock

- **Edge:** posedge
- **Signal:** clk

### Contract Compiler Version

canonical-contract-v1

### Contract Hash

1f9rrcf

### Control Fsm

- **Initial State:** IDLE
- **States:**
  - **IDLE**
    - **Description:** Waiting for valid cache request.

  - **BURST**
    - **Description:** Executing active burst transfer.

  - **INTERRUPTED**
    - **Description:** Handling higher-priority request interruption.

  - **RETRY**
    - **Description:** Retrying failed transaction.


- **Transitions:**
  - **F1**
    - **Effect Refs:**
      1. U1


    - **Event:** req_valid && !req_prio

    - **From:** IDLE

    - **Guard:** req_valid == 1 && req_prio == 0

    - **Priority:** 1

    - **Rule Ids:**
      1. B1


    - **Timing Ref:** T1

    - **To:** BURST

    - **Verification Required:** true

  - **F2**
    - **Effect Refs:**
      1. U1


    - **Event:** req_valid && req_prio

    - **From:** IDLE

    - **Guard:** req_valid == 1 && req_prio == 1

    - **Priority:** 2

    - **Rule Ids:**
      1. B1
      2. B2


    - **Timing Ref:** T1

    - **To:** INTERRUPTED

    - **Verification Required:** true

  - **F3**
    - **Effect Refs:**


    - **Event:** req_prio

    - **From:** BURST

    - **Guard:** req_prio == 1

    - **Priority:** 1

    - **Rule Ids:**
      1. B2


    - **Timing Ref:** T2

    - **To:** INTERRUPTED

    - **Verification Required:** true

  - **F4**
    - **Effect Refs:**
      1. U2


    - **Event:** resp_err

    - **From:** BURST

    - **Guard:** resp_err == 1 && retry_cnt < retry_limit

    - **Priority:** 2

    - **Rule Ids:**
      1. B3


    - **Timing Ref:** T2

    - **To:** RETRY

    - **Verification Required:** true

  - **F5**
    - **Effect Refs:**


    - **Event:** burst_done

    - **From:** BURST

    - **Guard:** burst_cnt == 1 && cache_ready && resp_ack

    - **Priority:** 3

    - **Rule Ids:**
      1. B5


    - **Timing Ref:** T2

    - **To:** IDLE

    - **Verification Required:** true

  - **F6**
    - **Effect Refs:**


    - **Event:** max_retry

    - **From:** BURST

    - **Guard:** resp_err == 1 && retry_cnt >= retry_limit

    - **Priority:** 4

    - **Rule Ids:**
      1. B4


    - **Timing Ref:** T2

    - **To:** RETRY

    - **Verification Required:** true

  - **F7**
    - **Effect Refs:**


    - **Event:** ack_resume

    - **From:** INTERRUPTED

    - **Guard:** 1 == 1

    - **Priority:** 1

    - **Rule Ids:**
      1. B2


    - **Timing Ref:** T2

    - **To:** IDLE

    - **Verification Required:** true

  - **F8**
    - **Effect Refs:**


    - **Event:** retry_start

    - **From:** RETRY

    - **Guard:** 1 == 1

    - **Priority:** 1

    - **Rule Ids:**
      1. B3


    - **Timing Ref:** T2

    - **To:** BURST

    - **Verification Required:** true



### Control Model Kind

fsm_datapath

### Corner Cases

1. High-priority request asserted on the exact cycle a burst completes.
2. Response error occurring simultaneously with retry limit exhaustion.
3. Backpressure via cache_ready deassertion while in BURST state.
4. Rapid back-to-back requests with alternating priorities.

### Coverage Obligations

- **Item 1**
  - **Description:** Verify reset state across all outputs.

  - **Tag:** reset

- **Item 2**
  - **Description:** Verify successful entry into burst transfer state.

  - **Tag:** burst

- **Item 3**
  - **Description:** Verify high-priority request interruption.

  - **Tag:** priority

- **Item 4**
  - **Description:** Verify fault assertion upon retry limit breach.

  - **Tag:** fault


### Datapath Rules

- **D1**
  - **Kind:** arithmetic

  - **Rule:** burst_cnt decrements when cache_ready and resp_ack are asserted during BURST state.

  - **Rule Ids:**
    1. B5


  - **State Variable Ids:**
    1. SV1


  - **Verification Required:** true

- **D2**
  - **Kind:** compare

  - **Rule:** retry_cnt reaches retry_limit to trigger fault condition.

  - **Rule Ids:**
    1. B4


  - **State Variable Ids:**
    1. SV2


  - **Verification Required:** true


### Description

Flash recorder direct-mapped cache controller managing burst data transfers with timeout, retry tracking, and high-priority request preemption.

### Difficulty

intermediate

### Error Handling

- **Fault Event:** Exceeding retry_limit sets fault_out to 1 and moves to FAULT state.
- **Recovery:** Requires external synchronous reset (rst_n) to clear fault state.

### Executable Contract

- **Behavior:**
  - **Architecture:**
    1. FSM Controller tracking transaction phases (IDLE, BURST, INTERRUPTED, RETRY).
    2. Burst and Retry Counter datapath managing transfer lengths and retry ceilings.
    3. Priority Arbiter intercepting ongoing bursts upon receiving high-priority requests.

  - **Behavior Tables:**
    - **BT1**
      - **Inputs:**
        - **Req prio:** 0
        - **Req valid:** 1


      - **Next State:** BURST

      - **Outputs:**
        - **Cache act:** 1
        - **State dbg:** 1


      - **Transition Id:** F1


  - **Corner Cases:**
    1. High-priority request asserted on the exact cycle a burst completes.
    2. Response error occurring simultaneously with retry limit exhaustion.
    3. Backpressure via cache_ready deassertion while in BURST state.
    4. Rapid back-to-back requests with alternating priorities.

  - **Design Invariants:**

  - **Expected Behaviour:**

  - **Functional Constraints:**

  - **Output Contracts:**
    - **Ack out:**
      - **Active:** 1 when burst completes successfully
      - **Idle:** 0
      - **Invalid:** 0
      - **Reset:** 0
      - **Source Refs:**
        1. F5

      - **Stall:** hold

    - **Burst cnt:**
      - **Active:** decrements per valid handshake
      - **Idle:** 0
      - **Invalid:** 0
      - **Reset:** 0
      - **Source Refs:**
        1. SV1

      - **Stall:** hold

    - **Cache act:**
      - **Active:** 1 during BURST state
      - **Idle:** 0
      - **Invalid:** 0
      - **Reset:** 0
      - **Source Refs:**
        1. F1
        2. F3

      - **Stall:** hold

    - **Fault out:**
      - **Active:** 1 when retry limit exceeded
      - **Idle:** 0
      - **Invalid:** 0
      - **Reset:** 0
      - **Source Refs:**
        1. F6

      - **Stall:** hold

    - **Retry out:**
      - **Active:** 1 when entering retry state
      - **Idle:** 0
      - **Invalid:** 0
      - **Reset:** 0
      - **Source Refs:**
        1. F4

      - **Stall:** hold

    - **State dbg:**
      - **Active:** encodes current FSM state
      - **Idle:** 0
      - **Invalid:** 0
      - **Reset:** 0
      - **Source Refs:**
        1. controlFsm

      - **Stall:** hold


  - **Protocol Rules:**

  - **Timing Requirements:**
    1. Inputs sampled on posedge clk; state transitions occur next cycle.; id: T1
    2. Outputs update combinationally or on registered edges with zero combinatorial hazards.; id: T2


- **Category:** rtl_design
- **Compiler Version:** canonical-contract-v1
- **Contract Hash:** 1f9rrcf
- **Difficulty:** intermediate
- **Interface:**
  - **Clock:**
    - **Edge:** posedge
    - **Signal:** clk

  - **Fixed Constants:**
    - **ST_IDLE**
      - **Description:** FSM Idle state

      - **Signed:** false

      - **Value:** 0

      - **Width:** 2

    - **ST_BURST**
      - **Description:** FSM Burst transfer state

      - **Signed:** false

      - **Value:** 1

      - **Width:** 2

    - **ST_INTERRUPT**
      - **Description:** FSM High-priority interruption state

      - **Signed:** false

      - **Value:** 2

      - **Width:** 2

    - **ST_RETRY**
      - **Description:** FSM Retry state

      - **Signed:** false

      - **Value:** 3

      - **Width:** 2


  - **Parameters:**
    - **TAG_WIDTH**
      - **Description:** Width of cache tag vector

      - **Max:** 8

      - **Min:** 2

      - **Value:** 4

    - **BURST_LEN**
      - **Description:** Burst transfer length

      - **Max:** 16

      - **Min:** 2

      - **Value:** 4


  - **Ports:**
    - **clk**
      - **Description:** System clock

      - **Direction:** input

      - **Width:** 1

    - **rst_n**
      - **Description:** Synchronous active-low reset

      - **Direction:** input

      - **Width:** 1

    - **req_valid**
      - **Description:** Cache request valid

      - **Direction:** input

      - **Width:** 1

    - **req_prio**
      - **Description:** High-priority request flag

      - **Direction:** input

      - **Width:** 1

    - **req_tag**
      - **Description:** Cache tag identifier

      - **Direction:** input

      - **Width:** TAG_WIDTH

    - **retry_limit**
      - **Description:** Maximum allowed retries

      - **Direction:** input

      - **Width:** 2

    - **cache_ready**
      - **Description:** Downstream memory ready

      - **Direction:** input

      - **Width:** 1

    - **resp_ack**
      - **Description:** Memory response acknowledge

      - **Direction:** input

      - **Width:** 1

    - **resp_err**
      - **Description:** Memory response error flag

      - **Direction:** input

      - **Width:** 1

    - **ack_out**
      - **Description:** Controller transaction complete

      - **Direction:** output

      - **Width:** 1

    - **retry_out**
      - **Description:** Controller initiating retry

      - **Direction:** output

      - **Width:** 1

    - **fault_out**
      - **Description:** Unrecoverable fault or max retry exceeded

      - **Direction:** output

      - **Width:** 1

    - **cache_act**
      - **Description:** Cache active indicator

      - **Direction:** output

      - **Width:** 1

    - **burst_cnt**
      - **Description:** Remaining burst transfer count

      - **Direction:** output

      - **Width:** 4

    - **state_dbg**
      - **Description:** FSM state debug indicator

      - **Direction:** output

      - **Width:** 2


  - **Reset:**
    - **Active:** 0
    - **Kind:** synchronous
    - **Signal:** rst_n

  - **Reset Behavior:**


- **Module Name:** flash_cache_ctrl
- **Scenarios:**
  1. S1: Reset release and transition from IDLE to BURST upon valid request.
  2. S2: Burst transfer interrupted by higher-priority request (req_prio=1).
  3. S3: Response error handling leading to retry state and counter increment.
  4. S4: Max retry exhaustion leading to fault output assertion.

- **Schema Version:** 1
- **Timing Semantics:** explicit-edge-v2
- **Timing Semantics Version:** 2
- **Verification Checks:**
  - **check_reset**
    - **Antecedent:**
      - **Cache ready:** 0
      - **Req prio:** 0
      - **Req tag:** 0
      - **Req valid:** 0
      - **Resp ack:** 0
      - **Resp err:** 0
      - **Retry limit:** 3
      - **Rst n:** 0


    - **Delay Cycles:** 0

    - **Expected:**
      - **Ack out:** 0
      - **Burst cnt:** 0
      - **Cache act:** 0
      - **Fault out:** 0
      - **Retry out:** 0
      - **State dbg:** 0


    - **Expected Phases:**


    - **Expected Timings:**
      - **Ack out:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **Burst cnt:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **Cache act:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **Fault out:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **Retry out:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **State dbg:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge



    - **Hold Cycles:** 1

    - **Observations:**
      - **Item 1**
        - **Delay Cycles:** 0

        - **Expected:**
          - **Ack out:** 0
          - **Burst cnt:** 0
          - **Cache act:** 0
          - **Fault out:** 0
          - **Retry out:** 0
          - **State dbg:** 0


        - **Expected Phases:**
          - **Ack out:** post_edge
          - **Burst cnt:** post_edge
          - **Cache act:** post_edge
          - **Fault out:** post_edge
          - **Retry out:** post_edge
          - **State dbg:** post_edge


        - **Explicit Timing:** true

        - **Hold Cycles:** 1



    - **Repeat Cycles:** 1

    - **Sample Phase:** post_edge

    - **Timing Semantics:** explicit-edge-v2

    - **Timing Semantics Version:** 2

  - **check_burst_start**
    - **Antecedent:**
      - **Cache ready:** 1
      - **Req prio:** 0
      - **Req tag:** 1
      - **Req valid:** 1
      - **Resp ack:** 1
      - **Resp err:** 0
      - **Retry limit:** 3
      - **Rst n:** 1


    - **Delay Cycles:** 0

    - **Expected:**
      - **Cache act:** 1
      - **State dbg:** 1


    - **Expected Phases:**


    - **Expected Timings:**
      - **Cache act:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **State dbg:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge



    - **Hold Cycles:** 1

    - **Observations:**
      - **Item 1**
        - **Delay Cycles:** 0

        - **Expected:**
          - **Cache act:** 1
          - **State dbg:** 1


        - **Expected Phases:**
          - **Cache act:** post_edge
          - **State dbg:** post_edge


        - **Explicit Timing:** true

        - **Hold Cycles:** 1



    - **Repeat Cycles:** 1

    - **Sample Phase:** post_edge

    - **Timing Semantics:** explicit-edge-v2

    - **Timing Semantics Version:** 2

  - **check_interrupt**
    - **Antecedent:**
      - **Cache ready:** 1
      - **Req prio:** 1
      - **Req tag:** 2
      - **Req valid:** 1
      - **Resp ack:** 1
      - **Resp err:** 0
      - **Retry limit:** 3
      - **Rst n:** 1


    - **Delay Cycles:** 0

    - **Expected:**
      - **Cache act:** 1
      - **State dbg:** 2


    - **Expected Phases:**


    - **Expected Timings:**
      - **Cache act:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **State dbg:**
        - **Delay Cycles:** 0
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge



    - **Hold Cycles:** 1

    - **Observations:**
      - **Item 1**
        - **Delay Cycles:** 0

        - **Expected:**
          - **Cache act:** 1
          - **State dbg:** 2


        - **Expected Phases:**
          - **Cache act:** post_edge
          - **State dbg:** post_edge


        - **Explicit Timing:** true

        - **Hold Cycles:** 1



    - **Repeat Cycles:** 1

    - **Sample Phase:** post_edge

    - **Timing Semantics:** explicit-edge-v2

    - **Timing Semantics Version:** 2

  - **check_fault**
    - **Antecedent:**
      - **Cache ready:** 1
      - **Req prio:** 0
      - **Req tag:** 0
      - **Req valid:** 0
      - **Resp ack:** 0
      - **Resp err:** 1
      - **Retry limit:** 0
      - **Rst n:** 1


    - **Delay Cycles:** 1

    - **Expected:**
      - **Fault out:** 1
      - **Retry out:** 1


    - **Expected Phases:**


    - **Expected Timings:**
      - **Fault out:**
        - **Delay Cycles:** 1
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge

      - **Retry out:**
        - **Delay Cycles:** 1
        - **Hold Cycles:** 1
        - **Sample Phase:** post_edge



    - **Hold Cycles:** 1

    - **Observations:**
      - **Item 1**
        - **Delay Cycles:** 1

        - **Expected:**
          - **Fault out:** 1
          - **Retry out:** 1


        - **Expected Phases:**
          - **Fault out:** post_edge
          - **Retry out:** post_edge


        - **Explicit Timing:** true

        - **Hold Cycles:** 1



    - **Repeat Cycles:** 1

    - **Sample Phase:** post_edge

    - **Timing Semantics:** explicit-edge-v2

    - **Timing Semantics Version:** 2



### Fixed Constants

- **ST_IDLE**
  - **Description:** FSM Idle state

  - **Signed:** false

  - **Value:** 0

  - **Width:** 2

- **ST_BURST**
  - **Description:** FSM Burst transfer state

  - **Signed:** false

  - **Value:** 1

  - **Width:** 2

- **ST_INTERRUPT**
  - **Description:** FSM High-priority interruption state

  - **Signed:** false

  - **Value:** 2

  - **Width:** 2

- **ST_RETRY**
  - **Description:** FSM Retry state

  - **Signed:** false

  - **Value:** 3

  - **Width:** 2


### Module Name

flash_cache_ctrl

### Output Contracts

- **Ack out:**
  - **Active:** 1 when burst completes successfully
  - **Idle:** 0
  - **Invalid:** 0
  - **Reset:** 0
  - **Source Refs:**
    1. F5

  - **Stall:** hold

- **Burst cnt:**
  - **Active:** decrements per valid handshake
  - **Idle:** 0
  - **Invalid:** 0
  - **Reset:** 0
  - **Source Refs:**
    1. SV1

  - **Stall:** hold

- **Cache act:**
  - **Active:** 1 during BURST state
  - **Idle:** 0
  - **Invalid:** 0
  - **Reset:** 0
  - **Source Refs:**
    1. F1
    2. F3

  - **Stall:** hold

- **Fault out:**
  - **Active:** 1 when retry limit exceeded
  - **Idle:** 0
  - **Invalid:** 0
  - **Reset:** 0
  - **Source Refs:**
    1. F6

  - **Stall:** hold

- **Retry out:**
  - **Active:** 1 when entering retry state
  - **Idle:** 0
  - **Invalid:** 0
  - **Reset:** 0
  - **Source Refs:**
    1. F4

  - **Stall:** hold

- **State dbg:**
  - **Active:** encodes current FSM state
  - **Idle:** 0
  - **Invalid:** 0
  - **Reset:** 0
  - **Source Refs:**
    1. controlFsm

  - **Stall:** hold


### Parameters

- **TAG_WIDTH**
  - **Description:** Width of cache tag vector

  - **Max:** 8

  - **Min:** 2

  - **Value:** 4

- **BURST_LEN**
  - **Description:** Burst transfer length

  - **Max:** 16

  - **Min:** 2

  - **Value:** 4


### Required Ports

- **clk**
  - **Description:** System clock

  - **Dir:** input

  - **Polarity:** pos

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** edge-aligned

  - **Width:** 1

- **rst_n**
  - **Description:** Synchronous active-low reset

  - **Dir:** input

  - **Polarity:** low

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** edge-aligned

  - **Width:** 1

- **req_valid**
  - **Description:** Cache request valid

  - **Dir:** input

  - **Polarity:** high

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** 1

- **req_prio**
  - **Description:** High-priority request flag

  - **Dir:** input

  - **Polarity:** high

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** 1

- **req_tag**
  - **Description:** Cache tag identifier

  - **Dir:** input

  - **Polarity:** none

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** TAG_WIDTH

- **retry_limit**
  - **Description:** Maximum allowed retries

  - **Dir:** input

  - **Polarity:** none

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** 2

- **cache_ready**
  - **Description:** Downstream memory ready

  - **Dir:** input

  - **Polarity:** high

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** 1

- **resp_ack**
  - **Description:** Memory response acknowledge

  - **Dir:** input

  - **Polarity:** high

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** 1

- **resp_err**
  - **Description:** Memory response error flag

  - **Dir:** input

  - **Polarity:** high

  - **Sampling:** posedge

  - **Signed:** false

  - **Timing:** setup/hold

  - **Width:** 1

- **ack_out**
  - **Description:** Controller transaction complete

  - **Dir:** output

  - **Polarity:** high

  - **Sampling:** post_edge

  - **Signed:** false

  - **Timing:** combinational from state

  - **Width:** 1

- **retry_out**
  - **Description:** Controller initiating retry

  - **Dir:** output

  - **Polarity:** high

  - **Sampling:** post_edge

  - **Signed:** false

  - **Timing:** combinational from state

  - **Width:** 1

- **fault_out**
  - **Description:** Unrecoverable fault or max retry exceeded

  - **Dir:** output

  - **Polarity:** high

  - **Sampling:** post_edge

  - **Signed:** false

  - **Timing:** combinational from state

  - **Width:** 1

- **cache_act**
  - **Description:** Cache active indicator

  - **Dir:** output

  - **Polarity:** high

  - **Sampling:** post_edge

  - **Signed:** false

  - **Timing:** combinational from state

  - **Width:** 1

- **burst_cnt**
  - **Description:** Remaining burst transfer count

  - **Dir:** output

  - **Polarity:** none

  - **Sampling:** post_edge

  - **Signed:** false

  - **Timing:** registered

  - **Width:** 4

- **state_dbg**
  - **Description:** FSM state debug indicator

  - **Dir:** output

  - **Polarity:** none

  - **Sampling:** post_edge

  - **Signed:** false

  - **Timing:** registered

  - **Width:** 2


### Reset

- **Active:** 0
- **Kind:** synchronous
- **Signal:** rst_n

### Reset Behavior

Synchronous active-low reset (rst_n). Sets FSM to IDLE, clears burst_cnt to 0, retry_cnt to 0, ack_out, retry_out, fault_out, and cache_act to 0.

### Scenario Contract

- **S1**
  - **Coverage Tags:**
    1. reset
    2. burst


  - **Rationale:** Proves transition from IDLE to BURST

  - **Requirement Ids:**
    1. B1


  - **Steps:**
    - **Item 1**
      - **Delay Cycles:** 0

      - **Drive:**
        - **Cache ready:** 0
        - **Req prio:** 0
        - **Req tag:** 0
        - **Req valid:** 0
        - **Resp ack:** 0
        - **Resp err:** 0
        - **Retry limit:** 3
        - **Rst n:** 0


      - **Expected:**
        - **State dbg:** 0


      - **Hold Cycles:** 1

      - **Repeat Cycles:** 1

      - **Sample Phase:** post_edge

    - **Item 2**
      - **Delay Cycles:** 0

      - **Drive:**
        - **Cache ready:** 1
        - **Req prio:** 0
        - **Req tag:** 1
        - **Req valid:** 1
        - **Resp ack:** 1
        - **Resp err:** 0
        - **Retry limit:** 3
        - **Rst n:** 1


      - **Expected:**
        - **Cache act:** 1
        - **State dbg:** 1


      - **Hold Cycles:** 1

      - **Repeat Cycles:** 1

      - **Sample Phase:** post_edge



  - **Visibility:** publicGraded

- **S2**
  - **Coverage Tags:**
    1. priority


  - **Rationale:** Proves immediate preemption on req_prio

  - **Requirement Ids:**
    1. B2


  - **Steps:**
    - **Item 1**
      - **Delay Cycles:** 0

      - **Drive:**
        - **Cache ready:** 1
        - **Req prio:** 1
        - **Req tag:** 2
        - **Req valid:** 1
        - **Resp ack:** 1
        - **Resp err:** 0
        - **Retry limit:** 3
        - **Rst n:** 1


      - **Expected:**
        - **State dbg:** 2


      - **Hold Cycles:** 1

      - **Repeat Cycles:** 1

      - **Sample Phase:** post_edge



  - **Visibility:** publicGraded

- **S3**
  - **Coverage Tags:**
    1. fault


  - **Rationale:** Proves fault output when retries exhausted

  - **Requirement Ids:**
    1. B4


  - **Steps:**
    - **Item 1**
      - **Delay Cycles:** 1

      - **Drive:**
        - **Cache ready:** 1
        - **Req prio:** 0
        - **Req tag:** 0
        - **Req valid:** 0
        - **Resp ack:** 0
        - **Resp err:** 1
        - **Retry limit:** 0
        - **Rst n:** 1


      - **Expected:**
        - **Fault out:** 1


      - **Hold Cycles:** 1

      - **Repeat Cycles:** 1

      - **Sample Phase:** post_edge



  - **Visibility:** publicGraded


### Scenario Coverage

- **S1**
  - **Check Ids:**
    1. check_burst_start


  - **Datapath Rule Ids:**
    1. D1


  - **End State:** BURST

  - **Rule Ids:**
    1. B1


  - **Start State:** IDLE

  - **State Variable Ids:**
    1. SV1


  - **Transition Ids:**
    1. F1


- **S2**
  - **Check Ids:**
    1. check_interrupt


  - **Datapath Rule Ids:**


  - **End State:** INTERRUPTED

  - **Rule Ids:**
    1. B2


  - **Start State:** IDLE

  - **State Variable Ids:**


  - **Transition Ids:**
    1. F2


- **S3**
  - **Check Ids:**
    1. check_fault


  - **Datapath Rule Ids:**
    1. D2


  - **End State:** RETRY

  - **Rule Ids:**
    1. B4


  - **Start State:** BURST

  - **State Variable Ids:**
    1. SV2


  - **Transition Ids:**
    1. F6



### State Variables

- **SV1**
  - **Range:**
    1. 0
    2. 15


  - **Reset:** 0

  - **Signed:** false

  - **Updates:**
    - **U1**
      - **Operation:** set

      - **Transition Ids:**
        1. F1
        2. F2


      - **Value:** BURST_LEN

    - **D1**
      - **Operation:** decrement

      - **Transition Ids:**


      - **Value:** burst_cnt - 1



  - **Width:** 4

- **SV2**
  - **Range:**
    1. 0
    2. 3


  - **Reset:** 0

  - **Signed:** false

  - **Updates:**
    - **U2**
      - **Operation:** increment

      - **Transition Ids:**
        1. F4


      - **Value:** retry_cnt + 1



  - **Width:** 2


### Task Kind

rtl_design

### Timing Requirements

1. Inputs sampled on posedge clk; state transitions occur next cycle.; id: T1
2. Outputs update combinationally or on registered edges with zero combinatorial hazards.; id: T2

### Timing Semantics

explicit-edge-v2

### Timing Semantics Version

2

### Title

Spacecraft Flash Recorder Direct-Mapped Cache Controller

### Topic Concept

Direct-mapped cache controller for spacecraft mass-memory flash recorders supporting retry limits, burst transfers, and preemption by high-priority requests.

### Verification Checks

- **check_reset**
  - **Antecedent:**
    - **Cache ready:** 0
    - **Req prio:** 0
    - **Req tag:** 0
    - **Req valid:** 0
    - **Resp ack:** 0
    - **Resp err:** 0
    - **Retry limit:** 3
    - **Rst n:** 0


  - **Delay Cycles:** 0

  - **Expected:**
    - **Ack out:** 0
    - **Burst cnt:** 0
    - **Cache act:** 0
    - **Fault out:** 0
    - **Retry out:** 0
    - **State dbg:** 0


  - **Expected Timings:**
    - **Ack out:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **Burst cnt:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **Cache act:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **Fault out:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **Retry out:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **State dbg:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge



  - **Hold Cycles:** 1

  - **Timing Semantics:** explicit-edge-v2

  - **Timing Semantics Version:** 2

- **check_burst_start**
  - **Antecedent:**
    - **Cache ready:** 1
    - **Req prio:** 0
    - **Req tag:** 1
    - **Req valid:** 1
    - **Resp ack:** 1
    - **Resp err:** 0
    - **Retry limit:** 3
    - **Rst n:** 1


  - **Delay Cycles:** 0

  - **Expected:**
    - **Cache act:** 1
    - **State dbg:** 1


  - **Expected Timings:**
    - **Cache act:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **State dbg:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge



  - **Hold Cycles:** 1

  - **Timing Semantics:** explicit-edge-v2

  - **Timing Semantics Version:** 2

- **check_interrupt**
  - **Antecedent:**
    - **Cache ready:** 1
    - **Req prio:** 1
    - **Req tag:** 2
    - **Req valid:** 1
    - **Resp ack:** 1
    - **Resp err:** 0
    - **Retry limit:** 3
    - **Rst n:** 1


  - **Delay Cycles:** 0

  - **Expected:**
    - **Cache act:** 1
    - **State dbg:** 2


  - **Expected Timings:**
    - **Cache act:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **State dbg:**
      - **Delay Cycles:** 0
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge



  - **Hold Cycles:** 1

  - **Timing Semantics:** explicit-edge-v2

  - **Timing Semantics Version:** 2

- **check_fault**
  - **Antecedent:**
    - **Cache ready:** 1
    - **Req prio:** 0
    - **Req tag:** 0
    - **Req valid:** 0
    - **Resp ack:** 0
    - **Resp err:** 1
    - **Retry limit:** 0
    - **Rst n:** 1


  - **Delay Cycles:** 1

  - **Expected:**
    - **Fault out:** 1
    - **Retry out:** 1


  - **Expected Timings:**
    - **Fault out:**
      - **Delay Cycles:** 1
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge

    - **Retry out:**
      - **Delay Cycles:** 1
      - **Hold Cycles:** 1
      - **Sample Phase:** post_edge



  - **Hold Cycles:** 1

  - **Timing Semantics:** explicit-edge-v2

  - **Timing Semantics Version:** 2


### Verification Scenarios

1. S1: Reset release and transition from IDLE to BURST upon valid request.
2. S2: Burst transfer interrupted by higher-priority request (req_prio=1).
3. S3: Response error handling leading to retry state and counter increment.
4. S4: Max retry exhaustion leading to fault output assertion.


## Recorded test outcomes

7/7 recorded tests passed

- Normal Burst Start: passed
- Priority Interruption: passed
- Fault Assertion: passed
- check_reset: passed
- check_burst_start: passed
- check_interrupt: passed
- check_fault: passed

## Repository contents

- `design.sv` — saved student source
- `testbench.sv` — saved student source
- Waveform was not saved in this historical record

> Private graders, reference solutions, hidden vectors and credentials are never published.
