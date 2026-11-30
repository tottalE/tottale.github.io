#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "AdeptBLE trackball build",
  categories: ("Projects",),
  created: "2026-11-14",
)

#infobox(
  title: "AdeptBLE",
  ("Developer", [taichan1113 (original design), #wlink("user-jinju")[Jinju] (build and docs)]),
  ("Built", [2026]),
  ("Based on", link("https://github.com/ploopyco/adept-trackball")[Ploopy Adept]),
  section("Hardware"),
  ("MCU", [XIAO nRF52840]),
  ("Sensor", [PMW3610]),
  ("Switches", [6 × Omron D2LS-21]),
  ("Ball", [8-ball, 50–55 mm]),
  section("Software"),
  ("Firmware", [ZMK (Zephyr RTOS)]),
  ("Connection", [Bluetooth LE, USB]),
  ("Source", link("https://github.com/tottalE/AdeptBLE/tree/docs/assembly-tutorial")[GitHub]),
)

*AdeptBLE* is a wireless Bluetooth modification of the open-source Ploopy Adept trackball, designed by taichan1113. It replaces the original PCB with a board built around a XIAO nRF52840 running ZMK. This page covers my own build, with an 8-ball as the trackball, and the build guide I contributed back to the project.

#toc()

= Background
This was the first time I built a piece of hardware from start to finish on my own: ordering the PCB, soldering the main parts by hand, 3D printing the case, putting it all together and setting up the firmware.

When I started, there wasn't a step-by-step build guide yet, so I pieced it together from the KiCad project, the BOM and the firmware source. Once it worked, I turned my notes into a guide and opened a pull request to the original repository.

= Hardware
== Board
The board has parts on both sides. The small passives, the voltage regulator and the mouse switches go on the front. The XIAO, the sensor, the slide switch and the battery wires go on the back.

#table(
  columns: 3,
  [Part], [Ref], [Role],
  [XIAO nRF52840], [J2, J3, J4], [MCU with Bluetooth LE and battery charging],
  [PMW3610], [U2], [Low-power optical sensor],
  [D2LS-21], [SW1–SW6], [Mouse switches],
  [TCR2EF19], [U1], [Voltage regulator],
  [Slide switch], [PSW1], [Connects the battery],
  [LiPo battery], [J1], [Power, soldered with wires],
)

```mermaid
flowchart LR
  BAT[LiPo] --> SW[PSW1] --> X[XIAO nRF52840]
  X -->|SPI| S[PMW3610]
  B[SW1–SW6] --> X
  X -->|BLE| PC[Computer]
```

== Pin mapping
#table(
  columns: 3,
  [PCB], [XIAO], [Function],
  [J3 pins 1–6], [D1–D6], [SW1–SW6],
  [J2 pin 3], [D10], [Sensor MOTION],
  [J2 pin 4], [D9], [Sensor SDIO],
  [J2 pin 5], [D8], [Sensor SCLK],
  [J2 pin 6], [D7], [Sensor NCS],
  [J4], [BAT+], [Battery, through PSW1],
)

== Housing
The bottom housing is a modified version made for this board. For the top, I tested a mod from the #link("https://github.com/adept-anyball/mod")[Adept Anyball] project that fits a bigger 50–55 mm ball, so I could use an 8-ball.

// #figure(image("/assets/adeptble-build.jpg", width: 60%), caption: [The finished build])

= Build
== Ordering the PCB
I ordered the board from JLCPCB with the small passives (C1–C9, R1) already assembled. The rest I soldered by hand.

#tip[The original BOM was hard to use for the JLCPCB order, so I cleaned it up with the exact LCSC part numbers from my working order.]

== Soldering
+ U1 and the six mouse switches on the front.
+ The PMW3610 on the back, over the cutout.
+ The slide switch. It has two rows of pins, but the board only has holes for one, so one row has to be cut.
+ The XIAO, set into the cutout so that its underside sits flush with the back of the board. A short wire connects `BAT+` to J4.
+ The battery wires to J1.

#warning(title: "Pitfall")[Check the sensor orientation before soldering. Pin 1 must line up with the dot on the silkscreen.]

#caution(title: "Battery polarity")[The silkscreen doesn't mark the polarity of J1. Check it with a multimeter before soldering, because reversing it can damage the board.]

== Firmware
The firmware is ZMK, which runs on Zephyr RTOS. To flash it, double-press the reset button on the XIAO and copy the `.uf2` file to the USB drive that appears. I tested every switch and the sensor before connecting the battery or closing the case.

== Closing the case
With the mod top housing, even a slight misalignment stops the buttons from clicking reliably. Each button has to sit exactly over its switch, so I tested every button before fully tightening the housing.

= Using it
== Buttons
Numbered from left to right around the ball:

#table(
  columns: 3,
  [No.], [Tap], [Hold],
  [1], [Left click], [Left click],
  [2], [Back], [Bluetooth profiles],
  [3], [Forward], [Device functions],
  [4], [Middle click], [Middle click],
  [5], [Right click], [Scroll],
  [6], [Precision mode (1/5 speed)], [Scroll],
)

The trackball stores up to five Bluetooth devices, one on each profile.

== Remapping with ZMK Studio
All buttons can be remapped without rebuilding the firmware, using #link("https://zmk.studio/")[ZMK Studio] in Chrome or Edge. It only works over USB, not over Bluetooth.

#info[For shortcuts on macOS, use *Key Press* with the key and a modifier, for example `C` with *L GUI* for Cmd + C. The `Copy` and `Paste` keys in the key list don't work on macOS.]

= Contribution
I contributed the documentation back to the original project:
- A cleaned-up parts list, with LCSC part numbers and which parts to solder by hand
- An assembly tutorial, from the JLCPCB order to closing the case
- Notes on fitting a bigger ball with a modded top housing
- A usage guide covering pairing, buttons and remapping with ZMK Studio
- The JLCPCB production files from my working order

= Lessons learned
- Writing the guide taught me as much as the build itself. To explain each step clearly, I had to understand why it works, not just that it works.
- Mechanical fit matters as much as the electronics. A board that works on the desk can still fail inside the case.

= See also
- #wlink("projects")[List of projects]
- #wlink("embedded-systems")[Embedded systems]
- #link("https://github.com/taichan1113/AdeptBLE")[Original AdeptBLE repository]
- #link("https://github.com/taichan1113/mouse-test")[Firmware source]
