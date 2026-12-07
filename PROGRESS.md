# E20 DRIVE progress

2026-11-18: Empty workspace inspected. Python 3.14 and Node 24 available.
Implemented fixed-step physics, scenario adaptation, four pedal maps, single-frame
OBD subset, sequence-aware CAN controls, virtual endpoint, physical python-can
adapter, FastAPI/WebSocket service and controlled experiment runner.
Dependency installation started. Hardware is not assumed connected.
Implemented responsive live workstation/mobile UI, controller calibration,
procedural browser/native 3D views, ESP32/MCP2515 firmware, diagnostics and reports.

Validation: 39 Python tests passed; four JS controller tests passed; frontend
build passed. Fixed a mistaken test bitmap expectation and an ESP32 SDK symbol
collision discovered by actual compilation. Final ESP32 build succeeded at
47,336 bytes RAM / 796,265 bytes flash. Godot imported and ran headlessly.

Browser QA verified full keyboard→physics→live gauges/3D, acknowledged desktop
and mobile mode changes, and eight-run comparisons at desktop/mobile sizes.
PowerShell virtual launcher readiness/shutdown verified with optional windows disabled.
Documentation, original requirements, protocol DBC/vectors and actual generated
CSV/JSON/HTML results preserved. Physical hardware, native gamepad calibration,
ESP32 upload and BUSMASTER remain untested; scope differences are listed in
IMPLEMENTATION_STATUS.md, not hidden.

2026-11-18 upgrade: baseline preserved (39 Python / 4 JS). Implemented genuine
rusEFI shadow sensor/output exchange and AFR write/readback, Python lambda
feedback and before/after/same-route comparisons, inspector and exports.
50 Python tests passed including the standalone genuine firmware test. Browser
calibration write and comparison plots verified. Found/fixed competing input
writes and Windows venv child process leak; start/reuse/stop tested from an
unrelated directory. Godot headless and unchanged ESP32 firmware rebuild pass.
BUSMASTER offline trace generated; GUI import not tested. No actual DualSense
or CAN adapter available; adaptive trigger output not implemented. Full rusEFI
vehicle control remains unvalidated and is explicitly labeled shadow-only.

## Final continuation check - 19 November 2026

Reviewed the existing upgrade without replacing working features. Fixed one
additional consistency defect: delivered feedback fuel now uses the same
0.75-1.25 correction bound as the synthetic lambda calculation. Added a
saturation regression. Final run: **51 Python tests passed**, including actual
rusEFI sensor exchange, calibration write/readback and original-AFR restoration.
Evidence: reports/final-tests.xml and reports/rusefi-exchange.json. One upstream
Starlette deprecation warning remains. Four JS tests, frontend build, Godot
headless runtime and ESP32 build passed in this continuation. Regenerated the
comparison artifacts. Test-owned simulator processes were stopped afterward.

Remaining boundaries are unchanged: rusEFI is shadow-only; Python controls the
vehicle. BUSMASTER GUI/live adapter use, physical CAN/ESP32 and real DualSense
operation are unverified. Adaptive trigger output is not implemented. No blanket
fuel-economy improvement is claimed. Launch using Launch-E20.cmd or the full
path to start-rusefi.ps1; Python-only fallback is start-virtual.ps1.
