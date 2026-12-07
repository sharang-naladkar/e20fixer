# Five-minute faculty demonstration

No physical hardware is required. This is a software bench, with actual rusEFI firmware as a shadow ECU.

## Launch

Run `powershell -ExecutionPolicy Bypass -File .\start-demo.ps1 -NoTunerStudio` for the fully verified presentation. Keep the launcher running. Its browser URL supplies the token; if controls say Enter access token, reopen through the launcher, or use HIL engineering and the token in config/local.json. Never display the token during the presentation.

The default command without `-NoTunerStudio` additionally opens genuine TunerStudio if installed, handing it exclusive ECU ownership. Its free serial transport and native project setup still need completion; do not make that an untested dependency for an imminent presentation.

## Timed sequence

**0:00–0:45 — Problem.** E20 contains less energy per litre and needs a different stoichiometric air/fuel ratio from E10. Explain why fuel-blend-aware calibration matters. Correction can restore modeled torque while increasing fuel delivered; it does not automatically improve economy.

**0:45–1:30 — Vehicle response.** Arrange the browser and Godot side by side using Windows Snap manually. In the dashboard choose Drive modes, ECO, then SPORT. Use Shift+W for half throttle in the browser and S to brake. Partial pedal response differs; explain that these are Python pedal maps, not native rusEFI table rewrites. Godot receives the same vehicle state; focus only one driving window.

**1:30–2:30 — Real firmware.** Click the sidebar gear: ECU calibration lab. Show the Genuine rusEFI firmware monitor, its actual signature, RPM, MAP, injector duration, calculated fuel mass and Calibration AFR. Python values are in the separate Calibration inspector. Click Run verified AFR experiment. Show the returned before/after result and verified restoration. At 2500rpm/65kPa, this session measured 20.45→21.36mg and 9.440→9.733ms for AFR14.1→13.5. Always show the newly measured result rather than promising fixed historical numbers.

**2:30–3:30 — Modeled comparison.** Click Run before / after below the monitor. Compare equal-pedal and equal-transport results and switch the overlay among speed, lambda and fuel. Export CSV. Say: these are Python model predictions, not measured vehicle improvements or rusEFI torque outputs.

**3:30–4:15 — CAN/OBD.** Open HIL engineering for mode requests 0x600/ack0x601 and scenario requests0x602/ack0x603. Open OBD diagnostics for decoded messages. BUSMASTER is optional: existing `reports/busmaster-demo.log` and `shared-protocol/bench.dbc` support the separate offline demonstration; no USB-CAN is required. BUSMASTER GUI import is not verified in this session.

**4:15–5:00 — Scope and questions.** Explain sensors → ECU calculation → calibration → verified readback, and the separation of shadow firmware from vehicle physics. Relate this to engine management, sensors, CAN and diagnostics. Physical ESP32/MCP2515 electrical behavior and on-road gains remain unverified.

## Optional real TunerStudio segment, only after setup is verified

Save a baseline native tune. Release the dashboard ECU, connect the free edition through its configured virtual COM transport, show native Fuel→VE and Ignition→Ignition advance. Inspect the Stoichiometric ratio field and verify actual readback before claiming a tuning result. Restore the original calibration and save deliberately. Disconnect the tuner AND virtual serial bridge, then Reconnect dashboard ECU. During ownership transfer the Python car continues running, but rusEFI sensor exchange is paused. Do not present an offline native table as connected firmware.
