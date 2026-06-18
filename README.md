# ENGG*4560 — DE1-SoC AES-128 Hardware Coprocessor (HPS-FPGA SoC)

Embedded system-on-chip project for **ENGG\*4560 Embedded System Design** (University of Guelph):
a custom **AES-128 encryption coprocessor** implemented in the FPGA fabric of an **Intel DE1-SoC**
(Cyclone V) and driven from **embedded Linux running on the HPS** (ARM Cortex-A9), over the
Avalon / HPS-to-FPGA lightweight bridge.

## Architecture

```
  Embedded Linux (HPS / ARM Cortex-A9)
        main.c  ──mmap(/dev/mem)──►  Lightweight HPS-to-FPGA bridge
                                            │  (Avalon-MM)
                                     my_aes_ip  (Avalon wrapper)
                                            │
                                  my_aes128_coprocessor  (AES-128 in Verilog)
        Cyclone V FPGA fabric, on the DE1-SoC GHRD (ghrd_top)
```

- **`my_aes128_coprocessor.v`** — the AES-128 datapath in Verilog
- **`my_aes_ip.v`** + **`my_aes_ip_hw.tcl`** — Avalon-MM memory-mapped wrapper, packaged as a custom
  Qsys (Platform Designer) component
- **`ghrd_top.v`** — top-level wiring the coprocessor into the Golden Hardware Reference Design
- **`soc_system.qsys` / `project.qsys`** — the Qsys system (HPS + bridges + coprocessor + PIO)
- **`main.c`** — Linux userspace app that mmaps the FPGA registers and talks to the coprocessor
  (and drives the board LEDs over the bridge)
- **`soc_system.sof`** — the compiled FPGA bitstream

## Layout

| Folder | Contents |
|---|---|
| `PROJECT/` | Working project (HDL, Qsys, software, constraints, bitstream) |
| `FINAL_DEMO/` | Final demo version of the same project |

## Tools / target

Intel Quartus Prime + Platform Designer (Qsys), Verilog, ARM cross-compiled C on embedded Linux,
Intel **DE1-SoC** (Cyclone V SoC FPGA).

> Quartus build databases (`db/`, `incremental_db/`, `output_files/`), generated IP submodules, and
> large auto-generated reports (`.sta.rpt`, `.svd`, `.regmap`) have been removed. The HDL, Qsys
> system, software, constraints, and the compiled `.sof` bitstream are kept — enough to understand,
> regenerate, and reprogram the design.

---
B.Eng., University of Guelph
