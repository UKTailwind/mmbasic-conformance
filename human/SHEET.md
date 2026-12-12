# The human check (tier 5)

At a release, once the stations' runs are green. For each station with a screen or sound:

    python mmct.py card STATION

It shows the test card, plays one second of quiet tone where the profile allows sound (AUDIO), and waits a minute
for a key pressed on the board's own keyboard. Tick what you see and hear:

| Station | Bars: white yellow cyan green magenta red blue black | Grey steps black to white | Frame touches all four edges | Circle round, text sharp, names the station | Tone heard | Key seen by the runner |
|---|---|---|---|---|---|---|
| Pico | | | | | | |
| Pico W | | | | | | |
| Pico 2 (VGA) | | | | | | |
| PicoCalc | | | | | | |
| Palm Pico | | | | | | |
| PC3 | | | | | | |
| CMM2 G1 | | | | | | |
| CMM2 G3 | | | | | | |

A mono mode (a VGA or HDMI build in MODE 1) shows the bars in two colours: that is the mode, not a fault. This
replaces "every video mode; the sound" by eye and ear: the modes' sizes are checked by the modules, and the eye
confirms only that a picture reaches the glass, the ear that sound comes out, the hand that the keyboard is read.
