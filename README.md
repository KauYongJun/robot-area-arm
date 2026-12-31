# Robot area calculator

An ARM assembly program for a robot drawn with simple shapes. It works out the area of each part, sorts the areas from big to small, and adds two new ones to the list.

Group assignment for UECS1013 Introduction to Computer Organization and Architecture at UTAR (April 2026). Written for the STM32F407, a chip with a Cortex-M4.

## Getting started

You need Keil MDK 5 with Arm Compiler 6 and the `STM32F4xx_DFP` pack. The free edition is enough, and no board is needed.

1. Open `1.uvprojx`. Keil adds its own startup files.
2. Build with F7.
3. Under Options for Target, Debug, choose Use Simulator. Then start the debugger with Ctrl+F5.
4. Run it with F5 and stop it. It ends in an endless loop at `STOP`.
5. Open a Memory window, type the address `0x20000000` and show it as unsigned long. The first 11 numbers are `UNSORTED_LIST`, the next 11 are `SORTED_LIST` and the last 13 are `FINAL_LIST`.

## What it does

All the code is in `1.s`.

| Part | Sizes (cm) | Area (cm²) |
|---|---|---|
| Bow, two triangles | 25 × 22 ÷ 2 + 18 × 22 ÷ 2 | 473 |
| Right antenna, four squares | 38, 34, 26, 14 | 1444, 1156, 676, 196 |
| Left antenna, two squares | 38, 34 | 1444, 1156 |
| Face, rectangle | 92 × 55 | 5060 |
| Body, trapezoid | (70 + 150) × 105 ÷ 2 | 11550 |
| Two arms | 24 × 58 × 2 | 2784 |
| Two legs | 30 × 130 × 2 | 7800 |

1. The 11 areas go into `UNSORTED_LIST`.
2. They are copied to `SORTED_LIST` and sorted with bubble sort. The smallest one, 196, is then the last.
3. The sorted list is copied to `FINAL_LIST`. The program looks for 556 and 628, and adds each one at the end if it isn't there yet.

This is what the memory holds at the end:

```
UNSORTED_LIST  473 1444 1156 676 196 1444 1156 5060 11550 2784 7800
SORTED_LIST    11550 7800 5060 2784 1444 1444 1156 1156 676 473 196
FINAL_LIST     11550 7800 5060 2784 1444 1444 1156 1156 676 473 196 556 628
```

## How it works

- There is one subroutine per shape. The sizes go in through R2, R3 and R5, and the area comes back in R4.
- The bow has two triangles, so the first area is kept in R11 while the second one is worked out.
- Dividing by 2 is a shift to the right (`LSR #1`), and doubling the arms and legs is a shift to the left.
- One area is 4 bytes, so the loops count 0, 4, 8 up to 44 for the 11 areas.

## Known limits

- A shift drops the half, so an odd number divided by 2 is rounded down. It makes no difference with these sizes.
- The sort always does 11 passes, also when the list is already in order.
- The two new areas go at the end, so `FINAL_LIST` is not sorted any more.

## Team

Kau Yong Jun, Chew Zi Jing, Chai Xiu Yi and Chang Zhi Qing.

I wrote the code and led the others on the report. The code is the version we handed in. This README was written later with the help of an AI tool.
