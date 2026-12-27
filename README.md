# AXI4-Lite Protocol Verification using SystemVerilog

A modular, self-checking verification environment for a 32-bit AXI4-Lite slave, built using **SystemVerilog without UVM**. The project combines directed tests, constrained-random stimulus, a byte-enable-aware reference model, functional coverage, protocol assertions and intentional RTL fault injection.

| Baseline transaction pairs | Functional coverage | Protocol assertions | Injected defect types detected |
| :---: | :---: | :---: | :---: |
| **1,021 / 1,021 passed** | **96.15%** | **21 implemented** | **3 / 3** |

**Tools:** SystemVerilog · Siemens QuestaSim 2025.2 · EDA Playground · EPWave

## 1. Design under test

The DUT is a memory-mapped AXI4-Lite slave configured with a 32-bit address bus, 32-bit data bus and 16 memory words (64 bytes).

- Five independent AXI4-Lite channels: AW, W, B, AR and R.
- Byte-wise writes controlled by the four-bit WSTRB signal.
- Word-aligned test addresses from `0x00000000` to `0x0000003C`.
- OKAY (`2'b00`) for in-range accesses and DECERR (`2'b11`) for addresses outside the configured memory.
- Active-low reset for the bus control logic; memory is initialized through directed bus transactions.

