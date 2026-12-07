# Implementation status — 18 November 2026

## Implemented and software-tested

- Deterministic 50 Hz Python longitudinal model with configurable mass, gearing,
  aerodynamic/rolling/brake forces, torque maps, rev limit, distance and fuel use.
- Eight fuel/calibration/fault scenarios; four E20 modes with verified partial-input ordering.
- Filtered adaptation, persistence, hysteresis, recovery and protective torque limit.
- Virtual ECU, required Mode 01 PIDs, Mode 03/04/07, single P0171 stored/pending code.
- Versioned CAN controls, sequence validation, idempotent retry acknowledgements,
  virtual ESP32-equivalent OBD endpoint, heartbeat and bounded CAN monitor.
- python-can physical adapter implementation with explicit offline behavior and reconnect.
- Responsive workstation/mobile UI, live WebSocket gauges/charts, keyboard and
  configurable browser controller mapping, procedural WebGL vehicle and camera.
- Native Godot 4 procedural twin, native controller/keyboard input and configuration.
- ESP32 PlatformIO firmware, MCP2515 driver, protected hotspot, six-page dashboard,
  real CAN OBD polling, command retries/acknowledgements, stale data handling and diagnostics.
- Deterministic all-mode/all-blend comparisons, interpolated sprint thresholds,
  separate manual observer/history, CSV and standalone HTML/SVG engineering report.
- Windows setup/start/physical/demo/test scripts, model/protocol/operator/hardware docs.

## Verification evidence

- **50 Python tests passed in the upgrade run (including real rusEFI exchange)**, including API/WebSocket end-to-end control, diagnostics,
  timeout/watchdog and python-can bidirectional adapter code using virtual buses.
- **4 JavaScript controller tests passed**; workstation asset build/syntax checks passed.
- **ESP32 firmware compiled**, RAM 47,336 / 327,680 bytes, flash 796,265 / 1,310,720 bytes.
- **Godot 4.7.2** imported and ran headlessly without script parse/runtime errors.
  Windows editor known-folder queries emitted environment warnings; see test report.
- Browser verified at 1920×1080 and 390×844: live telemetry, 3D rendering,
  keyboard acceleration, mode acknowledgement, eight-run comparison and phone mode selection.
- Windows virtual launcher started its server, detected readiness and shut it down
  on Enter using `-NoBrowser -NoGodot`. All PowerShell files parsed successfully.

## Not verified — hardware/environment acceptance still required

- No ESP32 flash/upload or powered hardware operation performed.
- No real MCP2515/USB-CAN frames, electrical voltages, oscillator marking or termination tested.
- No actual DualSense device calibration, USB/Bluetooth mapping or disconnect tested.
- ESP32 Wi-Fi serving and phone reception are compiled code, not device-tested results.
- Native Godot graphical window/gamepad input was not manually exercised; browser 3D/keyboard
  and Godot headless operation were verified separately.
- Physical launcher/adapter configuration depends on the eventual adapter and its driver.
- LAN phone/firewall behavior and BUSMASTER/DBC import require the user's bench.

## Scope limits and outstanding differences from the full brief

- The Godot twin is a separate native window. The unified workstation uses a
  procedural Three.js twin of the same Python state, not embedded Godot.
- The original vehicle is lightweight procedural geometry, not a detailed production CAD asset.
- Physical ESP32 Performance Lab provides coarse received-speed sprint timing;
  full repeatable multi-mode comparisons, run reports and exports are on the laptop.
- Only the required single-DTC OBD subset is implemented. ISO-TP multi-frame,
  readiness monitors, arbitrary DTCs and formal standards conformance are not implemented.
- The UI uses vanilla modules/CSS/Canvas/Three.js rather than React/Vite/ECharts.
- Transport/COM selection is configured in JSON and launch scripts, not edited live in the UI.
- Input clients use a 500 ms ownership lease; competing clients cannot overwrite fresh input.
- Run histories are bounded and session-local; explicit CSV/HTML export persists results.
- Physical reconnect is operator-triggered. No automatic adapter hotplug discovery.
- BUSMASTER native-format offline trace export is implemented; GUI import and physical adapter use remain untested. The locked stack does not use CARLA/SUMO.

These limits are visible/documented; this is a tested software bench with compiled
hardware support, not a claim of completed physical HIL acceptance or a fully
calibrated automotive validation product. See `hardware/CHECKLIST.md` for acceptance.

## Upgrade implementation boundaries

- Verified genuine rusEFI Windows execution, signature/CRC validation, sensor
  overrides, injection/fuel/ignition telemetry and AFR RAM write/readback.
- Partial integration: rusEFI is a shadow ECU. Vehicle control remains Python;
  no validated firmware-output-to-torque closed loop or Console GUI session.
- Implemented Python E20 mismatch, feedforward and synthetic lambda feedback,
  injector estimate, before/after and same-route tests, source labels and exports.
- Preserved original fault scenarios, protection, modes, viewers and CAN firmware.
- Fixed input arbitration and owned Windows child-interpreter shutdown.
- No connected DualSense or real CAN hardware validation. Adaptive triggers are
  not implemented. See dedicated validation reports for exact acceptance steps.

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

## 19 November 2026 — TunerStudio extension

- Working: combined start-demo launcher; optional missing-tuner handling; exclusive ECU handoff/reconnect; fixed-input firmware experiment with primary-page backup/readback/restoration; corrected offline status label; repeat backend reuse.
- Verified genuine firmware result: AFR14.1→13.5, fuel20.45→21.36mg, injection9.440→9.733ms at2500rpm/65kPa; original14.7 restored. See reports/rusefi-live-experiment.json.
- Prepared, not native-GUI verified: TunerStudio executable discovery/foreground, automatic launch after ECU release, matching INI/menu instructions.
- Pending user/environment: free Lite virtual serial driver installation/configuration; native project/gauges/tables/manual tune verification. No paid feature made mandatory.
- Unsupported/unverified: concurrent tuner and adapter sessions; rusEFI driving vehicle torque/economy; physical hardware and road gains.
- Read TUNERSTUDIO_SETUP.md, TUNERSTUDIO_VALIDATION.md and FACULTY_DEMO.md for exact limitations and presentation steps.

TunerStudio is now installed at C:/Program Files (x86)/EFIAnalytics/TunerStudioMS/TunerStudio.exe; real MS Lite3.3.01 window and automatic process launch observed. Native window automation was unavailable. Official HW VSP Single installer downloaded, not installed (outer installer unsigned); free serial connection and native rusEFI project remain pending. Final regression:52 passed,1 external test skipped by default and separately passed;4 controller tests passed. Repeated launch reused Godot and backend.

Latest continuation: matching native project scaffold prepared at config/tunerstudio/E20_DRIVE_rusEFI; NOT yet native-app validated. HW VSP installation and COM100 creation remain pending user interaction. Firmware API experiment repeated successfully with baseline backup/restoration; Python regression52 passed,1 skipped. See TUNERSTUDIO_SETUP.md for next actions.
