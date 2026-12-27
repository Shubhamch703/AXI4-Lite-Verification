# Waveform evidence

The supplied EPWave screenshot `read_write_partial_strobe.png` is an earlier captured simulation view, not a newly generated waveform or the final 1021-pair run. It shows AW/W/B and AR/R channel activity, OKAY responses, and full, partial and zero write strobes.

Example visible in the screenshot: AWADDR 0x1C, WDATA 0xB5B2A954, WSTRB 0xA; the later read of 0x1C returns 0xB500A900, consistent with a partial-byte write to an initially zero word.

## Optional additional captures from EPWave

- `reset.png`: reset assertion/deassertion and all five VALID signals.
- `write_transaction.png`: zoomed view of AW/W handshakes and B response.
- `read_transaction.png`: zoomed view of AR handshake and R response.
- `partial_write.png`: zoomed view of WSTRB and readback.
- `invalid_address.png`: capture a directed address >= 0x40 and DECERR (11).

No reset or invalid-address screenshot was available in the supplied evidence. Add real captures if desired; do not use illustrative waveforms as simulation evidence.
