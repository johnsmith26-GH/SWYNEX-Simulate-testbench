# SWYNEX Task 3: Simulate testbench
Simulated digital controller. All data is fictional/synthetic.

## Workflow
`data/practice-data.csv` → `tb/tb_controller.v` drives `rtl/controller.v` → `results/`

## Setup and run
Tool: Icarus Verilog 12.0. Install with `sudo apt install iverilog`, then run `sh run.sh`.
View `results/wave.vcd` in GTKWave if wanted.

## Results
![Waveform](results/waveform.png)

Practice data: 16/16 pass. Five validation cases are in `results/validation-report.csv`, with logs beside it.

## Assumptions and decisions
- No earlier task output was used, so a baseline was reconstructed from the data: `out = ~reset & enable & input_a & input_b`.
- The design is combinational because the data has no clock. Reset is active high with priority.
- Each vector is held for 10 ns.
- Blank or non-binary fields are rejected, never defaulted.
- `data/synthetic-*.csv` are synthetic files made to test error handling.

## Limitations
- No clock, so no sequential or timing behaviour is verified.
- Functional simulation only: no synthesis or gate-level checks.
- Expected values come from the supplied file; the design was inferred from that same file, so passing shows consistency, not independent correctness against a specification.
- The parser expects six comma-separated fields without quotes, and short lines.
