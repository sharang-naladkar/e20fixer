# TunerStudio integration validation — 19 November 2026

## Executed evidence

| Check | Result |
|---|---|
| Official installer | 3.3.01, 86,935,288 bytes; valid EFI Analytics Authenticode signature; SHA256 manifest saved |
| Installer launch | Installed at C:/Program Files (x86)/EFIAnalytics/TunerStudioMS; native MS Lite3.3.01 window detected; launcher started it after releasing ECU |
| Existing combined bench | Responding on 8765 with genuine rusEFI on 29002; Python authoritative |
| Genuine firmware | `rusEFI master.2026.11.18.f407-discovery.3565853630`; exact bundled INI match |
| Stable sensor exchange | Actual readback: RPM2500, TPS40%, MAP65kPa, lambda1 |
| Calibration experiment | Actual readback AFR14.1→13.5; fuel20.45→21.36mg; pulse9.440→9.733ms |
| Restoration | Starting AFR14.7 restored and read back; calculated fuel19.62mg |
| Backup | Full primary page (16724 bytes) saved before changes; other pages/native MSQ not backed up |
| Exclusive handoff | Dashboard released socket; separate real firmware integration test passed; dashboard reconnected |
| Genuine firmware integration test | 1 passed, using the actual simulator after exclusive handoff |
| Existing vehicle/controller regression | 52 Python tests passed / 1 external test skipped in default run; 4 controller tests passed |
| Frontend build | Passed JavaScript syntax checks and asset preparation |
| Godot | Native process/window found; tool could not inspect rendered window; no new manual steering/speed visual assertion |
| Browser | Launcher requested browser; API and updated assets verified; complete visual click-through not verified in this session |

`reports/rusefi-live-experiment.json` contains the new fixed-input experiment and path to the binary backup. `reports/rusefi-exchange.json` contains the separate external-client test. `reports/tunerstudio-regression.xml` records the final regression run including added ownership tests. Historical 17.65→18.43mg figures are not reused as today's result: operating inputs differ.

## What has NOT been verified

- TunerStudio project wizard, gauges, native table rendering, MSQ backup or manual calibration editing. Process/window startup verified; native window automation returned "window is not a usable app window".
- Lite's virtual COM driver installation/Windows11 operation. Official rusEFI docs describe this path. Direct official download eventually succeeded; unsigned outer installer saved but not installed.
- Native 3D table feature availability in the free edition.
- Multiple simultaneous firmware clients. The implementation deliberately uses exclusive sequential access; there is no protocol multiplexing proxy.
- TunerStudio auto-opening its saved project. Native project selection and connection preferences remain to be saved after installation.
- Native TunerStudio foreground interaction (code prepared, including Java child-process detection; inaccessible GUI).
- Physical CAN, controller hardware, actual engine torque, fuel economy, emissions, or rusEFI closed-loop vehicle control.

## Ownership behavior and limitations

The authenticated session endpoint waits for an in-flight monitor/experiment to complete before closing the rusEFI socket. Mutations fail while released. Firmware values disappear from the dashboard instead of being replaced by Python fallback values. A separate client successfully read and wrote firmware after release; dashboard telemetry resumed after reconnection. A regression test verifies release during an in-flight worker request and blocks writes afterward.

The native launcher releases the ECU BEFORE starting TunerStudio to account for its automatic reconnect. The user must close the tuner's ECU connection and disconnect HW VSP before reconnecting the dashboard. There is no reliable native application connection-status API here: process launch is explicitly NOT reported as connected. During release, simulator sensor overrides are held at their last values. Vehicle physics and virtual CAN continue independently.

The raw primary-page backup is archival, not a full TunerStudio tune. The demo changes only the stoichiometric AFR byte and restores it with readback. A transport/process failure during restoration can still prevent restoration; such failure is surfaced, never treated as success. No flash burn is sent by the Python adapter.

The original input-ownership scheme and vehicle/pedal equations were not changed. Light UI, native Godot, browser3D and the existing CAN/OBD contracts remain in place.

Final repeat-launch check: start-demo.ps1 -NoBrowser -NoTunerStudio reused Godot PID23808 and the existing backend; genuine firmware telemetry was active afterward, AFR14.7, virtual CAN connected. The final default regression result is 52 passed, 1 skipped; the skipped external firmware test was separately executed and passed. Native TunerStudio installation and process/window launch are verified, while native firmware connectivity is not.

## Latest continuation evidence

No Git repository metadata exists here (`git status` reports not a repository). No unrelated components replaced. Fresh firmware backup: reports/rusefi-baseline-1795068967905825000.bin. Current experiment again read20.45→21.36mg at2500rpm/65kPa, with AFR14.7 restored. Pulse readings in the newly saved report differ from the earlier run; use the timestamped report, not hardcoded display values. Native preferences backed up under reports/tuner-backup.

Prepared local project scaffold config/tunerstudio/E20_DRIVE_rusEFI using exact matching INI and native example property schema. Native loading, COM100 creation, ECU connectivity, gauges, VE/ignition GUI tables and native AFR editing remain unverified. COM3/COM4 detection failures observed in TunerStudio's own log. Desktop automation returned no available windows. Driver installation explicitly left for the user's interactive approvals. Latest regression52 passed,1 skipped; no live firmware pytest rerun claimed in this continuation (the real API calibration experiment did execute successfully).

## Native connection observed — user screenshot

TunerStudio MS Lite3.3.01 successfully loaded E20_DRIVE_rusEFI and displayed Online with rusEFI v20261118@3565853630. Gauges show RPM849, CLT90C, TPS0%, MAP30kPa, AFR14.700 and ignition14.6deg. COM10→127.0.0.1:29002 previously returned the exact firmware signature with valid CRC. This establishes native online display; changing live inputs, native tables and GUI write/restoration are still pending verification. Red Flex error is visible and remains unresolved; no fault-free configuration claim. During exclusive tuner ownership, external sensor overrides remain held and do not track Python driving.

Project repair: original scaffold lacked the required #Project first-line header; restored header, ecuSettings entry, COM10 properties and backup. The matching firmware INI was not altered.

Rerun audit: complete launcher executed and reused Godot23808 and native TunerStudio6172 without duplicates. Browser launch requested. Regression52 passed/1 skipped, controller4 passed, frontend build passed. Native CurrentTune.msq backed up in reports/tuner-backup. Attempt to persist HW VSP configuration was denied by Windows Program Files permissions; no settings were changed. Save COM10/127.0.0.1:29002/NVT-off in the utility using its administrator controls. Flex error remains unresolved; no competing ECU connection or tune write attempted while TunerStudio owns COM10. Launcher now reports expected ownership release as informational rather than a generic firmware warning.

## Superseding update: simultaneous sensor exchange

Python now uses native rusEFI TCP29001; TunerStudio retains COM10→TCP29002. Both endpoints returned the exact firmware signature. A live sensor test while TunerStudio held29002 produced TPS50%, MAP65kPa and rising firmware RPM. Earlier statements that handoff necessarily freezes sensors are superseded. Calibration ownership remains exclusive: Python sensor/telemetry operations continue, but Python calibration/experiment writes are rejected while TunerStudio owns tuning. Ownership change waits for outstanding adapter operations.

Regression52 passed/1 skipped; controller4 passed; JS build passed. Native gauge animation still needs visual confirmation after this update. Flex error, permanent HW VSP settings, native GUI write/restore, hardware and cold-start automatic project reopening are NOT certified fixed. No physical performance claims. Latest launcher restarts only the verified backend and preserves native tuner/Godot.
