#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *
// 복사 → pages/이름.typ 로 저장. 쓸 부분만 주석 풀기 (VS Code: Cmd + /)
#show: wiki-page.with(
  title: "Usergotchi",
  categories: ("ESP32", "Projects"),
  created: "2026-11-24",
)

*Usergotchi* is a pocket virtual pet of me, made as a gift.

#infobox(title: "Usergotchi", ("MCU", [?]), ("Display", [1.3" OLED]), ("Status", [Planning]))
#toc()

= Requirements      // step 1: scenes, "when she ..., it ..."
#task("")  
= Breakdown         // step 2: features → parts/modules
= Budget            // step 3: pins, power, RAM/flash
= Software design   // step 4: states, loop, saving
= Build plan        // step 5: order + how to test each part
= Open questions
= Decision log


= See also
- #wlink("user-jinju")[About me]

// = References
// #references()