The slave RTL is sourced from an [external MIT-licensed repository](https://github.com/SandeepGorrepati/axi4lite-uvm-verification). The original contribution of this project is the class-based verification environment, rather than the slave design.

## 2. Testbench architecture

![AXI4-Lite verification architecture](docs/testbench_architecture.png)

| Component | Responsibility |
|---|---|
| Transaction | Defines bus fields, randomization constraints and utility methods. |
| Generator | Produces directed initialization, invalid-address and constrained-random transactions. |
| Driver | Drives master signals through the virtual interface and waits for actual handshakes. |
| Monitor | Passively captures payloads and responses at completed handshakes. |
| Scoreboard | Maintains an independent reference memory, applies byte strobes and compares actual read data and responses. |
| Coverage | Samples observed transactions using nine coverpoints and four crosses. |
| Assertions | Checks protocol behavior at clock edges. |
| Environment and test | Connect components through typed mailboxes, events and virtual interfaces; coordinate reporting and completion. |

Each generated item represents one write followed by one read. The AW, W and B driver tasks run concurrently, then the AR and R tasks run concurrently. The monitor publishes the completed pair to the scoreboard and coverage collector via separate mailboxes.

See [architecture and execution flow](docs/testbench_architecture.md) for details.

## 3. Verification methodology

### Directed testing

- Initialize all 16 memory locations by writing zero with full byte strobes and reading them back.
- Establish a known sentinel, exercise out-of-range writes and verify that the checked valid location remains unchanged.
- Exercise invalid reads, both-invalid address pairs and high-address decoding.

### Constrained-random testing

Generate aligned in-range addresses, full/partial/zero write strobes, representative data patterns, protection fields and randomized response-ready behavior. Exercise same-address and different-address write/read pairs.

The scoreboard predicts memory updates independently of the observed DUT response. For each enabled strobe bit, the corresponding byte is updated in the reference memory. The monitor's observed read data and response codes are then checked against the reference model.

### Protocol checking

The 21 concurrent SystemVerilog assertions cover:

- VALID stability and payload stability on all five channels.
- BVALID and RVALID response prerequisites.
- Legal BRESP and RRESP encodings.
- VALID behavior during reset.
- Unknown (X/Z) handshake controls and active payloads.

See the [verification plan](docs/verification_plan.pdf) and [assertion reference](docs/assertion_reference.md).

## 4. Simulation results

The final clean-RTL regression consists of 16 initialization pairs, five directed address-test pairs and 1,000 constrained-random pairs.

| Metric | Recorded result |
|---|---:|
| Completed and checked transaction pairs | 1,021 |
| Passed | 1,021 |
| Failed | 0 |
| Coverage samples | 1,021 |
| Overall functional coverage | **96.15%** |

### Functional coverage

| Coverpoint / cross | Coverage |
|---|---:|
| AWADDR, ARADDR | 100% each |
| WSTRB, WDATA | 100% each |
| AWPROT, ARPROT | 100% each |
| BRESP, RRESP | 100% each |
| Address relationship | 100% |
| AWADDR × WSTRB | 83.98% |
| WDATA × WSTRB | 81.25% |
| WSTRB × address relationship | 100% |
| AWADDR × ARADDR | 84.77% |
| **Overall** | **96.15%** |

[Scoreboard report](results/baseline/scoreboard_report.txt) · [Coverage report](results/baseline/coverage_report.txt)

### RTL fault injection

Three independent mutations were tested to evaluate whether the verification environment can detect faulty DUT behavior. Each comparison run contained 41 write/read pairs.

| Test configuration | Passed | Failed | Detection mechanism |
|---|---:|---:|---|
| Clean RTL | 41 | 0 | No scoreboard failures |
| WSTRB ignored | 29 | 12 | Scoreboard: read-data mismatch |
| SLVERR on valid accesses | 1 | 40 | Scoreboard: response mismatch |
| Illegal BRESP (EXOKAY) | 3 | 38 | Scoreboard, SVA and illegal coverage bin |

The EXOKAY mutation produced **38 response-legality assertion failures**. SLVERR is a legal protocol encoding; its detection by the scoreboard is based on the expected functionality of this DUT.

See [bug detection summary and reproduction steps](results/bug_injection/bug_detection_summary.md) and the [simulation evidence](results/README.md).

### Waveform evidence

![EPWave capture of read/write transactions and byte strobes](results/waveforms/read_write_partial_strobe.png)

An earlier clean-RTL waveform capture illustrates AW/W/B and AR/R activity, OKAY responses and full, partial and zero write strobes.

## 5. Repository structure

```text
AXI4-Lite-Verification/
├── rtl/
│   ├── axi4lite_slave.sv
│   └── slave.sv
├── tb/
│   ├── axi4_lite_if.sv
│   ├── transaction.sv
│   ├── generator.sv
│   ├── driver.sv
│   ├── monitor.sv
│   ├── scoreboard.sv
│   ├── coverage.sv
│   ├── assertions.sv
│   ├── environment.sv
│   ├── test.sv
│   └── testbench.sv
├── docs/
├── results/
└── README.md
```

## 6. Running the simulation

### EDA Playground (original development flow)

1. Create a SystemVerilog playground and select Siemens Questa 2025.2 (or a compatible simulator supporting classes, constrained randomization, covergroups and SVA).
2. Upload the files from `rtl/` and `tb/` as source tabs. Use `testbench.sv` as the primary testbench file; preserve the include order and ensure that each source is compiled exactly once.
3. If the repository contains directory-qualified includes, adjust them to the flat filenames used in EDA Playground.
4. Set the compile options to `-timescale 1ns/1ns` for the clean run. Remove all mutation defines and restore the normal successful-write response.
5. Set `t0.num = 1000;` in the top-level test. Initialization and directed tests add another 21 pairs.
6. Run the simulation and review scoreboard, assertion diagnostics and functional coverage. Enable **Open EPWave after run** to view the waveform or **Download files after run** to retain the outputs.

The testbench uses VCD dumping. Exact coverage percentages may vary with the random seed and simulator implementation.

### Local Questa (suggested setup)

From the repository root, with the original include-driven compilation structure and basename includes:

```bash
vlib work
vlog -sv -mfcu +incdir+tb +incdir+rtl tb/testbench.sv
vsim -c work.tb_top -do "run -all; quit -f"
```

If files are compiled individually instead, remove duplicate includes and use dependency order. The local commands are a suggested setup; the recorded simulations were run in EDA Playground before the directories were separated.

### Reproducing mutations

Set the random count to 20, enable one defect at a time, and restore the clean RTL between runs.

- WSTRB defect: add `+define+INJECT_WSTRB_BUG` to compile options.
- Response defect: add `+define+INJECT_BRESP_ERR` instead.
- Illegal BRESP defect: temporarily replace the successful-write branch assignment `bresp <= RESP_OKAY;` with `bresp <= 2'b01;` (leave reset and invalid-address handling unchanged).

The expected outcome for a faulty run is a verification failure, rather than a clean pass.

## 7. Scope and limitations

The 96.15% result measures the implemented functional coverage model, not exhaustive AXI4-Lite compliance. The current testbench serializes write/read pairs and does not comprehensively exercise independent AW/W arrival timing, sustained backpressure, concurrent read/write requests, unaligned accesses, or multiple outstanding transfers. The protection fields are randomized and covered, but their semantics are not implemented by the external RTL. Invalid-address read-data comparisons are skipped; response codes are still checked.

The final baseline report is retained as an excerpt, as are the WSTRB and SLVERR mutation reports. The illegal BRESP log and earlier waveform are original supplied simulation artifacts. Three mutation detections demonstrate checker effectiveness for those defects; they do not establish detection of every possible protocol violation.

## 8. Attribution

- **Verification project:** Shubham — B.Tech Electrical Engineering, IIT Gandhinagar.
- **Original RTL:** [SandeepGorrepati/axi4lite-uvm-verification](https://github.com/SandeepGorrepati/axi4lite-uvm-verification) (MIT license). This project uses the slave design, not the upstream UVM testbench.
- **Original license:** Retain the upstream copyright and MIT license notice with the redistributed RTL. The verification code's licensing is a separate choice for this project's author.
