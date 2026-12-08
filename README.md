# Reflex Duel – 2 Player Reaction Game

A simple reaction-time game made using Verilog.

The game has two players. Once the GO light turns on, the first player to press their button wins. Pressing before the light turns on results in a false start.

The game also measures reaction time in milliseconds and saves the best time.

## How it works

- Press start to begin a round.
- The game waits for a random delay (around 2–6 seconds).
- When the GO light turns on, both players can react.
- The first player to press wins.
- Pressing too early results in a false start.
- The fastest reaction time is saved as the high score.

## Modules

| File | Purpose |
|---|---|
| `debouncer.v` | Handles button inputs |
| `lfsr_random.v` | Generates random delay |
| `tick_gen.v` | Generates 1 ms tick |
| `game_fsm.v` | Main game logic |
| `bin2bcd.v` | Binary to BCD conversion |
| `seven_seg_driver.v` | Controls 7-segment display |
| `top.v` | Connects all modules |

## Simulation

**Requirements:** Icarus Verilog and GTKWave.

Run from the project directory:

```bash
iverilog -g2012 -o sim.out src/*.v tb/tb_top.v
vvp sim.out
gtkwave dump.vcd
```

**Test results:**
```text
=== 18 checks, 0 failed ===
ALL TESTS PASSED
```

The testbench checks player wins, false starts, ties and high score updates.

## FPGA

Designed with the Basys 3 board in mind.

| Function | Pin |
|---|---|
| Start | BTNU |
| Player 1 | BTNL |
| Player 2 | BTNR |
| Reset | BTNC |
| High score | SW0 |
| LEDs | LD0–LD3 |

## Tools used

Verilog, Icarus Verilog, GTKWave, VS Code and Vivado.

## Author

Pranesh S  
ECE Student
