# E20 DRIVE

**Smart OBD-II Telemetry, E20 Fuel Intelligence & Hardware-in-the-Loop Automotive Validation**  
*Smarter Fuel. Smarter Drive.*

## The problem and why this project is needed

Changing the ethanol fraction changes the fuel's energy per litre and the mass
of fuel needed for a given air charge. At the same time, the vehicle's pedal
calibration changes how much torque the driver requests. If an acceleration run
uses a different pedal map, blend and starting speed, the resulting speed or
fuel consumption cannot tell us which change caused the difference.

E20 DRIVE gives students a repeatable environment for separating those effects.
It provides a virtual engine control unit (ECU), selectable fuel and fault
scenarios, instrumented vehicle dynamics, and OBD-II diagnostics over a simulated
or isolated physical CAN path. Students can change one variable, repeat the
same input, and trace the result from command to torque, motion and fuel use.
The car is simulated, and ECU tuning means switching or editing its software
calibration. Production ECU flashing and real-vehicle gains are outside the
demonstrated scope.

## Verified upgrade: genuine firmware and E20 calibration

The current bench has two explicitly separate ECU domains. **Python ECU** still
controls vehicle motion, fuel integration and the existing CAN/OBD interface.
**Genuine rusEFI** runs the official Windows firmware simulator as a shadow ECU:
Python supplies simulated RPM/TPS/MAP/lambda, and the inspector displays actual
firmware injection duration, fuel mass and ignition calculations. Actual AFR
writes and readback work. A complete rusEFI-to-vehicle torque loop is not yet
validated, so it is never labeled active vehicle control.

The new **ECU calibration lab** provides Before (E10 calibration on E20 fuel),
After (E20-aware calibration), and E10 calibration with synthetic lambda
feedback. It includes current/previous calibration values, timestamped logs,
real rusEFI RAM AFR writes/restoration, overlays and CSV/JSON exports. Four
pedal maps remain independent external Python controls.

At 2000 rpm, 40% TPS and 60 kPa, genuine rusEFI changed calculated base fuel
from 17.65 to 18.43 mg when its AFR parameter changed from 14.1 to 13.5.
Ignition remained 27.3 degrees. This is verified firmware calculation, not
measured real-engine power or economy. The firmware's default fuel-flow channel
was zero, so it is not used to generate the car's fuel-consumption display.

In the Python 20-second, half-pedal ADAPTIVE experiment, Before reached
96.16 km/h using 86.64 mL; After reached 98.89 km/h using 91.51 mL. Lambda
changed from 1.0439 to 1. The calibration restored modeled torque but did not
save fuel. Same-route results also expose travel time and speed-tracking error;
ECO is not declared more efficient just because it travels less distance.

