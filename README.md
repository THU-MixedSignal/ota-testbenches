# Fully Differential OTA Testbenches

PDK-independent Spectre testbenches and Python analyzers for full verification of a fully differential OTA with CMFB. A deck includes only two files that you supply: `models_corner.scs` (your PDK corner) and `dut_subckt.scs` (your OTA):

```spectre
subckt dut_fd_ota VIP VIN VOCM VCM_FB VOP VON VDD VSS   // VCM_FB: CMFB sense input
```

## Testbenches (`fully_diff/`)

| Deck | Measures |
|---|---|
| `tb_fd_ota_dm_cm_stb` | Loop gain, UGF, PM, GM of the DM and CMFB loops |
| `tb_fd_ota_dc_signoff` | Offset, current/power, output-CM error, temperature drift, ICMR, swing vs. R_L, phase reversal, supply and temperature range |
| `tb_fd_ota_gain_swing` | Swing where loop accuracy holds, `A >= (1-err)/(err*beta)` |
| `tb_fd_ota_cmrr_psrr_noise` | CMRR(f), PSRR±(f), input-referred noise, 1/f corner |
| `tb_fd_ota_cl_zout_gm` | Closed-loop bandwidth and group delay, DM/CM output impedance, input impedance, g_m and linear range |
| `tb_fd_ota_slew_settle` | Slew rate, 0.1 % / 0.01 % settling |
| `tb_fd_ota_thd_fpbw` | THD, HD2/HD3, SFDR, full-power bandwidth |
| `tb_fd_ota_sc_closed_loop` | In a switched-capacitor stage: stability, settling (dynamic vs. static error), noise and device shares |
| `tb_fd_ota_power_ramp` | Power-up/down stability |
| `tb_fd_ota_supply_surge_cmstep` | Supply surge and input CM step |
| `tb_fd_ota_pvt_mc` | Supply × temperature sweep with a saturation audit at every point; batched Monte Carlo |
| `tb_fd_ota_mc_offset` | Monte Carlo mismatch offset |

Analyzers: `fully_diff/analyze_fd_ota.py <deck> <raw>`, `common/tb/analyze_mc.py`, `common/tb/analyze_op_region.py`. Each deck's header lists its parameters; each analyzer's `--help` lists its options. Background and pitfalls: [`docs/`](docs/signoff-testbench-methodology.md).

## Quick start

Run every deck and analyzer against the bundled Verilog-A OTA (`va/`), no PDK needed:

```bash
examples/va_smoke/run_all.sh
```

For your design, put the deck, `models_corner.scs` and `dut_subckt.scs` in one folder:

```bash
spectre +preset=cx -format psfascii -raw raw tb_fd_ota_dm_cm_stb.scs
python3 fully_diff/analyze_fd_ota.py dm_cm_stb raw
```

License: MIT
