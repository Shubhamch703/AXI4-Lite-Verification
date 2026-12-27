# RTL bug detection summary

Simulator: Siemens Questa 2025.2 on EDA Playground.
Each mutation run used 16 initialization, 5 directed and 20 constrained-random write/read transaction pairs.
Mutations were applied independently.

| Test | Pairs | Passed | Failed | Functional coverage | Detection |
|---|---:|---:|---:|---:|---|
| Correct RTL (comparison run) | 41 | 41 | 0 | 68.92% | No scoreboard failures |
| Ignore WSTRB | 41 | 29 | 12 | 68.92% | Scoreboard: read data mismatch |
| Return SLVERR on legal addresses | 41 | 1 | 40 | 61.23% | Scoreboard: response mismatch |
| Return EXOKAY for valid writes | 41 | 3 | 38 | 65.07% | Scoreboard, SVA, illegal bin |

**Mutations detected: 3/3.** The number of failing transaction pairs is not the number of distinct RTL defects.

## Reproduction

Start from the original RTL and remove previous bug flags before each run.
Set the random count to 20.

1. Compile with `+define+INJECT_WSTRB_BUG`. The DUT writes all bytes rather than honoring WSTRB. The reference memory preserves unselected bytes.
2. Compile with `+define+INJECT_BRESP_ERR`. The DUT returns SLVERR on in-range read/write accesses. SLVERR is legal AXI4-Lite encoding, but it differs from the expected OKAY behavior for this DUT.
3. Remove both flags. In the successful-write response branch only, replace `bresp <= RESP_OKAY;` with `bresp <= 2'b01;`. Leave reset and invalid-address response assignments unchanged. Restore the original statement afterwards.

The third mutation produced 38 observed `bresp_legal` assertion failures, 38 scoreboard write-response failures, and 3 illegal-bin diagnostic messages. The diagnostic message count is not the total hit count. All 41 read-response checks passed; 39 read-data checks passed and 2 invalid-address read-data checks were skipped.

## Evidence and limitations

The WSTRB and SLVERR logs are supplied excerpts, not complete simulator transcripts. The illegal BRESP log is preserved from the supplied attachment. These runs demonstrate sensitivity to the three injected defects, not proof of detection of every possible bug.
