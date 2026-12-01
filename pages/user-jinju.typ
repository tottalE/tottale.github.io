#import "/.inkycap/notebox.typ": *
#import "../lib/wiki.typ": *

#show: wiki-page.with(
  title: "About me",
  hatnote: [This article is about the engineer. For other uses, see #wlink("jinju-disambiguation")[Jinju (disambiguation)].],
  categories: ("Embedded engineers", "Korean expatriates in Germany", "Living people"),
)

#infobox(
  title: "Jinju Ok",
  // 사진을 넣으려면 assets/photo.jpg 를 넣고 아래 줄 주석 해제
  // image: "photo.jpg", caption: [Jinju in 2026],
  ("Born", [Republic of Korea]),
  ("Residence", [Hamburg, Germany]),
  ("Education", [HAW Hamburg \ B.Eng. Information Engineering (ongoing) \ Ewha Womans University \ B.Eng. Software, B.A. Economics]),
  ("Occupation", [Student, #wlink("embedded-systems")[embedded] engineer]),
  ("Known for", wlink("datalogger")[Aircraft Data Logger 2.0]),
  section("Skills"),
  ("Programming", [#wlink("c-language")[C], C++, Python]),
  ("Hardware", [ESP32 (ESP-IDF), #wlink("stm32")[STM32], FPGA (VHDL, Verilog)]),
  ("Spoken", [Korean (native), English (C1), German (A2)]),
  section("Links"),
  ("GitHub", link("https://github.com/tottale")[\@tottale]),
)

*Jinju Ok* is a South Korean engineering student based in Hamburg, Germany, working on #wlink("embedded-systems")[embedded systems] and #wlink("stm32")[microcontroller] programming.#note[“About me”. _JinjuWiki_.] She is currently studying Information Engineering at the Hamburg University of Applied Sciences (HAW Hamburg) and is looking for Werkstudent positions in embedded software.

She is known for her work on the #wlink("datalogger")[Aircraft Data Logger 2.0] of the student aircraft club Neues Fliegen e.V., and for learning MCUs from reference manuals by setting registers directly instead of relying on HAL.

#toc()

= Early life and education
Jinju was born and raised in South Korea. From 2018 to 2024 she studied at Ewha Womans University in Seoul, where she completed a double degree in Software (B.Eng.) and Economics (B.A.), was named to the Dean's List in 2019 and 2021, and spent a semester in 2021 as an exchange student in Computer Science at California State University, East Bay. Toward the end of her studies she worked in an AI accelerator lab, where she implemented basic CPU components in Verilog on an FPGA, and became interested in the hardware side of computing.

In 2025 she moved to Germany to start a second bachelor's degree in Information Engineering at HAW Hamburg, a programme taught in English with a focus on electronics, embedded systems and software development. She holds an average grade of 1.4, including 15/15 in Software Construction.

= Career
Jinju began as a software developer and has been moving toward hardware and embedded work. In 2024 she built, alone, the Python Flask backend of a membership platform with 487 registered members and kept it running on AWS EC2 for about seven months. Before that she did research on explainable AI and is first author of a peer-reviewed paper at ACK 2023. Since moving to Germany she has worked mainly on ESP-IDF firmware, PCB bring-up and test automation.

#wikitable(columns: 3,
  [Years], [Organisation], [Role],
  [2026–present], [Neues Fliegen e.V. (HAW Hamburg)], [Datalogger sub-team lead],
  [2026–present], [HAW Hamburg], [Student tutor, Electrical Engineering],
  [2024–present], [FlowerstoKorea], [Freelance technical coordinator],
  [2024–2025], [YDP STEAM Center, Seoul], [Technical manager],
  [2024], [Membership platform (client project)], [Freelance backend developer],
  [2024], [AI Computing Platform Lab, Ewha], [Student research intern],
  [2023], [HCI Lab, Ewha], [Student research intern],
  [2021], [UniUni Corp], [Intern],
)

= Projects
See also: #wlink("projects")[List of projects].

== Aircraft Data Logger 2.0
A flight data logger built by the nine-person Datalogger team of Neues Fliegen e.V., the student aircraft club at HAW Hamburg. Jinju wrote C++ test firmware on ESP-IDF that checks five modules (GPS, IMU/barometer, LoRa, SD card and pitot sensor) the same way on every logger unit. She soldered and tested the first PCB prototype, where she found a pinout mismatch, and is adding true airspeed to the drivers and FreeRTOS tasks. See the #wlink("datalogger")[main article].

== ESP32 air quality ventilation controller
A personal project started in 2026: an #wlink("i2c")[I²C] driver in C on ESP-IDF for the AHT20 temperature and humidity sensor, written from its datasheet and verified on an ESP32-C3. The prototype is soldered on perfboard with an ENS160/AHT20 sensor module, a MOSFET and an LED, and each sensor driver is its own ESP-IDF component. #wlink("esp32-air-quality")[More documentation] is planned.

= Skills
- *Programming:* #wlink("c-language")[C], C++, Python, Swift, JavaScript, SQL
- *Embedded:* ESP-IDF, FreeRTOS, register-level & HAL on #wlink("stm32")[STM32], GPIO, #wlink("uart")[UART], SPI, #wlink("i2c")[I²C], I²S, interrupts, VHDL and Verilog on FPGA
- *Tools:* STM32CubeIDE, Vivado, Git, LTspice, MATLAB, oscilloscope, multimeter, soldering, 3D printing

= Personal life
Outside of engineering, Jinju enjoys pop-up card making, origami, DIY crafts and board games. She lives in Hamburg.

= Contact
- Email: #link("mailto:jinjuok@duck.com")[jinjuok\@duck.com]
- LinkedIn: #link("https://www.linkedin.com/in/jinju-ok/")[linkedin.com/in/jinju-ok]

= References
#references()