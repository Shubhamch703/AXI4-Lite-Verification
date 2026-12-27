# Protocol assertion reference

21 concurrent assertions were implemented in the supplied assertions module. They are sampled at the rising edge of ACLK; most are disabled during active-low reset. The following is an inventory of the implemented checks, not a claim that every assertion was independently validated.

| Group | Assertion labels | Rule | Count |
|---|---|---|---:|
| VALID stability | awvalid_stable, wvalid_stable, bvalid_stable, arvalid_stable, rvalid_stable | If VALID is high and READY is low, VALID remains high on the next edge | 5 |
| Payload stability | aw_payload_stable, w_payload_stable, b_payload_stable, ar_payload_stable, r_payload_stable | Hold the channel payload across a stalled cycle | 5 |
| Response prerequisites | b_dependency, r_dependency | BVALID requires prior AW and W handshakes; RVALID requires prior AR handshake | 2 |
| Response encoding | bresp_legal, rresp_legal | Only OKAY (00), SLVERR (10), DECERR (11) allowed when VALID is high | 2 |
| Reset | reset_valid | All five VALID signals sampled low during reset | 1 |
| Handshake X/Z | unknown_check | No X/Z in VALID/READY controls outside reset | 1 |
| Payload X/Z | aw_payload_check, w_payload_check, b_payload_check, ar_payload_check, r_payload_check | No X/Z in relevant payload when the channel VALID is high | 5 |
| **Total** | | | **21** |

## Representative properties

> From the implemented assertion style, using interface instance vif.

```systemverilog
assert property (@(posedge vif.ACLK) disable iff (!vif.ARESETn)
  (vif.AWVALID && !vif.AWREADY) |=> vif.AWVALID);

assert property (@(posedge vif.ACLK) disable iff (!vif.ARESETn)
  (vif.RVALID && !vif.RREADY) |=> $stable({vif.RDATA,vif.RRESP}));

assert property (@(posedge vif.ACLK) disable iff (!vif.ARESETn)
  vif.BVALID |-> (aw_received && w_received));

assert property (@(posedge vif.ACLK) disable iff (!vif.ARESETn)
  vif.BVALID |-> (vif.BRESP inside {2'b00,2'b10,2'b11}));
```

## Payloads checked

- AW: AWADDR, AWPROT
- W: WDATA, WSTRB
- B: BRESP
- AR: ARADDR, ARPROT
- R: RDATA, RRESP

## Observed bug detection

The illegal BRESP mutation produced 38 bresp_legal failures. The scoreboard also found 38 incorrect responses, and the covergroup reported an illegal EXOKAY bin. SLVERR is a legal encoding, so the separate SLVERR mutation is a scoreboard issue for the defined DUT behavior, not a response-legality assertion violation.

## Scope and limits

Dependency tracking uses single pending flags, appropriate for the serialized stimulus, not arbitrary queues of outstanding requests. Stability properties need actual VALID-high/READY-low cycles; these were not comprehensively covered or separately mutation-tested. The X/Z checks enforce the testbench's strict known-value policy, which may be stronger than generic bus requirements for unused bytes or error-response read data. The scoreboard skips read-data comparison for invalid addresses. Assertion presence does not establish non-vacuous coverage for every property.
