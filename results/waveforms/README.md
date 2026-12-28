# Waveform evidence

The supplied EPWave screenshot `read_write_partial_strobe.png` is an earlier captured simulation view, not a newly generated waveform or the final 1021-pair run. It shows AW/W/B and AR/R channel activity, OKAY responses, and full, partial and zero write strobes.

Example visible in the screenshot: AWADDR 0x1C, WDATA 0xB5B2A954, WSTRB 0xA; the later read of 0x1C returns 0xB500A900, consistent with a partial-byte write to an initially zero word.

