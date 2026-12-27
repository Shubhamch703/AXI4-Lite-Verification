# AXI4-Lite verification results

## Final clean RTL run

- 16 directed initialization pairs, 5 directed address tests and 1000 constrained-random pairs.
- 1021/1021 pairs passed; zero scoreboard failures.
- 96.15% functional coverage for the implemented coverage model.
- 100% on all nine individual coverpoints; three cross-coverages remain incomplete.

See baseline reports and the bug detection summary. The 41-pair clean comparison run and the original earlier 36-pair run are retained separately to avoid mixing results.

## Source notes

The final 1021-pair and 41-pair reports were copied from the outputs provided in chat. The original full 1021-pair transcript was not supplied. The earlier 36-pair log and the illegal BRESP log are preserved from the provided text attachments. Two other mutation logs are excerpts. The screenshot comes from the earlier supplied EPWave capture.

## Scope

Coverage refers to this testbench's implemented bins, not exhaustive protocol or code coverage. This environment uses a 16-word memory DUT and serialized write/read pairs. Independent AW/W arrival timing, sustained backpressure and concurrent or multiple outstanding transfers have not been comprehensively verified. The response and partial-write results apply to the tested DUT.

## To complete the evidence folder

Optionally download the full final simulator transcript and full WSTRB and SLVERR mutation logs, and capture separate reset and invalid-address waveforms. Do not replace the existing evidence with invented outputs.
