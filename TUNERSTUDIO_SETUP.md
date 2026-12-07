# TunerStudio setup — 19 November 2026

## Current availability

Genuine TunerStudio MS 3.3.01 Windows installer downloaded to `.tools/tunerstudio/TunerStudioMS_Setup_v3.3.01.exe` (86,935,288 bytes). Windows Authenticode: Valid, EFI Analytics, Inc. SHA256 recorded in `reports/tunerstudio-installer-hash.json`. Installation subsequently completed. The real MS Lite 3.3.01 window was detected, and the launcher opened the executable at `C:/Program Files (x86)/EFIAnalytics/TunerStudioMS/TunerStudio.exe`. Native window inspection failed with "window is not a usable app window". Native project creation and ECU connection remain pending. No successful TunerStudio firmware connection is claimed.

[Official download](https://www.efianalytics.com/TunerStudio/download/) lists Windows 11 support. [TunerStudio](https://www.efianalytics.com/TunerStudio/) offers free MS Lite. [rusEFI simulator instructions](https://github.com/rusefi/rusefi/wiki/Virtual-simulator) document direct TCP/WiFi as a paid-edition feature; Lite uses [HW Virtual Serial Port](https://www.hw-group.com/software/hw-vsp3-virtual-serial-port). The web tool initially returned HTTP403; a direct official download succeeded. `.tools/tunerstudio/hw-vsp3s_3-1-2.exe` is the official single-port installer linked by that page. Its outer Authenticode status is NotSigned. It has NOT been installed; Windows11 driver compatibility and required approvals remain unverified. No paid feature or unsupported byte proxy is required by E20 DRIVE.

## Minimum installation actions

1. TunerStudio MS Lite is installed. Open it from its installed executable or the demo launcher. Complete any remaining first-run prompts yourself.
2. If executable discovery fails, set `E20_TUNERSTUDIO_EXE` to the installed TunerStudio executable before running the demo. `scripts/open-tuner.ps1 -CheckOnly` prints a discovered executable without opening it.
3. For Lite connectivity, install and configure the official HW VSP tool according to rusEFI's instructions: a virtual COM port (their example is COM100) forwarding to 127.0.0.1:29002. This driver installation is a separate, unverified prerequisite. Do not run the serial connection and Python adapter concurrently.
4. Create a native TunerStudio project named E20 DRIVE rusEFI, using the exact ECU definition below. Select the created COM port for Lite. Direct TCP 127.0.0.1:29002 is only an alternative if the installed edition actually supports it. No purchase is needed for the existing dashboard demonstration.

## Matching ECU definition

Use `.tools/rusefi/rusefi.snapshot.f407-discovery/rusefi_f407-discovery.ini`.

Expected firmware signature: `rusEFI master.2026.11.18.f407-discovery.3565853630`.

This matches actual firmware readback. Do not use another board/version INI. The native TunerStudio project has not been generated or verified; create it with the application's wizard after installation. Let the native application save/reopen its project; the launcher does not fabricate project properties.

## Startup and ownership

Run `powershell -ExecutionPolicy Bypass -File .\start-demo.ps1` from this repository. It starts/reuses the matching combined bench, verifies firmware communication, opens the browser with its access token, reuses the project's Godot executable if running, and discovers/opens real TunerStudio when installed. Missing TunerStudio only generates a warning.

Before opening an installed tuner, `scripts/open-tuner.ps1` authenticates to the matching backend and releases its ECU session. This prevents TunerStudio's automatic reconnect from competing with Python. The dashboard remains live for vehicle physics, CAN and comparisons, but its rusEFI data is unavailable during handoff. The simulator retains the last external sensor overrides; it no longer tracks the moving Python car. Do not describe frozen overrides as synchronized live vehicle sensors.

To use dashboard rusEFI controls again: disconnect/close the TunerStudio project AND disconnect its virtual serial bridge, then click **ECU calibration lab → Reconnect dashboard ECU**. Wait for ACTIVE TELEMETRY / SENSOR EXCHANGE and a genuine signature. To hand over again, click **Release ECU to TunerStudio** before connecting the tuner.

`powershell -ExecutionPolicy Bypass -File .\scripts\open-tuner.ps1` opens or foregrounds the tuner without an unrestricted browser execution endpoint. TunerStudio remains open at bench shutdown to avoid losing unsaved changes. Save the tune and close it manually. Press Enter in the owning bench launcher to stop only processes it started; reused services are preserved. Use `-NoTunerStudio` for the proven dashboard-first presentation; `-Lan` is optional for a phone.

## Native tuning screens (defined by matching INI; GUI verification pending)

- Open the native live dashboard and verify RPM, TPS and MAP against fixed simulator inputs. Do not assume every gauge is valid merely because it is displayed.
- **Fuel → VE**: native 16×16 VE table; **Fuel → VE 3D view** is defined, but edition support remains unverified.
- **Ignition → Ignition advance**: native 16×16 spark table; inspect it without arbitrary edits.
- Fuel characteristics exposes **Stoichiometric ratio** (`stoichRatioPrimary`), U08 byte offset 2165, scale 0.1. Use the application's settings search for this exact field if its nested menu differs. This is not the Target AFR table or a fuel-blend sensor.
- Before manual edits, use the native Save Tune/Save As feature to create a baseline MSQ. Native menus, save behavior, table display, write/readback and burn semantics must be verified after installation. The installed TunerStudio.properties explicitly enables autoBurnOnCloseDialog and autoBurnOnPageChange. Native GUI edits may persist when a dialog closes or the page changes; restore deliberately. Python experiment writes remain RAM-only.

## Proven alternative experiment

**ECU calibration lab → Run verified AFR experiment** obtains the adapter lock, reads the entire 16,724-byte primary calibration page, saves a timestamped raw binary backup in reports, fixes external sensors at 2500 rpm / TPS40% / MAP65kPa / lambda1, writes 14.1 then 13.5 with readback, reads genuine firmware fuel/pulse calculations, and restores the starting AFR in a finally block. The binary is an archival primary-page backup, NOT a complete multi-page native MSQ or a one-click restore image. The original AFR byte is the only value modified/restored.

Evidence: `reports/rusefi-live-experiment.json`. Sensor exchange with Python resumes after the lock releases. Python remains authoritative for vehicle torque, speed and fuel economy. No fuel-flow measurement or physical economy benefit is established by this experiment.

## Current continuation: prepared native project

Repository-local project scaffold: `config/tunerstudio/E20_DRIVE_rusEFI`. Its `projectCfg/mainController.ini` is an exact copy of the matching bundled rusEFI definition. Native project.properties follows the installed TunerStudio example schema with COM100/115200. This scaffold has NOT yet been opened or validated by TunerStudio and contains no saved native tune. Do not call it a connected project.

After completing HW VSP Single installation and reviewing required Windows prompts:

1. Keep TunerStudio offline. In E20 Calibration Lab click Release ECU to TunerStudio.
2. Configure HW VSP Single for an unused COM100, host127.0.0.1, TCP29002, following the official rusEFI guide. Do not assume existing COM3/COM4 are simulator ports. Verify the virtual port was created successfully.
3. In TunerStudio use File → Vehicle Projects → Open Project and select the repository-local E20_DRIVE_rusEFI directory. If its scaffold is rejected, create the project through the wizard at that location and select the supplied mainController.ini; do not substitute a MegaSquirt example definition.
4. Select COM100/115200 and test communication. Verify the full firmware signature. Save the native project after successful setup. Gauge/table verification and automatic project reopening remain pending.
5. If unsuccessful, disconnect TunerStudio and HW VSP before clicking Reconnect dashboard ECU. The fallback demo remains available.

This continuation detected no installed HW VSP utility. Its driver setup needs user interaction under the explicit task constraints. Desktop automation returned an empty window inventory. The native TunerStudio log shows failed COM3/COM4 detection, not a successful ECU connection.

Native project now observed online in TunerStudio via COM10 (not COM100). Next native screens: Fuel→VE; Ignition→Ignition advance; Fuel→Injector Setup→Injection configuration→Fuel characteristics→Stoichiometric ratio. Save a native baseline tune before edits. Gauge screenshot establishes online readings, not yet dynamic input tracking or GUI calibration verification. Red Flex error remains to investigate.

Current connection update: native29001 carries continuous Python sensor exchange/readback; native29002 via COM10 carries TunerStudio. Sensor updates no longer stop during tuning ownership. Python calibration writes remain disabled while TunerStudio owns calibration. This supersedes the frozen-sensor limitation above.
