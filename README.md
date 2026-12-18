# Altitude-Hold Autopilot Simulation (MATLAB/Simulink)

A simplified autopilot built in Simulink. It climbs an aircraft from 5,000 ft to 6,000 ft, holds that altitude, and recovers when a 5 ft/s downdraft starts at 100 s. This is a learning project, not a real aircraft model.

![Altitude response](results.png)

## What it does
- Compares the target altitude with the current altitude to get an error.
- Turns the error into a requested climb rate (proportional term plus integral term).
- Limits the climb rate to 25 ft/s (1,500 ft/min).
- Models the aircraft's delayed response with a first-order lag, then integrates climb rate into altitude.

## Requirements
| ID | Requirement |
|----|-------------|
| REQ-01 | Altitude shall be within ±20 ft of target from 75 s after the new target is set (until the downdraft). |
| REQ-02 | Overshoot shall not exceed 50 ft. |
| REQ-03 | Commanded and aircraft vertical speed shall not exceed 25 ft/s. |
| REQ-04 | During the downdraft, altitude error shall not exceed 50 ft. |
| REQ-05 | Altitude shall return within ±10 ft no later than 60 s after the downdraft starts, and stay there. |

## Verification results
`run_tests.m` simulates each design and checks every requirement (measured value against limit, in ft or ft/s).

| Requirement | P only (Kp 0.12, Ki 0) | PI with gate (Kp 0.12, Ki 0.005) |
|---|---|---|
| REQ-01 (limit 20) | 0.1 PASS | 10.9 PASS |
| REQ-02 (limit 50) | 0.0 PASS | 15.2 PASS |
| REQ-03 (limit 25) | 25.0 PASS | 25.0 PASS |
| REQ-04 (limit 50) | 41.7 PASS | 32.0 PASS |
| REQ-05 (limit 10) | 41.7 **FAIL** | 1.7 PASS |

## What I found
1. The P-only design failed REQ-05. To cancel a steady 5 ft/s downdraft it needs a leftover error of about 5 / Kp = 41.7 ft.
2. Adding integral control removed the leftover error, but the integrator wound up during the long climb and caused about 600 ft of overshoot, which breaks REQ-02.
3. I gated the integrator so it only accumulates error when the plane is within 100 ft of the target. Overshoot fell to about 15 ft and all five requirements passed.

## Limitations
The model leaves out pitch dynamics, sensor noise, changing wind and actuator limits. A real system would use more robust anti-windup methods than a simple gate.

## Files
- `altitude_hold.slx`: the Simulink model
- `run_tests.m`: runs both designs and checks the requirements
- `results.png`: altitude response of both designs

## How to run
Open `altitude_hold.slx` in MATLAB, then run `run_tests` from the Command Window.

