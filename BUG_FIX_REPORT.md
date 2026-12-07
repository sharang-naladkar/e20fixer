# Bug fix report - 18 November 2026

## Preserved baseline

Inspected README, implementation status, test report, model, runtime, protocol,
API, experiments, JavaScript controller, Godot and launch scripts before changes.
Baseline: 39 Python and 4 JavaScript tests passed. Evidence retained in
`reports/baseline-tests.xml` and `reports/upgrade-baseline.xml`. Existing source,
tests, CAN IDs, ESP32 firmware and both viewers were preserved.

## Reported slowdown near 40 km/h

The nominal physics did not reproduce a slowdown: full pedal passed 40 km/h
with positive acceleration, and 0-100 took 9.235 simulation seconds. The first
upshift decreases acceleration from about 5.4 to 3.2 m/s2 but does not reverse it.
Protection and timing faults intentionally reduce torque and remain intact.

A concrete input race was found: different WebSocket clients could overwrite
one another, and an enabled but unfocused Godot viewer could send zero input.
The backend now grants a renewable 500 ms input lease to one client. Competing
clients and unrelated disconnects cannot release that driver's input. Godot
only sends when driving is enabled, focused and telemetry is live. The watchdog
still releases stale input. A regression test reproduces the competing-client
condition and verifies the fix.

This is a plausible cause of the user's symptom, **not a proven reconstruction
of that particular controller session**. No raw R2/L2 recording or connected
DualSense was available. The command center now exposes pedal, brake, gear,
RPM, torque, wheel force, road resistance and explicit protective-cap status.
If it recurs, export CSV at the event and check these channels together.

## Windows launch and shutdown

Windows venv Python starts a child interpreter. Killing only the launcher parent
can leave the child serving port 8765. The owned backend process tree is now
terminated on launcher exit. Verified: both 8765 and rusEFI 29002 had no listener
after Enter. No unrelated processes are killed by the launcher.

Reuse now checks authenticated project path, API revision, ECU configuration
and HIL mode. A stale backend is rejected with an actionable message; a matching
one is reused without stopping it when the second launcher exits. The new
rusEFI launcher owns only the simulator it starts and refuses an occupied port.
It checks readiness and reports missing dependencies.

All scripts resolve assets relative to PSScriptRoot. PowerShell cannot discover
an unqualified `./start-virtual.ps1` in another directory: use the absolute path
or double-click `Launch-E20.cmd`. The absolute rusEFI launcher was tested from
`C:\Users\shara`, outside this project.

## Fuel display and reconnection

Fuel integration and mode differences passed the original baseline tests; the
whole fuel model was not broken. Idle is intentionally 0.7 L/h in every mode.
The prior one-decimal flow and three-decimal total displays concealed small
changes. Flow now displays three decimals and volume five, with distance,
energy, trip km/L and L/100 km. Near-zero-distance economy is unavailable.
Mode changes still require CAN acknowledgements. Input loss can also explain
identical idle fuel readings, but the original session was not captured.

Browser controller selection ignores disconnected entries. Browser and Godot
clear button-edge history on disconnect, avoiding stale Options/Cross state on
reconnect. Hardware HIDAPI disconnect-on-open is **not verified fixed**; see
[DualSense validation](DUALSENSE_VALIDATION.md).

## Final feedback-bound fix

On 19 November, review found delivered fueling did not clamp the combined trim
correction as the synthetic lambda calculation did. Both now use 0.75-1.25.
A saturation test verifies delivered fuel obeys the limit. Normal comparison
results are unchanged; the final suite passes all 51 tests.
