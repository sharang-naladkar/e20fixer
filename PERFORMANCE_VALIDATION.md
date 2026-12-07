# Performance validation

All values below are deterministic Python ECU / plant simulation outputs, not road or dynamometer measurements.

Nominal full throttle: 0-100 km/h = 9.235 s. Positive acceleration through 35-60 km/h, including first upshift.

## Equal pedal: ADAPTIVE, 50%, 20 seconds, E20 fuel

| Calibration | Final km/h | Distance m | Fuel mL | Lambda |
|---|---:|---:|---:|---:|
| E20_MISMATCH | 96.156 | 333.934 | 86.644 | 1.04391 |
| E20_AWARE | 98.893 | 343.574 | 91.514 | 1.00000 |
| E20_FEEDBACK | 98.829 | 343.069 | 91.389 | 1.00000 |

## Equal transport: same flat 1 km route and target speed profile

Target ramps from 0 to 60 km/h in 20 seconds, then holds 60. Same PI driver acts on pedal in every mode. Different tracking errors, shift histories and travel times are retained, not hidden. Finish energy/distance/time are interpolated to 1000 m.

| Calibration | Mode | Time s | L/100 km | Target RMSE km/h |
|---|---|---:|---:|---:|
| E20_MISMATCH | ECO | 70.620 | 8.2918 | 1.3047 |
| E20_MISMATCH | ADAPTIVE | 69.912 | 8.6394 | 0.6420 |
| E20_MISMATCH | SPORT | 69.798 | 8.3888 | 0.5328 |
| E20_MISMATCH | TRACK_LAB | 69.606 | 8.3371 | 0.5300 |
| E20_AWARE | ECO | 70.552 | 8.3598 | 1.2317 |
| E20_AWARE | ADAPTIVE | 69.910 | 8.6733 | 0.6206 |
| E20_AWARE | SPORT | 69.784 | 8.4280 | 0.5216 |
| E20_AWARE | TRACK_LAB | 69.601 | 8.4142 | 0.5257 |
| E20_FEEDBACK | ECO | 70.552 | 8.3595 | 1.2319 |
| E20_FEEDBACK | ADAPTIVE | 69.910 | 8.6733 | 0.6210 |
| E20_FEEDBACK | SPORT | 69.784 | 8.4280 | 0.5215 |
| E20_FEEDBACK | TRACK_LAB | 69.601 | 8.4142 | 0.5254 |

## Interpretation

E20-aware fueling corrects modeled lambda from 1.0439 to 1 and restores modeled torque. It does not produce a fuel saving against the intentionally under-fueled baseline. Feedback converges close to the feedforward result.
ECO uses less fuel than ADAPTIVE in this particular same-route driver experiment, but takes longer and follows the target less accurately. This is not proof of intrinsically better engine efficiency. No mode discount is applied. Gear, demand, work and efficiency assumptions determine the result.
SPORT delivers faster partial-pedal acceleration than ECO, not a larger maximum torque ceiling. Raw full-throttle demand converges to the same maximum in all modes; smoothing can affect transient sprint times.

Full samples: [JSON](reports/before-after.json), [CSV](reports/before-after.csv). Reproduce with `.venv\Scripts\python scripts\validate-upgrade.py`.
