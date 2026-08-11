# Adaptive Event Interrupt Coalescer (PCR-EVT-002)

Portable SystemVerilog implementation of the frozen AEF-2 coalescer PCR. Run from any directory:

```bash
bash verification/scripts/run-verification.sh
```

The command builds with Verilator, executes deterministic default and non-power-of-two FIFO tests, writes `waves/evt_coalescer.vcd`, and directly prints `ATLAS_PCR_TO_PR_PUBLIC_PASS` on success.
