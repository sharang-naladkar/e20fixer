# ECU calibration and E20 adaptation

## Two separate control domains

The Python ECU drives the modeled car. Genuine rusEFI calculates a parallel
shadow response. Their outputs and calibration logs have explicit source labels.
Changing rusEFI AFR does not secretly change Python torque or fuel consumption.
Changing Python calibration does not claim to tune rusEFI.

| Profile | Actual fuel | Python calibration | Feedback | rusEFI equivalent verified |
|---|---|---|---|---|
| E10 baseline | E10 | E10 AFR | neutral | 14.1 RAM AFR is supported; select E10 scenario separately |
| E20 mismatch | E20 | E10 AFR | disabled by design | 14.1 RAM AFR |
| E20-aware | E20 | E20 AFR | no correction needed | 13.5 RAM AFR |
| E20 feedback | E20 | E10 AFR | synthetic lambda PI + LTFT learning | not implemented |
| Eco | selected blend | pedal exponent 1.80 | independent of blend profile | external Python map only |
| Adaptive | selected blend | pedal exponent 1.00 | independent of blend profile | external Python map only |
| Sport | selected blend | pedal exponent 0.65 | independent of blend profile | external Python map only |
| Track Lab | selected blend | pedal exponent 0.45 | independent of blend profile | external Python map only |

Live blend follows the scenario selector. Before/after experiments always use
E20 and fresh vehicles. Choose E20_NOMINAL before changing live calibration to
avoid combining a demonstration fault with the calibration test. Profile changes
reset STFT/LTFT; Reset vehicle restores the original scenario-driven calibration.

## Exact Python calculation

`fuel_properties()` uses volume-weighted LHV and mass-weighted stoichiometric
AFR with gasoline/ethanol density 0.745/0.789 kg/L, AFR 14.7/9.0, and LHV
32.0/21.1 MJ/L. E10 AFR is about 14.0999; E20 is about 13.5068.

`Vehicle.step()` computes a fueling ratio:

```
fuel_factor = actual_blend_AFR / calibrated_AFR * (1 + (STFT + LTFT)/100)
lambda = calibrated_AFR / (actual_blend_AFR * correction)
```

The trim multiplier is active only in the E20_FEEDBACK profile. Mismatch
deliberately disables it to isolate calibration error: lambda is about 1.0439,
not a claimed property of every E20 vehicle. Correct feedforward sets lambda 1.

In feedback mode, a synthetic oxygen sensor follows calculated lambda with a
0.25 s first-order lag. STFT integrates `100*(lambda-1)*2*dt`, limited to
+/-20%. Each step transfers `STFT*dt/12` into LTFT, also bounded to +/-20%.
Combined correction is limited to 0.75-1.25 for the feedback calculation.
For this roughly 4.4% requirement it converges without approaching the limits.
There is no ethanol-content estimator. An intake leak or injector error could
also produce positive trim, so LTFT cannot identify E20 by itself.

The original requested-torque/power efficiency model supplies a reference fuel
budget. Actual fuel flow is that budget times fuel_factor. Delivered torque
is the original torque times `min(1, fuel_factor)`. This is an explicit simplified
lean-combustion assumption, **not a combustion solver or measured torque map**.
No extra torque is credited for rich mixtures, ethanol octane or spark advance.
The preserved timing fault remains a prescribed 8-degree reduction and 0.88
torque multiplier. Normal E20 does not trigger it automatically.

Air charge is derived from the reference fuel budget and stoichiometry; it is
not an independent speed-density air-path model. The illustrative injector
estimate assumes four cylinders, four strokes, one injection per cylinder per
cycle, 250 cc/min flow and 1 ms deadtime:

```
events_per_second = RPM/120 * 4
fuel_mg_per_event = L_per_hour/3600 * density_kg_L * 1e6 / events_per_second
pulse_ms = fuel_mg_per_event / (250/60 * density_kg_L) + 1
```

Pulse width is an explanatory Python output, not a command sent to physical
injectors. Pressure-dependent flow, wall wetting, injector saturation, catalyst
temperature and knock chemistry are not simulated. These limits prevent a
claim that this tune is safe or effective on a real vehicle.

## Diagnostics remain available

POSITIVE_TRIM, SUSPECTED_LEAN and P0171 retain scripted fault targets for
reproducible diagnostics. They are distinct from the new lambda-feedback
experiment. The existing trim filtering, operating gates, persistence,
hysteresis and 35% protective demand cap remain. A moderate E20 calibration
mismatch alone does not automatically set a DTC or invoke timing retard.

## How to demonstrate and inspect changes

Open ECU calibration lab. Apply Before to Python, drive at half pedal, then
apply After. Inspector shows calibration ID, AFR, lambda, injector estimate
and air charge. Use the controlled comparison for defensible results instead
of comparing two human-driven runs. The equal-pedal overlay and same-route
table are exportable as CSV/JSON. Speed, RPM, torque, acceleration, fuel,
economy, trims, lambda, timing, DTCs and protection are present in JSON samples;
CSV contains scalar channels. A sprint that never reaches 100 is null.

In the rusEFI monitor, write Before/After separately and inspect genuine fuel
mass/injection changes. Restore original AFR returns the connection-time value.
Firmware timestamps are wall-clock polling times, while vehicle plots use
fixed simulation time. They are not synchronized combustion-cycle measurements.

See [actual performance results](PERFORMANCE_VALIDATION.md). Calibration corrects
mixture and restores modeled torque; this experiment does not establish a
simultaneous economy improvement.
