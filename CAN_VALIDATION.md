# CAN and BUSMASTER validation

The original `shared-protocol/bench.dbc` and protocol IDs are preserved. Added
cantools 40.7.1 parses the DBC and decodes actual generated mode requests and
acknowledgements in regression tests. Existing python-can virtual-bus tests
still exercise physical-transport code; this is not hardware acceptance.

## Offline BUSMASTER workflow

1. Generate `reports/busmaster-demo.log` using
   `.venv\Scripts\python scripts\validate-upgrade.py`. This trace comes from
   real calls to this project's protocol handler, labeled virtual data.
2. Alternatively export the latest bounded live virtual trace using the
   **BUSMASTER trace** link in HIL engineering. It contains at most 250 frames;
   export soon after mode/scenario changes to retain them.
3. Use genuine [BUSMASTER](https://rbei-etas.github.io/busmaster/). In its database
   workflow import `shared-protocol/bench.dbc`; if the selected release requires
   DBF, use its DBC-to-DBF format converter, then associate that database.
4. Load the native `.log` into the release's offline log/replay viewer. Keep
   hardware disconnected during this offline demonstration. Inspect IDs 600
   (mode request), 601 (ack), 602 (scenario request), 603 (ack), 7E0/7DF
   (OBD request) and 7E8 (response). Hex IDs are shown in the log.
5. Demonstrate matching sequence, requested value, error=0 and active value.
   For 7E8, decode ISO-TP single-frame length and service/PID using PROTOCOL.md;
   the DBC does not pretend to describe all OBD payload variants.

The text writer follows the layout of BUSMASTER's own
[Sample.log](https://github.com/rbei-etas/busmaster/blob/master/Tests/AutoIt/Module_AutomationV2/TestData/Sample.log):
timestamp, direction, channel, hex ID, standard-frame marker, DLC and data.
Formatting and protocol bytes are tested. **BUSMASTER GUI import/replay was not
executed here**, so compatibility is a documented workflow rather than an
observed GUI result. No live BUSMASTER adapter connection is claimed.

The Bosch/ETAS connection concerns BUSMASTER's development origins, not an
assertion that this project uses a Bosch production ECU. Official source:
[RBEI/ETAS BUSMASTER repository](https://github.com/rbei-etas/busmaster).

## Physical acceptance still required

Choose a commercial USB-to-CAN adapter supported by both the selected tools and
its Windows driver. BUSMASTER and Python may require exclusive ownership;
do not assume simultaneous access. Verify bitrate, MCP2515 oscillator,
termination, voltage translation and actual TX/RX with the ESP32. No ESP32
upload, physical OBD wiring test or hardware capture was performed. The physical
backend continues to report offline on adapter failure, with no virtual fallback.
