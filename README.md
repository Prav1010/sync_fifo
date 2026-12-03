# Synchronous FIFO

Parameterized single-clock FIFO in Verilog with full/empty flags and a self-checking testbench.

## Verification
Simulated in Vivado 2023.1 (XSim). The testbench checks data and full/empty flags
for fill, overflow, drain, underflow, simultaneous and random read/write.
Result: ALL TESTS PASSED
