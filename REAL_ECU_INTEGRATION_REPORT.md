# Genuine rusEFI integration

## What is verified

The official Windows f407-discovery simulator runs genuine rusEFI firmware.
Signature: `rusEFI master.2026.11.18.f407-discovery.3565853630`.
The executable reports build v20261118, compiled November 18, 2026. Bundle,
binary and matching INI SHA-256 hashes are recorded in
[the provenance manifest](reports/rusefi-manifest.json). This is a dated snapshot
identified by signature and hashes; the numerical signature suffix is not
presented as a Git commit hash. The adapter rejects other signatures.

`e20/rusefi.py` connects only to localhost TCP 29002. It uses the upstream
binary protocol: big-endian length, payload, CRC32; offset/count arguments are
little-endian. Exact reads handle fragmented TCP packets. Response status and
CRC are checked. Supported commands used: S signature, O output channels,
R calibration read, C RAM calibration write, E simulator console command.

Verified sensor commands: `set_sensor_mock Clt`, `Iat`, `Map`, `Tps1`,
`Lambda1`, plus `rpm`. The runtime sends the plant's RPM and TPS, warm coolant
90 C, intake 25 C and an illustrative MAP estimate `30 + 70*demand` kPa.
The lambda input is the Python model's synthetic oxygen signal. These are
upstream simulator overrides, not electrical sensors or actual exhaust samples.

Verified outputs include RPM, TPS, MAP, lambda, injection milliseconds,
base/running fuel mass, target lambda, calculated stoichiometric AFR and
base/corrected ignition advance. Offsets and scales come from the matching INI.
Full tests and values are in [rusefi-exchange.json](reports/rusefi-exchange.json).
At 2000 rpm / 40% TPS / 60 kPa, 14.1 -> 13.5 AFR increased base fuel from
17.65 to 18.43 mg. Ignition stayed at 27.3 degrees. Pulse duration also increased;
small timing variability is expected from the independently scheduled firmware.

## Integration boundary

Status is **ACTIVE TELEMETRY / SENSOR EXCHANGE**, not active vehicle control.
Vehicle backend remains **CUSTOM PYTHON ECU**. The inspector explicitly says
`closed_loop: false`; stale/disconnected output is not presented as live.
Firmware polling runs separately from the 50 Hz physics task. Errors leave the
custom bench operational. Restart the combined launcher to reconnect firmware.

The simulator's `fuelFlowRate` channel was zero despite nonzero calculated fuel
mass and injection duration. Its default engine/injector configuration is not
validated as this project's generic plant. Consequently no rusEFI fuel-flow,
torque or horsepower result is substituted into the car model. No arbitrary
gain is used to make the two systems appear closed-loop. Establishing injection
event accounting, matching engine geometry/VE/injector configuration, timing
effects and scheduling latency remains necessary for that integration.

## Calibration and official tools

Actual RAM write/readback: `stoichRatioPrimary`, U08 at offset 2165, scale 0.1.
Only reviewed 14.1 and 13.5 presets are exposed. The session remembers its
original raw byte; Restore original rusEFI AFR restores that byte with verified
readback. Changes are timestamped and saved in `reports/rusefi-calibration-log.json`.
There is no flash burn, full tune import/export or automatic firmware update.

The official Console JAR, executable and bundled JRE are included in
`.tools/rusefi/rusefi.snapshot.f407-discovery/console`. The adapter uses the
supported firmware protocol directly; **official Console GUI tuning was not
validated**, and no paid TunerStudio license is used. Stop the bench adapter
before giving another tuning client ownership of port 29002.

The INI exposes VE/fuel tables, ignition tables, lambda targets, acceleration
enrichment and protection settings. Their presence is not proof they have been
changed or validated here. Only the AFR scalar is verified writable in this
integration. Drive-mode pedal maps remain Python controls. Neither the ECU nor
this project is an OEM Bosch ECU.

## Launch and reproduce

Double-click `Launch-E20.cmd`, or run `start-rusefi.ps1`. It starts genuine
firmware, Python, browser and Godot. Press Enter in the launcher to stop its
owned processes. `start-virtual.ps1` remains the hardware-independent Python
fallback. A stale/other-mode backend must first be stopped using its launcher.

For the real integration test, start only the simulator executable in one
terminal; in another set `$env:RUN_RUSEFI_TESTS='1'` and run
`.venv\Scripts\python -m pytest -q --junitxml=reports/upgrade-tests.xml`.
Do not run this test while the live monitor owns the simulator port.

Sources: [official simulator guide](https://github.com/rusefi/rusefi/wiki/Virtual-simulator),
[upstream firmware](https://github.com/rusefi/rusefi),
[sensor CLI implementation](https://github.com/rusefi/rusefi/blob/master/firmware/init/sensor/init_sensors.cpp),
[binary protocol](https://github.com/rusefi/rusefi/blob/master/firmware/console/binary/tunerstudio.cpp).