**Start the complete demo:** double-click `Launch-E20.cmd`. For PowerShell from
any folder, use the full path:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Users\shara\OneDrive\Desktop\E20-DRIVE\start-rusefi.ps1"
```

The launcher opens Godot and the browser, starts its own firmware/backend,
checks process configuration, and stops its owned process tree on Enter.
`start-virtual.ps1` retains the Python-only fallback. A different or outdated
running backend must be stopped first. The relative path `./start-virtual.ps1`
cannot resolve from an unrelated folder; scripts cannot change PowerShell's
initial file lookup. Use the absolute invocation or the CMD launcher.

The 40 km/h symptom was not reproduced in nominal physics: full pedal reaches
100 km/h in 9.235 simulated seconds. A competing-client input race and a
Windows child-process shutdown leak were found and fixed. Actual DualSense
HIDAPI behavior and adaptive triggers remain unverified; trigger output is not
implemented. Offline BUSMASTER-format trace export is implemented, while its
GUI import and physical adapter operation remain untested.

Read the detailed evidence and boundaries before presenting:

- [Bug fixes and baseline](BUG_FIX_REPORT.md)
- [Genuine rusEFI interfaces, version and limits](REAL_ECU_INTEGRATION_REPORT.md)
- [Calibration equations, injector assumptions and exact code responsibilities](ECU_CALIBRATION_REPORT.md)
- [Equal-pedal and equal-route results](PERFORMANCE_VALIDATION.md)
- [CAN database and BUSMASTER workflow](CAN_VALIDATION.md)
- [DualSense acceptance and limitations](DUALSENSE_VALIDATION.md)

For a faculty demonstration, first show the active Python source label and
vehicle model. Open ECU calibration lab, write Before and After to rusEFI and
show verified readback and real injection/fuel calculations. Separately run the
Python before/after comparison and explain why mixture correction is not a
proof of fuel savings. Select SPORT/ECO at half pedal, show acknowledged CAN
traffic, export the BUSMASTER trace, then demonstrate a deliberate diagnostic
fault and the retained protection cap. Finish by identifying hardware tests
that remain outstanding. This connects particularly to syllabus Unit 3
(engine management/EFI/AFR) and Unit 4 (CAN/OBD); the full unit mapping below
remains applicable.

## Petrol, ethanol, E10 and E20

Petrol (gasoline) is a mixture of hydrocarbons. Ethanol is an oxygen-containing
alcohol. In the model, E10 and E20 contain 10% and 20% ethanol by volume,
respectively, with petrol making up the balance. E0 and E100 below are reference
endpoints for the calculation. The runnable nominal comparisons use E10 and E20.

| Property | Reference petrol (E0) | Ethanol (E100) | Model E10 | Model E20 |
|---|---:|---:|---:|---:|
| Ethanol by volume | 0% | 100% | 10% | 20% |
| Lower heating value (MJ/L) | 32.00 | 21.10 | 30.91 | 29.82 |
| Stoichiometric air–fuel ratio (kg air per kg fuel) | 14.70 | 9.00 | 14.10 | 13.51 |

- **Energy per litre.** E20 has about 3.53% less modeled energy per litre than
  E10. Supplying equal fuel energy takes about 3.66% more E20 by volume under
  these assumptions. Actual petrol blendstock properties vary. The code linearly
  blends volumetric energy and weights stoichiometric AFR by component mass
  using densities of 0.745 and 0.789 kg/L. [DOE fuel properties](https://afdc.energy.gov/fuels/properties) · [Fuel code](e20/model.py#L17)
- **Air–fuel ratio and lambda.** Stoichiometric AFR is the theoretical air mass
  needed to burn one unit of fuel mass completely. Lambda is actual AFR divided
  by the stoichiometric AFR for that fuel. Lambda above 1 is lean, and below 1 is
  rich. At lambda 1 and the same air mass, the model's E20 AFR implies about
  4.4% more fuel mass than E10. A real ECU accounts for this in its fuel delivery.
  The upgraded simulator includes a synthetic lambda-feedback experiment;
  separate diagnostic fault scenarios still use scripted trims. It has no
  combustion chemistry or physical exhaust sensor model. [DOE ethanol handbook](https://afdc.energy.gov/files/u/publication/ethanol_handbook.pdf)
- **Octane and ignition.** Ethanol has higher octane than petrol, which can
  increase knock resistance. An engine designed or calibrated to exploit that
  margin may improve performance or thermal efficiency under specific operating
  conditions. The result depends on the base petrol, engine and calibration.
  E20 DRIVE has no knock model or octane-based spark optimization. Its timing
  reduction scenario illustrates a prescribed fault and associated torque loss.
  [DOE ethanol fuel basics](https://afdc.energy.gov/fuels/ethanol-fuel-basics) · [DOE fuel and engine co-optimization](https://www.energy.gov/cmei/articles/co-optima-identifies-innovation-needed-continue-momentum-fuel-economy-gains)

## What tuning means in this project

In a production spark-ignition ECU, calibration can cover pedal-to-torque
tables, base fuel delivery, ignition advance, transient compensation, and
operating limits. Closed-loop fueling typically estimates the fuel required
from the air charge and target lambda, then uses exhaust oxygen feedback to
correct delivery. Short-term fuel trim (STFT) represents the immediate
correction, while long-term fuel trim (LTFT) represents learned correction.
Positive trim adds fuel relative to the base command. It can reflect several
causes, including air leaks, fuel pressure, measurement errors or a calibration
mismatch. A trim reading alone cannot identify the ethanol percentage.

E20 DRIVE implements three distinct controls in its virtual ECU:

| Control | What changes in the code | Effect |
|---|---|---|
| Drive-mode calibration | Normalized pedal is raised to the selected mode exponent. The result is smoothed with a mode-specific time constant. | Changes partial-pedal torque response and acceleration. |
| Fuel and fault scenario | Sets the ethanol fraction, scripted trim target and timing fault as applicable. | Changes modeled fuel use or reproduces a selected fault for diagnosis. |
| Protection | Persistent abnormal trim under modeled operating conditions caps virtual torque demand. | Reduces demand until the recovery criteria are met. |

### How the mode map increases simulated acceleration

`Vehicle.step()` runs at 20 ms intervals. For normalized pedal position
`p` between 0 and 1, it calculates `demand = p ** exponent`. The exponents
are defined in [bench.json](config/bench.json). The same pedal position therefore
requests different fractions of the available modeled torque:

| Mode | Exponent | Steady demand at 50% pedal | Smoothing time constant |
|---|---:|---:|---:|
| ECO | 1.80 | 28.7% | 0.55 s |
| ADAPTIVE | 1.00 | 50.0% | 0.15 s |
| SPORT | 0.65 | 63.7% | 0.15 s |
| TRACK LAB | 0.45 | 73.2% | 0.15 s |

Those percentages are before protection and smoothing. The update moves the
previous torque request toward the new demand by a fraction of the gap each
step. ECO's longer time constant softens abrupt inputs. At full pedal the
commanded demand is 100% in every normal mode. The model keeps the same peak
torque parameter, engine torque curve and rev limiter for all four modes.

The model multiplies peak torque by an RPM-dependent curve, the smoothed
request and any prescribed timing-fault factor. It converts engine torque to
wheel force using gear ratio, final drive, drivetrain efficiency and wheel
radius. It subtracts drag, rolling resistance and braking, divides by mass to
obtain acceleration, and integrates speed and distance. A higher partial-pedal
torque request can therefore increase acceleration through the vehicle model.
The browser and Godot display the calculated state. [Torque and dynamics code](e20/model.py#L85)

### How fuel consumption is calculated

The model calculates shaft power from torque and RPM. Its assumed brake
thermal efficiency is `0.23 + 0.08 × smoothed_torque_request`. This is a
single illustrative formula shared by the modes, rather than a measured
engine efficiency map. The main calculation is:

```text
shaft power (kW) = torque (N·m) × RPM × 2π / 60 / 1000
fuel rate (L/h)  = 0.7 + 3.6 × shaft power / (efficiency × blend energy in MJ/L)
fuel used (L)    = sum of fuel rate × timestep / 3600
fuel intensity   = 100 × fuel used (L) / distance (km)
```

The 0.7 L/h term represents a simplified idle/accessory allowance. Under an
identical pedal input, ECO generally requests less torque and delivers less
work, so it can burn less total fuel over the same period. SPORT requests more
torque, raising shaft power and usually fuel rate in that comparison. The modes
do not directly set injector pulse width, change compression or optimize a
spark map. The appropriate test for a fuel-economy claim is equal transport
work, such as matching a target speed trace, route, initial conditions and trip
distance. A thermal-efficiency claim would require measuring delivered work
and fuel energy, ideally with controlled dynamometer data. [Fuel calculation](e20/model.py#L111)

### How the model handles calibration mismatch and recovery

Nominal E10 and E20 use neutral trim targets and the same torque behavior.
CALIBRATION_MISMATCH now uses E10-oriented AFR with E20 fuel and feedback
disabled, producing calculated lambda about 1.0439. The calibration lab adds
E20-aware feedforward and synthetic lambda-feedback profiles. POSITIVE_TRIM,
SUSPECTED_LEAN and P0171 use +18%, +23% and +27%, respectively. LTFT moves
toward the target with a 6 s time constant, and STFT represents 55% of the
remaining gap. The model filters their sum, applies persistence and hysteresis,
and can cap demand at 35% when the protective state is active. The nominal
detector thresholds are 12% for entry and 7% for recovery, with a pedal/RPM
operating condition for accumulation of the alert. TIMING_REDUCTION subtracts
8° from the displayed ignition advance and applies a separate 0.88 torque
factor. These are prescribed demonstration parameters.

The modeled lean-fault cause can produce pending P0171 after two seconds and
stored P0171 after six seconds under qualifying conditions. A Mode 04 clear
removes the diagnostic state. Choosing RECOVERY changes the cause and allows
the modeled trims to settle. Trims and the fault logic inform diagnostics and
protection. Scripted fault trims do not multiply fuel flow; the new E20_FEEDBACK
profile applies the actual computed STFT/LTFT correction to its fueling ratio.
[Scenario and diagnostic implementation](e20/model.py#L53) · [OBD contract](shared-protocol/PROTOCOL.md)

## Where the ECU is tuned and how the command travels

1. **Select a preset.** Choose a mode in the workstation or phone UI. In
   virtual mode, [app.js](engineering-workstation/app.js) posts to the
   authenticated `/api/command` route in [app.py](e20/app.py). In physical
   bench mode the ESP32's [firmware](firmware/src/main.cpp) sends the CAN
   request through the MCP2515.
2. **Apply the calibration.** [runtime.py](e20/runtime.py) routes a virtual
   mode request through the CAN-equivalent exchange or handles received frames
   from the real adapter. [ECU.handle()](e20/protocol.py#L59) validates the
   custom 0x600 mode request, selects the calibration on `Vehicle.mode`, and
   returns a 0x601 acknowledgement. Scenario requests use 0x602/0x603. The
   sequence number identifies the request and lets a retransmission receive a
   consistent acknowledgement.
3. **Use the map at the next tick.** [Vehicle.step()](e20/model.py#L53) reads
   the active mode and updates torque, dynamics and fuel consumption. To alter
   a preset's curvature for a calibration experiment, edit the `modes` values
   in [bench.json](config/bench.json) and restart the backend. ECO's time
   constant and the timing-fault factor are defined in `Vehicle.step()`.
4. **Read the results.** OBD service 01 exposes simulated speed, RPM, engine
   load, trim and timing through the supported PIDs. OBD diagnostic requests
   and the custom drive-mode contract have separate CAN identifiers. Speed,
   acceleration and fuel used also appear in the workstation's live data and
   exported experiment traces. [CAN and OBD byte layouts](shared-protocol/PROTOCOL.md)

## What the experiments demonstrate

[experiments.py](e20/experiments.py) creates a fresh vehicle for every run.
The example below uses nominal E20, a standing start, 50% pedal and a 10 s
duration. All values are computed from the current model:

| Mode | Final speed (km/h) | Distance (m) | Fuel used (mL) | Fuel intensity (L/100 km) |
|---|---:|---:|---:|---:|
| ECO | 44.67 | 61.52 | 19.89 | 32.34 |
| ADAPTIVE | 69.22 | 108.86 | 41.27 | 37.91 |
| SPORT | 78.97 | 130.70 | 51.23 | 39.20 |
| TRACK LAB | 85.85 | 144.08 | 58.63 | 40.69 |

SPORT ends 34.30 km/h faster than ECO and uses 31.34 mL more fuel in this
particular test. ECO also travels about 69 m less. The fuel intensity column
normalizes by distance, but the speed traces and required work still differ.
These short standing-start runs demonstrate a tradeoff under equal pedal input.
To isolate the blend, hold the mode constant. For ADAPTIVE, the model gives
69.22 km/h for both E10 and E20, with 39.88 mL for E10 and 41.27 mL for E20.
The model assumes equal torque under correct fueling and calculates a higher
volume for E20 because of its lower energy per litre. [Engineering report](reports/engineering-report.html) · [Raw samples](reports/comparison.csv)

## Automotive Electronics syllabus alignment

Reference: Vishwakarma Institute of Technology, *Automotive Electronics*,
FF No. 654, Issue 01, Revision 01, dated 1 August 2025. The supplied syllabus
places Units 1–4 on pp. 1–2 and the relevant tutorials on pp. 3–4.

| Syllabus topic | Project evidence to show the professor |
|---|---|
| Unit 1 / CO1 · Automotive electronic architecture | Draw the path from driver input to ECU model, CAN transceiver, ESP32 and phone. Identify the control, transport and display responsibilities. |
| Unit 2 / CO2 · Sensors, actuators and signal conditioning | Show raw controller trigger calibration and normalization. Inspect virtual pedal position, RPM, speed and temperature. Explain how an actual throttle actuator or injector would fit into the loop. Physical engine sensors and actuators are represented by model values. |
| Unit 3 / CO3 · Engine management, EFI, ignition, AFR and emission control | Explain lambda, injected fuel demand and STFT/LTFT principles. Compare the timing scenario and P0171 recovery. EFI and emission control are theory connections. Injector electrical control, aftertreatment and emissions measurement are beyond the bench implementation. |
| Unit 4 / CO4 · CAN, LIN, FlexRay and OBD | Show 0x600/0x601 mode traffic beside 0x7E0/0x7E8 OBD diagnostic traffic. Explain CAN arbitration and the distinction between CAN transport and application services. LIN and FlexRay are comparison topics. Classic CAN is the implemented network. |
| Unit 5 / CO5 · Safety and comfort | Relate persistent-fault torque limiting to the idea of a protective response. ABS, airbags, ESC, climate control and ADAS are outside the implementation. |
| Unit 6 / CO6 · Electric and hybrid vehicles | Discuss what an EV or hybrid version would need to model, such as battery, inverter, motor and regenerative braking. The project models a spark-ignition vehicle. |

The closest tutorial matches are ECU architecture and functions, EFI, ignition,
lambda control, engine management, CAN, OBD-II diagnostics, connected cars and
automotive digital twins. Pages 3–4 list those topics. The firmware and dashboard
also provide concrete examples for the automotive embedded systems tutorial.

### Viva questions

- **What exactly did you tune?** The simulated ECU's pedal-to-torque curve and
  response rate. The selected preset changes torque demand at the same pedal.
- **Why does SPORT feel faster without raising peak torque?** At 50% pedal,
  SPORT requests about 64% of available torque versus about 29% in ECO before
  other modifiers. At full pedal, both request 100% in nominal operation.
- **Does E20 always give more power or better mileage?** The effect depends on
  engine design and calibration. Here, nominal E20 and E10 have equal modeled
  acceleration in the same mode, and E20 uses more litres.
- **Does P0171 prove the car is using E20?** P0171 represents a lean-condition
  diagnostic. In this project it is generated by a selected fault scenario,
  independently of the normal E20 blend.
- **What does the ESP32 do?** It sends and receives bench CAN frames, polls
  supported OBD values and serves the local phone UI. Python owns the
  calibration, fault logic and vehicle dynamics.
- **What evidence would support gains on a real car?** Repeated, matched tests
  with known fuel blends and measured torque, fuel flow and operating
  conditions, plus vehicle-specific validation. This delivery verifies the
  simulation and compiles the ESP32 firmware. See the [test report](reports/TEST_REPORT.md)
  for the hardware checks still outstanding.

## Run on this computer

```powershell
cd C:\Users\shara\OneDrive\Desktop\E20-DRIVE
.\start-virtual.ps1
```

If PowerShell blocks local scripts, use the process-only invocation:

```powershell
powershell -ExecutionPolicy Bypass -File .\start-virtual.ps1
```

For a fresh checkout, first run `powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Firmware`.
The launcher starts the backend, browser and Godot, and stops its processes when
you press Enter in the launcher. The native viewer starts with driving disabled
to avoid competing with browser input. Enable exactly one driving client.

- Workstation: [localhost:8765](http://127.0.0.1:8765)
- Virtual phone: `start-virtual.ps1 -Lan`, then `http://LAPTOP_IP:8765/mobile`.
- API: [interactive schema](http://127.0.0.1:8765/docs).
- Token: generated in `config/local.json`; the launcher authorizes its browser.
- Keyboard: **W / ↑** accelerator, **Shift+W** 50%, **S / ↓** brake, **A/D** steer.
- DualSense: configurable R2 / L2 and steering axes; verify 50% trigger calibration.
- Performance Lab: run 50% pedal for 10 seconds; compare all modes and blends.

## Validate

```powershell
.\test-project.ps1 -Firmware
.\.venv\Scripts\python.exe scripts\generate-report.py
```

See [implementation status](IMPLEMENTATION_STATUS.md) and
[test report](reports/TEST_REPORT.md) for actual verification and open limits.

## Physical bench

Read [hardware checklist](hardware/CHECKLIST.md) before powering any board.
Set the adapter in `config/bench.json`, prepare unique firmware credentials,
verify the oscillator and electrical levels, compile/upload, then run:

```powershell
.\start-hil.ps1
```

The phone joins `E20-DRIVE-BENCH` and opens `http://192.168.4.1`.
Physical mode requests must originate on that ESP32 page. Laptop mode/scenario
requests are rejected in physical mode. An unavailable adapter stays offline;
there is no hidden virtual fallback. This project must only transmit on the
isolated simulation bench, never an unknown or production vehicle bus.

## Repository map

| Path | Responsibility |
|---|---|
| `e20/model.py` | Authoritative dynamics, fuel properties, adaptation and faults |
| `e20/protocol.py` | ECU, OBD PID formulas, control framing and acknowledgements |
| `e20/runtime.py` | Fixed-step execution, virtual endpoint, physical python-can I/O |
| `e20/app.py` | Authenticated controls, live WebSocket, diagnostics and CSV API |
| `e20/experiments.py`, `e20/sprints.py` | Controlled comparisons and manual sprints |
| `engineering-workstation/` | Responsive desktop/mobile UI, procedural WebGL twin |
| `godot-visualization/` | Native Godot 4 viewer and configurable controller input |
| `firmware/` | ESP32/MCP2515 project and self-contained hotspot dashboard |
| `shared-protocol/` | Protocol specification, DBC and golden vectors |
| `config/` | Vehicle, anomaly, pedal-map and adapter settings |
| `tests/` | Model, protocol, API, adapter-path and input tests |
| `docs/`, `hardware/`, `reports/` | Installation, model, operation, demonstration and evidence |

The implementation uses one Python package rather than many hyphenated import
directories, and shares the laptop-hosted mobile interface with the workstation.
The UI is dependency-light JavaScript/CSS with Three.js, not React/Vite. Godot
remains a separate native window; its renderer does not own physics.

## Documentation

- [Installation and troubleshooting](docs/INSTALLATION.md)
- [Architecture and operation](docs/ARCHITECTURE.md)
- [Model equations and limitations](docs/MODEL.md)
- [CAN and OBD contract](shared-protocol/PROTOCOL.md)
- [Firmware, wiring and physical bring-up](hardware/CHECKLIST.md)
- [Controller calibration and experiments](docs/OPERATOR_GUIDE.md)
- [Faculty demonstration](docs/FACULTY_DEMO.md)
- [Dependencies, licensing and references](docs/DEPENDENCIES.md)

No production-vehicle calibration accuracy, regulatory/standards conformance,
hardware validation or real-world E20 performance improvement is claimed.

## TunerStudio workstation extension — 19 November 2026

`start-demo.ps1` now uses the genuine combined rusEFI bench and optionally discovers/opens real TunerStudio. It remains usable without TunerStudio. Follow [TUNERSTUDIO_SETUP.md](TUNERSTUDIO_SETUP.md), [validation results](TUNERSTUDIO_VALIDATION.md), and the [five-minute faculty guide](FACULTY_DEMO.md).

Genuine TunerStudio MS Lite3.3.01 is installed and its window detected; free virtual serial transport and native project configuration are pending. Native TunerStudio gauges/tables and its saved project are NOT yet verified. No imitation is substituted.

ECU calibration lab now offers **Run verified AFR experiment**, **Release ECU to TunerStudio**, and **Reconnect dashboard ECU**. The experiment backs up the primary calibration page, uses stable simulated inputs, verifies real firmware output and restores the original AFR. Handoff stops dashboard firmware writes/sensor exchange without stopping Python vehicle physics. TunerStudio launch status never proves ECU connection.

For an immediate verified demonstration: `powershell -ExecutionPolicy Bypass -File .\start-demo.ps1 -NoTunerStudio`. Python remains authoritative for torque/speed/economy; rusEFI is a genuine connected shadow ECU while the dashboard owns its session.

## Complete current demonstration and engineering explanation (19 November 2026)

### What the project solves

An E10-oriented fuel calibration can deliver too little fuel when the modeled blend changes to E20. At the same time, pedal mapping changes torque demand, which can disguise the fuel-calibration effect during an acceleration test. E20 DRIVE separates these variables in a repeatable software bench. It is useful for learning calibration, sensor interpretation, engine-management calculations, vehicle dynamics, CAN/OBD diagnostics, and experimental design. It is not evidence of a measured improvement on a production car.

Petrol and ethanol differ in stoichiometric AFR and lower heating value. The model uses petrol AFR 14.7, ethanol AFR 9.0; petrol density 0.745 kg/L, ethanol 0.789 kg/L; lower heating values 32.0 and 21.1 MJ/L. `fuel_properties()` mass-weights AFR and volume-weights energy: E10 about 14.10 AFR and 30.91 MJ/L; E20 about 13.51 AFR and 29.82 MJ/L. Lambda is actual AFR divided by the fuel blend's stoichiometric AFR. At equal air charge, a lower target AFR requests more fuel. Ethanol's knock resistance might permit optimization in a real engine, but this project has no measured knock, power, or thermal-efficiency data to establish such a gain.

### Exactly what changes the simulated car

`e20/model.py::Vehicle.step` runs every 20 ms. It maps pedal to torque request using one of ECO, ADAPTIVE, SPORT, and TRACK LAB maps; computes powertrain force against aerodynamic drag, rolling resistance, grade and braking; updates speed, RPM, distance and integrated fuel. It applies scenario-specific fuel trims, lambda feedback, timing reduction, faults and protective torque limiting. `e20/experiments.py` runs equal-pedal and equal-route comparisons using the same model. Selecting a mode changes the Python pedal map. Selecting E20-aware calibration changes Python's assumed air/fuel delivery and its derived torque/fuel results. Neither action silently rewrites native rusEFI VE or ignition tables.

The dashboard receives the authoritative Python state from `e20/runtime.py` through `e20/app.py` WebSocket and renders it in `engineering-workstation/`. Godot reads that same state in `godot-visualization/`. Browser keyboard or controller and Godot input use a 500 ms ownership lease; enable only the driving client you intend to use. Virtual CAN in `e20/protocol.py` carries drive-mode/scenario requests, acknowledgments, heartbeats and OBD frames; `shared-protocol/bench.dbc` defines the custom messages. The ESP32/MCP2515 physical path is designed but not validated here.

### Exactly what tunes genuine firmware

The separately running rusEFI simulator has signature `rusEFI master.2026.11.18.f407-discovery.3565853630`. The matching ECU definition is `.tools/rusefi/rusefi.snapshot.f407-discovery/rusefi_f407-discovery.ini`. `e20/rusefi.py` implements its native framed command transport: signature read, simulated sensor commands, output-channel read, configuration read and a verified RAM write. `stoichRatioPrimary` is an unsigned byte at page 0 offset 2165 with scale 0.1. The Python adapter accepts only the reviewed 14.1 and 13.5 demo values; each write is read back. `e20/runtime.py::rusefi_experiment` saves a raw primary-page backup, fixes external inputs at 2500 RPM / TPS 40% / MAP 65 kPa / lambda 1, reads genuine fuel and injection calculations, and restores the original AFR in a finally block. Inspect `reports/rusefi-live-experiment.json` for the latest measured values. A raw primary-page backup is not a complete native TunerStudio tune.

The Python adapter continuously exchanges sensor data on native TCP 29001. TunerStudio MS Lite 3.3.01 uses HW VSP's COM10 mapped to native TCP 29002. The repository-local TunerStudio project is `config/tunerstudio/E20_DRIVE_rusEFI`. The native project has opened online with the matching firmware and a saved `CurrentTune.msq`; its gauges have displayed firmware RPM, MAP, coolant, AFR and timing. With TunerStudio selected as calibration owner, Python sensor exchange and telemetry continue on 29001, but Python calibration writes are blocked. TunerStudio's manual write/restore workflow remains to be verified. A red Flex error was observed; do not represent the simulator as fault-free. rusEFI's output is a shadow calculation: no native firmware output is fed back into Python vehicle torque or economy.

### How to launch and show it

From PowerShell in this folder run `powershell -ExecutionPolicy Bypass -File .\start-demo.ps1`. It starts or reuses the backend, genuine firmware, browser dashboard, Godot and installed TunerStudio. Keep its PowerShell window open. The browser dashboard is `http://127.0.0.1:8765/`; the launcher supplies its access token. If COM10 bridge settings were not saved by HW VSP, re-create COM10 → 127.0.0.1:29002 with NVT disabled before expecting native tuner connectivity. `-NoTunerStudio` gives the proven dashboard/Godot/firmware presentation without native tuner dependency.

For the professor: show the moving car in Godot and browser; compare ECO and SPORT at the same partial pedal; open ECU calibration lab to identify real firmware sensor/output values separately from Python vehicle metrics; demonstrate the verified AFR experiment only when Python owns calibration; run the modeled before/after comparison and discuss the observed fuel-use tradeoff; show virtual CAN and OBD. In TunerStudio, open Fuel → VE and Ignition → Ignition advance to inspect actual tables. Save a baseline native tune before any manual edit. Detailed click sequence and limitations are in `FACULTY_DEMO.md`, `TUNERSTUDIO_SETUP.md`, and `TUNERSTUDIO_VALIDATION.md`.

### Syllabus and evidence

The Automotive Electronics syllabus mapping earlier in this README ties architecture, sensors, engine management, CAN/diagnostics, safety and electric-vehicle context to this work. The project demonstrates software-in-the-loop concepts relevant to those units; it does not claim hardware validation for topics outside the bench. Run `.venv\Scripts\python.exe -m pytest -q`, `npm.cmd test`, and `npm.cmd run build` for regression checks. The most recent run passed 52 Python tests (one separate live-firmware test skipped by default), four controller tests and the frontend build. See `reports/` for measured traces and test artifacts.
