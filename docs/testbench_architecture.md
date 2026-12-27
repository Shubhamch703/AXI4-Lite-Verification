# Testbench architecture

![Class-based AXI4-Lite testbench](testbench_architecture.png)

## Component roles

| File | Responsibility |
|---|---|
| testbench.sv | Top-level clock/reset, test execution, DUT and assertion instances, waveform dump |
| test.sv | Test configuration and environment launch |
| environment.sv | Creates components, connects virtual interfaces/mailboxes/event, runs concurrent tasks, waits for counts and reports |
| transaction.sv | 20 bus fields, constrained randomization, print and copy methods |
| generator.sv | 16 initialization pairs, 5 directed address-test pairs, then num random pairs |
| driver.sv | Master interface: drives address/data, manages response readiness, signals completion |
| monitor.sv | Passive capture of all five completed handshakes; publishes a transaction pair to scoreboard and coverage |
| scoreboard.sv | Independent 16-word reference memory and data/response comparison |
| coverage.sv | Samples completed pairs, reports functional and cross coverage |
| assertions.sv | Concurrent protocol checks and response dependency tracking |
| axi4_lite_if.sv | Signal declarations and master/slave/monitor modports |
| slave.sv | Maps interface to external slave RTL ports |
| axi4lite_slave.sv | External memory-mapped slave DUT |

## Runtime sequence

1. The top instantiates the DUT and assertion module, generates ACLK, and applies active-low reset.
2. The test configures and starts the environment. Driver initialization sets the master controls inactive, then waits for reset release.
3. The generator allocates a fresh item, puts it in the typed driver mailbox, and waits for drv_done.
4. The driver launches AW, W and B tasks concurrently; after all complete, it launches AR and R tasks. It drives at falling clock edges and detects handshakes at rising edges.
5. The monitor waits for actual VALID/READY handshakes on rising edges with reset deasserted. It assembles the observed write/read pair and publishes it to two separate mailboxes.
6. The scoreboard updates its reference memory according to WSTRB and compares observed read data and response codes. Coverage samples the observed pair, rather than the generator's intended stimulus.
7. The environment waits for the generator and the scoreboard/coverage completion counts before reporting and stopping background processes.

The driver serializes write/read pairs. This allows the simple monitor and reference model to associate channels without transaction IDs or outstanding queues. It is not a general-purpose AXI verification IP.
