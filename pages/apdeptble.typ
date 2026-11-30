#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "AdeptBLE: a retrospective",
  categories: ("Projects",),
  created: "2026-11-14",
  hatnote: [For the build details, see #wlink("adeptble")[AdeptBLE trackball build].],
)

This is a look back at building my #wlink("adeptble")[AdeptBLE] trackball: what went well, what went wrong and what I'd do differently. It was the first time I built a piece of hardware from start to finish on my own.

#toc()

= Why I started
// TODO: 처음에 왜 만들고 싶었는지 (트랙볼이 필요했는지, 무선이 좋아서인지, 그냥 만들어 보고 싶어서인지)
[Why I wanted to build it.]

= How it went
== No guide yet
When I started, there wasn't a step-by-step build guide. I worked from the KiCad project, the BOM and the firmware source, and figured out the rest as I went. The BOM was the hardest part: it was hard to tell which parts JLCPCB should assemble and which I had to solder myself.

== Ordering and soldering
I ordered the PCB from JLCPCB with the small passives already assembled, then soldered the rest by hand: the regulator, the six switches, the sensor, the slide switch, the XIAO and the battery.
// TODO: 납땜하면서 어려웠던 점 (XIAO 끝 패드, 센서 방향, 스위치 핀 자르기 등)

== The 8-ball
Instead of the standard ball, I wanted to use an 8-ball. I tested a modded top housing from the Adept Anyball project that fits a 50–55 mm ball. It worked, but even a slight misalignment of the top housing stopped the buttons from clicking reliably.

== Firmware and remapping
The firmware is ZMK on Zephyr RTOS. ZMK Studio lets you remap the buttons in the browser over USB, which was the most fun part to show off. It also confused me the most: layers, hold-tap behaviors and keys that work on Windows but not on macOS.

== Writing it down
Once it worked, I turned my notes into a build guide, a cleaned-up parts list and a usage guide, and opened a pull request to the original repository. It was my first open-source contribution.

= What went wrong
- *Buttons and the case:* With the mod top housing, the buttons only click reliably when the housing is lined up exactly.
- *Tracking:* The ball sometimes stops tracking for a moment. I haven't found the cause yet.
- *ZMK Studio layers:* A layer I set up in ZMK Studio never activated, so I kept the demo shortcuts on the default layer.
- *Git:* My first commits were made with an email that isn't linked to my GitHub account, so I had to rewrite their author.

= What I learned
- *Writing teaches you.* To explain each step clearly, I had to understand why it works, not just that it works.
- *Mechanical fit matters.* A board that works on the desk can still fail inside the case.
- *Test before closing.* Flashing and testing every switch and the sensor before connecting the battery saved me from opening the case again and again.
- *Open source runs on documentation.* The design was already open, but without a guide it was hard to build. Writing one was the most useful thing I could give back.

= Next time
// TODO: 다음에 해 보고 싶은 것 (트래킹 문제 해결, 펌웨어 키맵 직접 수정, 다른 하우징, 새 프로젝트 등)
- Find the cause of the tracking dropouts.
- Edit the keymap in the firmware directly instead of relying only on ZMK Studio.

= See also
- #wlink("adeptble")[AdeptBLE trackball build]
- #wlink("projects")[List of projects]
- #link("https://github.com/tottalE/AdeptBLE/tree/docs/assembly-tutorial")[Build guide on GitHub]
