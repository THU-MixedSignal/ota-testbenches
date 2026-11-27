# Amplifier Testbenches

A complete, PDK-independent set of Spectre testbenches for verifying operational amplifiers and OTAs, single-ended and fully differential, with zero-dependency Python analyzers for their PSF ASCII results.

Each deck includes only two files that you supply:

- `models_corner.scs`: your PDK model section, one corner per netlist.
- `dut_subckt.scs`: your amplifier wrapped in a fixed interface.

No `analogLib` cells or foundry names are used. Run with Spectre X (`+preset=cx`) or plain Spectre. Behavioral Verilog-A amplifiers are bundled, so every deck runs out of the box.

## Verification items

21 items in total: 19 apply to single-ended amplifiers and all 21 to fully differential ones.

| # | Category | Item | Single-ended | Fully differential |
|---|---|---|---|---|
| 1 | DC | Systematic offset, supply current/power, output CM error | `tb_ota_dc_signoff` | `tb_fd_ota_dc_signoff` |
| 2 | DC | Offset and output-CM temperature drift | `tb_ota_dc_signoff` | `tb_fd_ota_dc_signoff` |
| 3 | DC | Input common-mode range (several definitions) | `tb_ota_dc_signoff` | `tb_fd_ota_dc_signoff` |
| 4 | DC | Output swing vs. load resistance | `tb_ota_dc_signoff` | `tb_fd_ota_dc_signoff` |
| 5 | DC | Input overdrive phase-reversal check | `tb_ota_dc_signoff` | `tb_fd_ota_dc_signoff` |
| 6 | DC | Swing defined by closed-loop accuracy, `A >= (1-err)/(err*beta)` | — | `tb_fd_ota_gain_swing` |
| 7 | AC | Loop gain, UGF, phase and gain margin (DM and CMFB loops) | `tb_ota_stb_ac` | `tb_fd_ota_dm_cm_stb` |
| 8 | AC | Closed-loop bandwidth, 0.1 dB flatness, peaking, group delay | `tb_ota_cl_zout_gm` | `tb_fd_ota_cl_zout_gm` |
| 9 | AC | CMRR(f) | `tb_ota_cmrr_psrr_noise` | `tb_fd_ota_cmrr_psrr_noise` |
| 10 | AC | PSRR+(f), PSRR−(f) | `tb_ota_cmrr_psrr_noise` | `tb_fd_ota_cmrr_psrr_noise` |
| 11 | AC | Output impedance (DM and CM), input resistance and capacitance | `tb_ota_cl_zout_gm` | `tb_fd_ota_cl_zout_gm` |
| 12 | Noise | Spot and white noise, 1/f corner, integrated RMS noise | `tb_ota_cmrr_psrr_noise` | `tb_fd_ota_cmrr_psrr_noise` |
| 13 | g_m | Transconductance, linear input range, g_m/I_DD, max output current, g_m(f) | `tb_ota_cl_zout_gm` | `tb_fd_ota_cl_zout_gm` |
| 14 | Transient | Slew rate, 0.1 % / 0.01 % settling, overshoot | `tb_ota_slew_settle` | `tb_fd_ota_slew_settle` |
| 15 | Transient | Coherent THD/HD2/HD3/SFDR and full-power bandwidth | `tb_ota_thd_fpbw` | `tb_fd_ota_thd_fpbw` |
| 16 | Limits | Operating supply and temperature range | `tb_ota_dc_signoff` | `tb_fd_ota_dc_signoff` |
| 17 | Integrity | Power-up/down ramp stability | `tb_ota_power_ramp` | `tb_fd_ota_power_ramp` |
| 18 | Integrity | Supply surge ringing and input CM step | `tb_ota_supply_surge_cmstep` | `tb_fd_ota_supply_surge_cmstep` |
| 19 | In-circuit | Switched-capacitor stage: stability, settling (dynamic vs. static error), noise and device shares | — | `tb_fd_ota_sc_closed_loop` |
| 20 | PVT | Supply × temperature sweep per corner, saturation audit at every point | `common/tb/tb_pvt_mc_wrapper_template` | same |
| 21 | Statistical | Monte Carlo mismatch offset (batched, reproducible) | `common/tb/tb_mc_offset_template` | same |

## Layout

| Path | Contents |
|---|---|
| [`single_ended/`](single_ended/README.md) | 8 decks and `analyze_ota.py` |
| [`fully_diff/`](fully_diff/README.md) | 10 decks and `analyze_fd_ota.py` |
| `common/tb/` | Monte Carlo and PVT wrapper templates, `analyze_mc.py` and `analyze_op_region.py` |
| `common/` | `psf_utils.py` (PSF ASCII parser, FFT and crossing helpers) and a generic textbook BSIM4 card for smoke tests |
| `va/` | Behavioral amplifiers: `va_ota_2stage.va` (single-ended) and `va_ota_fd_cmfb.va` (fully differential with CMFB) |
| `examples/va_smoke/` | DUT wrappers for the bundled models and `run_all.sh`, which runs every deck |
| [`docs/`](docs/signoff-testbench-methodology.md) | [Methodology](docs/signoff-testbench-methodology.md) and the [verification guide and pitfalls](docs/simulation-and-verification.md) |

## DUT interface

```spectre
// single-ended
subckt dut_ota VIP VIN VOUT VDD VSS
    // your amplifier
ends dut_ota

// fully differential (VCM_FB: the CMFB sense input, driven by the deck)
subckt dut_fd_ota VIP VIN VOCM VCM_FB VOP VON VDD VSS
    // your amplifier and CMFB
ends dut_fd_ota
```

## Quick start

1. Smoke-test every deck with the bundled models (needs `spectre` on `PATH`):

   ```bash
   examples/va_smoke/run_all.sh
   ```

2. Analyze one run (Python 3 with NumPy):

   ```bash
   python3 fully_diff/analyze_fd_ota.py dm_cm_stb examples/va_smoke/out/tb_fd_ota_dm_cm_stb/raw
   ```

3. For your own design, put `models_corner.scs`, `dut_subckt.scs` and the deck in one folder, then run:

   ```bash
   spectre +preset=cx -format psfascii -raw raw tb_fd_ota_sc_closed_loop.scs
   ```

   Each deck's header lists its parameters, such as `vdd`, `vocm`, loads and feedback values. Set them for your design. Each analyzer's `--help` lists its options.

`scripts/check_repo.py` checks that the repository stays free of PDK names and that its links and scripts are intact.

## License

MIT
