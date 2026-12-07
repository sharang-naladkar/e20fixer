# DualSense validation

## Implemented and tested in software

R2/L2 analog normalization, configurable mapping, signed-axis half-trigger
0.5, deadzone, steering and keyboard fallback are retained. Four JavaScript
controller tests pass. Backend ownership prevents competing clients from
overwriting a live driver's inputs. Unrelated disconnects cannot zero them.
Stale driving input expires after 500 ms. Browser disconnect entries are ignored;
browser and Godot clear button-edge history when a controller disappears.
Godot polls connected pads every frame and only transmits while driving is
enabled and its window is focused. Reconnection is therefore detected rather
than requiring a restart, but real USB reconnection is not device-tested.

## Hardware limits

No present Sony VID_054C device was returned by the Windows device query during
this run. The earlier HIDAPI disconnect-on-opening symptom cannot be reproduced
without the controller. No HID driver was disabled, error suppressed or device
ownership workaround falsely marked verified. Close other controller remappers
and choose one driving client when testing, then retain logs if opening fails.

Adaptive-trigger output is **not implemented or verified**. Adding a second HID
writer without testing ownership and release behavior could impair the core
controls. No unsupported resistance toggle is presented. Standard driving
remains available and does not open an extra HID output handle.

## Acceptance procedure when USB controller is available

1. Use a data-capable USB cable. Start the bench; select browser or Godot input.
2. Open input inspection. Released R2/L2 must both read 0, half R2 about 0.50
   with brake 0, and fully pressed R2 about 1.00. Adjust signed/unsigned range
   and indices rather than changing vehicle physics to compensate.
3. Drive nominal E20 with no protection. Observe positive acceleration through
   first shift and past 40 km/h. If slowing, capture pedal, brake, gear, RPM,
   torque, forces and protection together.
4. Unplug while accelerating: input must release within 500 ms. Reconnect and
   verify analog readings, Options/Cross edge actions and steering again.
5. Switch focus between viewers. Confirm only the selected client controls the
   vehicle. Check keyboard fallback without the controller.

Until these steps are recorded, do not present actual DualSense USB, HIDAPI
repair or adaptive triggers as hardware-verified functionality.
