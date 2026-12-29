# Busy Bar Sign

<img src="docs/icon.png" width="128" align="right" alt="The app icon: a red LED pill with a microphone">

![The bar changing from FREE to ON A CALL](docs/busy-bar-change.gif)

A full-screen wall display for a Mac: a pixel-LED status bar in the style of
Flipper's BUSY Bar, showing **ON A CALL** or **FREE** beside a clock — or the
same bar as a small floating window on your desk screen, or a **stacked
layout** that fills a small monitor. Double-click it for a 30-minute **Do Not
Disturb**. The
state is detected automatically from which app has your microphone — Zoom,
Teams, Google Meet, FaceTime, or anything else — and from **your calendar**:
it warns people ten minutes before a call (**CALL IN 09:41**), says when
you're **LATE FOR** one, shows **MEETING**, **LUNCH**, **AWAY**, **OUT ON
SITE** and **OUT OF OFFICE**, and on a call counts down to when you're free,
with a line along the bottom for what's left of the meeting
([Time left](#time-left)). [More below](#your-calendar). When you're **muted** on a call, the mic on the
sign gets a slash and flashes, so the room knows it can talk
([below](#muted-on-a-call)). When your **camera** comes on in a call, the
sign says **CAMERA ON** across the bar, then a green tally light on its case
breathes for as long as it's on; turn it off and it says **CAMERA OFF**
([below](#on-camera)). On a **Stream Deck**, a **Status** key shows the
sign and starts Do Not Disturb, and **Mute**, **Leave** and **Camera** keys work your
Teams or Zoom meeting from anywhere ([below](#stream-deck)). Leaving your
desk, a **Nearby** (or a word of your own for it, such as **W HOUSE**),
**Lunch** or **Back In** key (Back In counts down: ten minutes a press) locks the Mac and the sign stays up on every screen,
through its own **screen saver** ([below](#while-youre-away)). It **looks
after the screen** — an OLED's especially: the LEDs move a pixel at a time,
ease down when nothing's changed for half an hour, and out of hours the wall
goes dark ([below](#looking-after-the-screen)). It **updates
itself** when you're off calls ([below](#updates)).

**See it without installing anything:** download the repo and open
`simulator/index.html` in a browser. It runs the same drawing engine and
the same calendar rules as the app, on your real clock. Its buttons show the
floating window and the stacked layout, **Calendar day** plays a working day
through the rules, and the settings window is beneath; double-click
the bar for Do Not Disturb.

The first version — a broadcast studio clock beside an on-air-style sign,
called Studio Call Sign — is kept on the
[`v1-studio-call-sign`](../../tree/v1-studio-call-sign) branch; its mock is `mock.html`.

| ON A CALL | FREE |
|---|---|
| ![](docs/busy-bar-call.png) | ![](docs/busy-bar-free.png) |

As a floating window (the simulator's **Floating window** button shows this):

![The bar as a floating window at the top right of a desktop](docs/busy-bar-floating.png)

On a small monitor such as 960 × 540, with **Layout** set to **Stacked** (the
simulator's **Stacked layout** button shows this — [more below](#small-screens-the-stacked-layout)):

![The stacked layout on a 960 x 540 screen: the ON A CALL pill above a large clock](docs/busy-bar-stacked.png)

## Download

**[Download the latest build](https://github.com/woody438/busy-bar-sign/releases/latest)**
(`BusyBarSign.zip`).

1. Unzip it and drag **Busy Bar Sign** into Applications.
2. Open it. It's signed with an Apple Developer ID and notarised by Apple
   (from 2.12), so macOS only asks once whether to open it: click **Open**.
   **Coming from 2.11.1 or earlier?** Those were signed differently, so they
   can't install this one themselves: do it by hand, this once, and see
   [Signing](#signing) for the permissions.
3. The full-screen display opens on your second monitor, and a **controls
   window** opens on your main one. Click the app's Dock icon to bring the
   controls back at any time.
4. Allow **Accessibility** when it asks (or Settings ▸ Call apps ▸ **Allow…**):
   it's how the sign sees you're muted, and how the Stream Deck's Mute and
   Leave keys press Teams and Zoom. If Settings says it isn't allowed though
   Busy Bar Sign is switched on in System Settings, press **Reset and ask
   again**.
5. For a Stream Deck, also download `BusyBarSign.streamDeckPlugin` from the
   same release ([more below](#stream-deck)).

That's the only time you install it by hand: it **updates
itself** from the latest release, keeping its permissions
([Updates](#updates)).

It runs on Apple silicon and Intel Macs with macOS 14.4 or later. Every push
to `main` rebuilds it on GitHub's Mac runners
(`.github/workflows/build.yml`) and replaces the release. A pull request's
build is published as the **preview** pre-release instead, for trying before
it's merged: Settings ▸ Updates ▸ **Get preview builds** installs it
too ([Updates](#updates)).

> **In use on one Mac.** It runs day to day on its author's Mac — the sign,
> the microphone, an Outlook calendar, real Teams and Zoom meetings and the
> Stream Deck's Status, Mute and Leave keys — and its checks pass on every
> build, but it hasn't been tried on many other setups. See
> [What's been verified](#whats-been-verified--and-what-hasnt).

## Build it yourself

You need macOS 14.4 or later, **Xcode 15.3 or later** (the Core Audio process
API it uses first appears in the macOS 14.4 SDK; older Xcode won't compile it),
and [Homebrew](https://brew.sh).

```sh
git clone https://github.com/woody438/busy-bar-sign
cd busy-bar-sign
brew install xcodegen
xcodegen generate
open BusyBarSign.xcodeproj           # then Product ▸ Run (⌘R)
```

Or without opening Xcode:

```sh
xcodebuild -project BusyBarSign.xcodeproj -scheme BusyBarSign \
  -configuration Release -derivedDataPath build build
open "build/Build/Products/Release/Busy Bar Sign.app"
```

- It signs with **Sign to Run Locally**, so no Apple developer account is needed.
- Change build settings in `project.yml`, not in Xcode — `xcodegen generate`
  replaces the project, including anything changed in its settings screens.
  Re-run it after adding or removing source files.
- There are no permission prompts: the app checks whether devices are *in use*;
  it never records.

## Setting up the wall display

- **Use the display's default "looks like 1920 × 1080", or its native
  resolution** (System Settings ▸ Displays). A scaled mode such as "looks like
  2560 × 1440" makes macOS resample the whole screen, so the LED dots can't
  land on whole pixels and may shimmer. The menu warns you if this is the case.
- On first launch the bar opens on whichever display *isn't* your main
  (menu-bar) display, and remembers that monitor. If the wall monitor isn't
  connected yet, it shows on the main display until it is. To move it, pick
  another **Monitor** in the controls window (**Show on** in the menus).
- If the wall monitor sleeps, switches off or is unplugged, the bar waits for
  it rather than jumping onto your desk monitor, and comes back when it does.
- On a secondary display the bar sits above that display's menu bar and Dock,
  so nothing covers it while you're in another app. Clicking it never pulls
  focus from a call: a double-click toggles Do Not Disturb (or, during LATE
  FOR, says you're there in person), and single clicks do nothing.
- While it's showing, the Mac won't let displays sleep — in the wall's hours.
  macOS applies that to every display, not just the wall. Out of hours the
  wall goes dark and the displays may sleep ([Looking after the
  screen](#looking-after-the-screen)).

## Looking after the screen

A wall display shows the same thing for hours on end, and an OLED remembers:
what's lit longest wears fastest and leaves a ghost. So the wall (and the
screen saver) looks after its screen in four ways. The floating window, on
your desk screen among everything else, doesn't.

| | What it does | Why |
|---|---|---|
| **Out of hours** | Outside 07:30–19:00, Monday to Friday, while the sign would say FREE or that you're not here, the wall goes black — and the screen saver with it — and the app lets the displays sleep. A call, a meeting or a warning lights it as usual. | The big one: about two thirds of the week, with nobody there to read it. Black on an OLED is its pixels off. |
| **The orbit** | The LEDs move a device pixel at a time, snaking through every position within one LED and back: a one-way pass an hour (a step every 14 s at 16 pixels an LED, every 3.5 s on 4K). In the wide layout they move inside the case, which stays still, on rounded corners so they never leave its face. | Every pixel of the screen spends as long under a dot as in a gap, so the grid of dots can't burn in, and the edges of the pill and the type spread across a whole LED. One pixel a step can't be seen across a room. |
| **Resting** | After half an hour of FREE (or AWAY, LUNCH, NEARBY, OUT OF OFFICE, OUT ON SITE) unchanged, the LEDs ease down over 20 seconds to about 60% of their light, and the sheen stops crossing the pill: the pass already on it finishes, and no other starts (from 2.8.8). Any change brings them straight back, with its announcement, and the sheen with them. | Wear grows faster than brightness, and the quiet states are the ones up for hours. A change at full brightness after a dim stretch stands out more, too. |
| **The scroll** | Every 15 minutes of a quiet state, the pill's icon and word scroll out to the left and back in from the right, in 2.4 seconds — or, with the world clocks' ticker set to run in its place, the ticker does. | Mostly to look alive, as a sign does now and then: 2.4 seconds in 15 minutes is too little to matter to the screen. |

Calls, meetings, warnings and Do Not Disturb never dim, scroll or go dark.
The simulator shows all four: **Quiet hour** plays the orbit, resting (no sheen) and
the scroll sped up, and **Out of hours** the dark (as does **Calendar
day**, from 06:45 to 07:30).

**Settings ▸ Screen care ▸ Working hours** sets when the wall is lit — the
hours and the days — and it's dark the rest of the time; or turn **Go dark
outside working hours** off. **Let the displays sleep while it's dark** (on by default) stops the app keeping
the displays awake out of hours, so macOS switches them off by Lock Screen ▸
"Turn display off when inactive" once the Mac's idle — and a TV can go to
standby, which is when many OLED TVs run their own short pixel-refresh cycle. The
Mac itself is still kept awake. When the hours begin, or a call lights the
wall out of hours, the app wakes the displays — unless the Mac's locked, as
then they'd show only its lock screen: they come on when you're back at it.

Worth knowing:

- **A TV may not come back by itself.** A monitor wakes when the Mac sends it
  a picture; many TVs, once in standby, wait for their remote. If the wall
  stays off in the morning, turn **Let the displays sleep while it's dark** off: the
  wall still goes black out of hours (pixels off), the TV just stays on.
- The TV's own care still helps: leave its pixel shift and logo dimming on,
  and let it run its pixel refresher when it asks.
- Out of hours is the Mac's own clock and time zone, and a span past
  midnight (22:00 to 06:00) belongs to the day it starts.

## The floating window

As well as the full-screen display — or instead of it — the bar can float on
your desk screen: just the device, in a window that stays above other windows
and on every Space, including full-screen apps.

- Turn it on with **Floating window** in the controls window or either menu.
  **Full-screen display** is a separate switch, so you can have either or both.
- **Drag it anywhere.** It never takes focus, so moving it mid-call leaves
  you in the call app.
- **Floating size** — Small, Medium or Large (600, 900 or 1200 points wide).
  On a Retina screen these put the LEDs on exactly 10, 15 or 20 pixels. Also
  on its right-click menu.
- It remembers where it was, its size, and which views were on when you quit.
  First launch opens the full-screen display only.

## Small screens: the Stacked layout

For a small monitor — say a 960 × 540 desk display — set **Layout** to
**Stacked (small screens)** in the controls window or the menu-bar menu. The
status pill runs across the top, the time sits beneath it in 14-row digits
with the day under that, and the LEDs fill the screen with no case around
them (a small monitor has its own bezel). On 960 × 540 each LED is 11 pixels
and the panel fills 90% of the screen's height.

Everything else works the same: the change animation (the announcement fills
the screen on two lines, then draws up into the pill as the clock rises),
Do Not Disturb (its countdown takes the time's place), and double-clicking.
**Wide bar** stays the default, and the floating window always uses it.

Stacked is made for small screens, where it's cheap to draw (under 1 ms a
frame at 960 × 540). You can use it on a big screen too; on 4K it draws 7
million pixels, and during the second or so of a change's shockwave a slower
Mac may drop below 60 frames a second (never below 30).

## World clocks

*Thanks to Adam for the idea.*

While the sign says FREE it can show local time and three more cities.
**Settings ▸ World clocks**: turn on **Show world clocks**, choose where
(**Wall display**, **Floating window**), tick any mix of four layouts, and
pick the cities. Off by default; once on, **In turns** is the only layout
ticked till you tick more.

| Layout | What it does | Its timing |
|---|---|---|
| **In turns, split** | FREE's pill narrows to the middle; local time and the day sit right of it, and the other three cities take turns on the left, each rolling up to the next. | A city every 3–60 s (5) |
| **Resting** | After a while of FREE the pill slides left and draws in to a green chip, and all four cities take the bar in two lines of two, till anything changes. | After 1–120 min of FREE (30) |
| **Now and then** | The whole bar rolls over to a four-column world board, each city above its time, local in FREE's green, then rolls back. | Every 1–60 min (10), for 5–60 s (20) |
| **Ticker** | The word slides out of the pill, the other cities run through it right to left, and the word comes back. | Every 5–120 min (15) |

They take turns: when two come round together, the second waits for the
first. The board holds off while Resting is up, the ticker never runs then
(it needs the pill), and the ticker takes the place of the word's
quarter-hourly scroll. A call, a warning or Do Not Disturb takes the bar back at once, whatever's
showing: FREE's face — split, board, chip or ticker — is pressed down as the
wave hits it, as any state's is.

**Cities** lists about fifty major cities west to east, each with its zone
and offset as they are today — "Chicago — CDT, GMT−5" — from macOS, so they
stay right when the clocks change; beside each, how far it is from you.
Local is the Mac's own time zone and always shows; untick **Show** on any of
the other three to take it off the sign, keeping its city, and the layouts
close up around the ones left. The sign calls each city by three letters
(NYC, LON, TYO; +1 or −1 when it's tomorrow or yesterday there): type your
own, or leave it empty for the city's. **Preview** plays each layout a few
seconds after a call ends, or all of them with your timings.

In the Stacked layout the big clock stays local and the day line beneath it
takes each city in turn; resting, the board and the ticker have stacked
versions of their own. The screen saver keeps to the sign as it is.

Worth knowing: none of the layouts looks after the screen. The split and
resting light about as many LEDs as FREE does (103%); the board lights
about 58%, but only for its 20 seconds. The orbit, resting's dimming and out
of hours (above) do that job.

## Do Not Disturb

![DO NOT DISTURB with its countdown](docs/busy-bar-dnd.png)

**Double-click the bar** — full-screen or floating — and it goes to
**DO NOT DISTURB** for 30 minutes: an indigo pill with a moon, and a countdown
where the clock was, with its end time beneath. **Double-click again** to end
it and go back to FREE. It's also in the controls window, the menu-bar menu,
the Dock menu and the floating window's right-click menu (**Do Not Disturb
(30 min)** / **End Do Not Disturb**).

While the sign says **LATE FOR CALL** or **LATE FOR MTG**, a double-click
says you're there in person instead: the sign shows MEETING till the
meeting ends ([Your calendar](#your-calendar)).

- **A call outranks it.** If a call starts, the bar shows ON A CALL; when the
  call ends, it goes back to Do Not Disturb with whatever time is left. The
  countdown keeps running during the call, so a 10-minute call in a 30-minute
  Do Not Disturb leaves about 20 minutes.
- If it runs out during a call, the bar returns to FREE when the call ends.
- It survives quitting and reopening the app.

## While you're away

When the Mac locks, macOS covers every display with its lock screen — the
wall included — and no app can draw over that. A screen saver can. So Busy
Bar Sign carries one, and three **away keys** say where you've gone:

| The bar | What puts it there |
|---|---|
| **NEARBY** — or your own word | The **Nearby** key: in the building, not at your desk. Or the Mac locked with nothing in the calendar to say where you are. Give it a word of your own ([below](#your-own-word-for-nearby)) and the sign says that instead. |
| **LUNCH** | The **Lunch** key — or lunch in your calendar. |
| **BACK IN** · *29:41 AT 14:30* | The **Back In** key: ten minutes a press, so three presses for a half-hour meeting down the corridor. When the time's up, the sign moves on to what's next — NEARBY, if the Mac's still locked. |

The keys are on the Stream Deck ([below](#stream-deck)), in the menu-bar
menu and in Settings ▸ Status.

### Your own word for Nearby

Settings ▸ Away & screen saver ▸ **The Nearby key says**: type a word — *W House*,
*Studio 2*, *On site* — and press Return, or just close Settings (quitting
keeps it too). The sign says it in capitals wherever it would say NEARBY:
for the Nearby key, for a locked Mac with no key on, on the wall, on the
Stream Deck's Nearby and Status keys and in the screen saver. The menus
and Settings say it as you typed it. Empty the field for NEARBY: that
takes at once, everywhere, with no Return.

- **About seven letters**: as many as a Stream Deck key can show beneath
  the walker in its 5-row face (W HOUSE just fits; WAREHOUSE and UPSTAIRS
  don't). Settings says so when a word's too long, or has a letter the
  LED fonts don't have (é, ✈), and the sign keeps the word it had.
- The sign fits it as it fits its own words: beside the walker in the
  pill, and in the announcement in the 14-row face — or a step tighter,
  on two lines, or in the 10-row face on the stacked layout, whichever
  fits first.
- The Stream Deck plugin needs 1.4 or later (Busy Bar Sign offers it).
  Stream Deck's own list of actions still calls the key **Nearby**: that
  name is the plugin's, the same for everyone.

**Setting it up**, once:

1. **Settings ▸ Away & screen saver ▸ Choose It…** opens System Settings
   at Wallpaper: click **Screen Saver** and pick **Busy Bar Sign**. **Then
   drag the System Settings window to each of your other monitors and do it
   again there**: macOS gives every monitor its own screen saver, and sets
   the one System Settings is on. The app puts the screen saver in
   `~/Library/Screen Savers` itself, and replaces it with each update's.
2. **Lock Screen Settings…** (next to it): set "Require password after
   screen saver begins or display is turned off" to **Immediately**, so the
   screen saver locks the Mac.
3. On the Stream Deck, drag **Busy Bar Sign ▸ Nearby**, **▸ Lunch** and
   **▸ Back In** onto keys.

**Using it:**

- Press a key and go. Three seconds after the last press the screen saver
  starts — and with step 2, locks the Mac — with the sign on every screen:
  the wall's monitor as the wall is set (wide bar or stacked), the others as
  the wide bar. The three seconds are so Back In can be pressed a few times
  first.
- Nearby and Lunch: press again to end. Back In: hold it a second.
- **Unlock and the key's done**: the sign goes back to the microphone and
  the calendar.
- **Lock without a key** (⌃⌘Q, a hot corner) and the sign says NEARBY (or
  your word for it) — on the Stream Deck, and on the screens once the
  screen saver's on (⌃⌘Q's lock screen covers them till then) —
  unless the calendar has something to say: LUNCH, MEETING, CALL IN, LATE
  and the tentative ones still show. A double-click Do Not Disturb waits
  underneath while you're away, and comes back with whatever time is left.
- The microphone still outranks it all: leave a call running and the sign
  says ON A CALL.
- The screen saver asks the app once a second, as the Stream Deck does. If
  the app isn't answering, it says NEARBY — or your word for it, once it's
  heard it from the app.
- **Settings ▸ Away & screen saver ▸ Start the screen saver** off: the keys just change
  the sign, and don't lock anything.

Worth knowing:

- **⌃⌘Q shows macOS's own lock screen**, not the screen saver; the screen
  saver comes on over it only after the Lock Screen idle time, if at all.
  The app keeps the displays awake while the wall's up, and that may stop
  the screen saver starting by itself too — not yet checked. Lock with a
  key, or a hot corner set to **Start Screen Saver**.
- **Settings ▸ Away & screen saver ▸ Last showed on** lists the
  monitors the screen saver has run on since the app opened, and whether
  it drew there. A monitor that isn't listed never ran it — choose it on
  that monitor (step 1). One listed as *not drawing* ran it but drew
  nothing: that's for fixing here.
- **Screen savers from outside Apple are on shaky ground.** Since Sonoma
  they run in an Apple host (`legacyScreenSaver`) that keeps them running
  after they're dismissed, and on Tahoe can leave a second monitor blank.
  This one stops itself when the screen saver ends and quits the host
  shortly after, as Aerial's old screen saver did. Apple's newer one
  is private. If the wall stays black while you're away, that's the
  host.
- If your Mac's screen saver is managed (greyed out, "set by your
  organisation"), you can't choose this one.
- The displays stay on while you're away only as long as macOS lets them:
  the app asks them to stay awake while the wall's up, but if they go dark
  anyway, look at Lock Screen ▸ "Turn display off … when inactive".

## Stream Deck

Seven keys for an Elgato Stream Deck, in one plugin, drawn by the bar's own
engine and fonts:

- **Status** — the bar on a key, live: its colour, its words, and beneath
  them the countdown or the time. **Press it** for Do Not Disturb, as you'd
  double-click the bar; press again to end it. On a call the sign stays ON A
  CALL, so the key flashes a tick to say the press counted. **During LATE
  FOR CALL or MTG, a press says you're there in person**: someone's come to
  your office for a Teams meeting, so the sign goes straight to MEETING till
  it ends. (Join on the Mac after all and it says ON A CALL as usual.)
- **Mute** and **Leave** — for the Teams or Zoom meeting you're in, wherever
  its window is, or your FaceTime or WhatsApp call
  ([below](#mute-and-leave-keys-for-teams-and-zoom)).
- **Camera** — turns your camera on or off in the same meeting or call, or
  your Google Meet call in a browser ([below](#the-camera-key)).
- **Nearby**, **Lunch** and **Back In** — where you've gone when you
  leave your desk, and the Mac locked behind you ([above](#while-youre-away)).
  Nearby and Lunch are pictures with their word beneath, as Mute and Leave
  are — Nearby's your own, if you've given it one
  ([above](#your-own-word-for-nearby)). Each is lit while it's the one that's on, dimmed while it isn't;
  Back In says **+10** beneath, and counts down once pressed.

![The away keys: Nearby and Lunch dimmed, Back In lit and counting down 29:40, and the Status key saying BACK IN 29:40](docs/stream-deck-away-keys.png)

1. Download **`BusyBarSign.streamDeckPlugin`** from the
   [latest release](https://github.com/woody438/busy-bar-sign/releases/latest)
   and double-click it. Stream Deck asks to install it. (Stream Deck 7.1 or
   later.) When there's a newer one, Busy Bar Sign offers it (Settings ▸
   Stream Deck).
2. In Stream Deck, drag **Busy Bar Sign ▸ Status**, **▸ Mute**, **▸ Leave**,
   **▸ Camera**, **▸ Nearby**, **▸ Lunch** and **▸ Back In** onto keys — on as many keys,
   pages and Stream Decks as you like.

- If double-clicking doesn't install it, quit Stream Deck, unzip the file
  (it's a zip) and copy `com.woodall.busybarsign.sdPlugin` into
  `~/Library/Application Support/com.elgato.StreamDeck/Plugins`, then open
  Stream Deck again.
- To work on it: `cd streamdeck && npm ci && npm run build`, then
  `npx streamdeck link com.woodall.busybarsign.sdPlugin` runs it from the
  source folder; `npm run pack` makes the `.streamDeckPlugin`, and
  `npm run sheet` draws every state to `keys.png` to check by eye.

### A Busy Bar screensaver for the Stream Deck

When the Stream Deck sleeps it shows a screensaver across its keys —
Elgato's logo, unless you give it another. No plugin can draw there, but
the screensaver can be the bar: BUSY / BAR in its LEDs, the sheen crossing
the pill as it does on the wall.

Elgato says the screensaver shows while the Mac is locked too. On the
author's Mac (Stream Deck XL, macOS 27) it shows when the deck sleeps
(Settings ▸ General ▸ **Sleep After**), but locking the Mac switches it to
Elgato's logo, even from the screensaver.

![The Stream Deck screensaver: BUSY BAR in white LEDs on the bar's red pill](streamdeck/screensaver/busy-bar-mk2.gif)

1. Download the one for your Stream Deck: [Stream Deck MK.2 or 15-key](streamdeck/screensaver/busy-bar-mk2.gif)
   (480 × 272), [XL](streamdeck/screensaver/busy-bar-xl.gif) (1024 × 600) or
   [Stream Deck +](streamdeck/screensaver/busy-bar-plus.gif) (800 × 480).
2. In Stream Deck ▸ Settings ▸ Devices, choose your Stream Deck and set its
   **Screensaver** to the file. (Stream Deck 6.6 or later; Elgato says the
   original 15-key Stream Deck takes still images only.)
3. If locking still shows Elgato's logo, try the still instead — the same
   name ending `.png` ([MK.2](streamdeck/screensaver/busy-bar-mk2.png),
   [XL](streamdeck/screensaver/busy-bar-xl.png),
   [+](streamdeck/screensaver/busy-bar-plus.png)) — and quit and reopen
   Stream Deck after setting it.

`python3 tools/screensaver.py` in `streamdeck/` draws them again (it needs
node and Pillow).

### The Status key

![Six Status keys: ON A CALL 47:11, FREE 14:32, DND 23:58, CALL IN 09:40, LATE +01:21, LUNCH 14:32](docs/stream-deck-keys.png)

- The words are the bar's, cut to fit a key: ON A / CALL, IN A / MTG for a
  meeting, CALL / IN 09:41, LATE +01:20 for a call and LATE / MTG for a
  meeting, TBC / TILL once a tentative meeting is on, OOO,
  ON / SITE, NEAR- / BY, BACK / IN 29:41.
- It asks the app once a second, on the second, so its countdown turns with
  the bar's. While the app isn't running the key says **APP OFF**, and a
  press flashes a warning.
- It reaches the app through a small web server on the Mac itself,
  `127.0.0.1:47811`, which nothing on the network can reach and a web page
  can't use (`Sources/LocalAPI.swift`). If the controls say the Stream Deck
  can't reach the app, something else has that port.

### Mute and Leave keys, for Teams and Zoom

![Mute, Leave and Camera keys: LIVE in green, MUTED in red, and MUTE in grey outside a meeting; LEAVE in red, and in grey outside a meeting; the camera ON in green, OFF in red with a slash, and OFF in grey with no call](docs/stream-deck-meeting-keys.png)

Two more keys in the same plugin, for the Teams or Zoom meeting you're in.
The app does the pressing, so the keys, the sign and the settings always
agree:

- **Mute** shows green **LIVE** or red **MUTED**, read from the meeting's
  own mute control; **MIC ?** if the meeting's there but its mute can't be
  read (Zoom before you join its audio); dimmed outside a meeting, with
  **MUTE** in grey. Press to mute or unmute.
- **Leave** shows red **LEAVE** throughout a meeting; dimmed outside one,
  with **LEAVE** in grey. **Press** to
  leave (on release). **Hold it a second** to end a Zoom meeting you're
  hosting for everyone ("End meeting for all"); held in any other meeting it
  just leaves — ending a Teams meeting for everyone isn't done yet. In its
  settings it can be set to leave only when **held** half a second, so a
  stray tap just says HOLD; it then ends for everyone at 1.6 seconds.
- **Leaving puts the sign straight back** — Teams, Zoom, or (from 2.8.7)
  FaceTime and WhatsApp — to **FREE**, or what's next: **CALL IN** for a call
  or meeting in the next ten minutes, **LATE FOR** one you'd overrun into —
  at once, not ten seconds later when the mic's let go. The
  calendar event the call was for is over, so a "Call – …" block doesn't go
  on saying ON A CALL, nor a meeting somewhere else with a Teams or Zoom
  link that you dialled into OUT ON SITE; the rest of your calendar (lunch,
  out of office, a day on site, a no-meetings block) shows as usual.
  **A meeting with somewhere to be** — a room, your office, a company site,
  or a call you've said you're at in person — **says MEETING** after you
  leave (from 2.11; before, the Leave key made it FREE), as you may be walking into it:
  the key then says **END**, and a second press makes it FREE. Left with
  Teams' or Zoom's own button, it's MEETING too, once the mic's let go. A Do
  Not Disturb ends too, and **Sign ▸ Force ON A CALL** goes back to
  Automatic. If the meeting's
  still on after all — the mic still held 20 seconds on, or Teams or Zoom
  showing a meeting again — the sign says ON A CALL again (from 2.9.1).
- **Outside a Teams or Zoom meeting**, while the sign shows a meeting or
  call from your calendar — MEETING after a call you took on your phone,
  LATE FOR, OUT ON SITE, an event of your own — **Leave** says **END** in
  red (plugin 1.6 or later). Press it (or hold it, if it's set to hold) when it finished early: the
  sign moves straight on to **FREE**, and the next call or meeting warns ten
  minutes before, as usual. **End Now** in either menu and **Finished early?**
  under Settings ▸ Status do the same. Not while the mic's in use: the sign's
  following the call then.
- A press clicks the meeting's own button through Accessibility and checks
  it took. If it can't, it brings the meeting window forward, sends the
  app's shortcut (Teams ⌘⇧M / ⌘⇧H, Zoom ⌘⇧A / ⌘W, then Zoom's "Leave
  meeting?" prompt is answered: "Leave meeting" for a press, "End meeting
  for all" for a hold when you're the host; a host who leaves is asked for a
  new host next, answered with "Assign and leave" and the one Zoom picked,
  or left to you if it picked no one) and hands you back the app you
  were in. A press that reached the app is never followed by the shortcut
  until it's had 2.5 seconds to show, so mute can't toggle twice; an app
  that ignores its own button twice gets the shortcut from then on.
- With Teams and Zoom both in meetings, the keys act on the one joined last.
- **FaceTime and WhatsApp** (2.8.7): with no Teams or Zoom meeting, a
  FaceTime or WhatsApp call on the mic gets the keys — Mute shows LIVE or
  MUTED and Leave shows LEAVE, as in a meeting. Neither app has a meeting
  window to find by id or a Meeting menu, so the app finds the call's own
  buttons by what they say and presses those: **Mute** the mic button in the
  call's window, else the menu bar's — FaceTime's Video ▸ "Mute", WhatsApp's
  "Mute Microphone"; **Leave** a button named for the call — "End call",
  "Leave Call", "Hang up", WhatsApp's menu "End Call" — or, in FaceTime, its
  ✕ ("End", as a real call showed it, or "Leave" or "Close") beside a mic
  button or its "Microphone" button. Each press is
  checked: mute must flip; the end button must go, or the menu's mute item
  grey out as the call ends. Both keys checked on a real FaceTime call.
  **FaceTime shows its buttons only while the
  pointer is over its window** (checked on a real call: otherwise its window
  shows Accessibility only your self-view, its close button is greyed out,
  and its menus have no End). So in a FaceTime call the Leave key first sends
  FaceTime alone a pointer move, which leaves your pointer where it is; if
  its buttons still don't show, it brings FaceTime's window forward, moves
  the pointer over it for about a second, presses ✕, and puts the pointer
  and your app back. If nothing ends the call, the key says what FaceTime
  showed. No shortcut is sent and
  nothing else is pressed — never a lone "End" or "Leave" away from the
  call's mic button, never WhatsApp's chat "Mute" (notifications) or a
  group's "Leave" — so Teams no longer comes forward when Leave is pressed
  on a FaceTime call. A hold just leaves. If a key can't find the button it
  says so (the warning triangle), and **Inspect meeting controls** lists
  what FaceTime or WhatsApp shows, and what each key would press.
- Teams can redraw its Leave button during a call; the app finds the new
  one within a few seconds.
- After a call, Teams' "rate your call" survey (and Zoom's "How was the
  audio and video?") is closed — only ever with a Dismiss, Close, Skip or
  Cancel-type button, then the dialog's own cancel, its window's close button
  (never the main window's), then Escape; never Submit or a thumbs. Settings
  ▸ Call apps switches it off and shows the last popup and what was done.
- The app does the pressing, with its own Accessibility permission, so the
  keys need it running. **Remove the old Teams Meeting Keys plugin**: the two
  would both press, and both close the survey.
- Settings ▸ Call apps shows what the keys see — each app's meeting window and
  mute button — and lists every button it can find (**Inspect meeting
  controls**) if Teams or Zoom ever changes them.
- **Settings ▸ Call apps ▸ Read Teams and Zoom meetings (Mute and Leave
  keys)**, on unless you switch it off (2.8.9). Off, nothing at all is asked
  of Teams or Zoom through Accessibility — not their windows, not their
  shortcuts: the keys stay dark in their meetings and the sign can't tell
  you're muted in them. FaceTime and WhatsApp are still read, and END still
  ends the calendar event.

### The Camera key

From 2.10 (plugin 1.7 or later). macOS has no switch that turns the camera
off for whichever app is using it, so the Camera key presses the call app's
own camera button, as Mute presses its mute:

- **It shows** green **ON** while you're on camera, red **OFF** (a slashed
  camera) while you aren't, in a Teams or Zoom meeting or a call on the mic;
  with no call, dimmed, **OFF** in grey — the picture says it's the camera, as
  the Mute key's mic does. In a Teams meeting, ON and OFF
  come from Teams' own camera button, as the sign's do; elsewhere from the
  camera itself — the signal that lights the green light by the lens — so
  they're right whichever app has it.
- **A press** turns it off or on:
  - **Teams**: the meeting window's camera button (its id `video-button`,
    or one named "Turn camera on" or "Turn camera off"); if that doesn't
    take in 2.5 seconds, its shortcut, ⌘⇧O, sent to the meeting window.
  - **Zoom**: its Meeting menu's **Start Video** or **Stop Video**; else ⌘⇧V.
  - **FaceTime**: the call's **Camera** button, shown under the pointer as
    the Leave key shows FaceTime's End.
  - **WhatsApp**, **Google Meet** in Chrome, Edge, Arc or Safari, and any
    other call app on the mic: a button named for the camera — "Turn off
    camera", "Turn on camera (⌘ + e)", "Stop video", "Camera" — in the
    app's windows or menu bar. No shortcut: one sent to the wrong tab or
    window could do anything.
- A press is done once the camera starts or stops, or the button's name
  flips. If nothing changes, the key shows the warning triangle and says
  why in the log; **Inspect meeting controls** lists what the key would
  press in each app.
- It never presses a button named for camera settings, options, effects or
  backgrounds, for choosing or switching a camera, or for a call ("Start
  video call" in a WhatsApp chat would start one).

## Your calendar

The sign follows the calendar macOS Calendar shows — for Outlook, add your
Microsoft 365 account in Calendar ▸ Settings ▸ Accounts — read-only. Allow
calendar access when it asks on first launch, then check **Calendar** in the
controls window's Calendar section is the one you use. It picks the Exchange
account's own "Calendar" by itself.

| The bar | What puts it there |
|---|---|
| **ON A CALL** · *47:12 TILL 11:30* | An app has your microphone. On a call in your calendar it counts down to when you're free, carried through back-to-back meetings (5 minutes apart or less); an hour or more reads *1H05*. A line along the bottom shows what's left of the meeting you're in ([Time left](#time-left)). Or an event of your own with **call** in the title (e.g. "Call - Linda"), for calls on your phone. |
| **MEETING** · *countdown* | A meeting in your office, a meeting room or one of your company's sites — Teams link or not — or one with invitees, no link and no location. Also a call you never joined, once LATE has had its ten minutes, and one you've said you're at in person. Still MEETING after you leave its Teams or Zoom call — you may be in the room — till you press **END** on the Stream Deck (or End Now): then FREE. While it shows, it beats a warning or LATE for the next call, as any meeting in person does. |
| **CALL IN** / **BUSY IN** · *09:41 AT 11:00* | Ten minutes before a call, or a meeting in person. Amber. In the last two minutes, **CALL IN 01:42** across the bar ([Time left](#time-left)). |
| **LATE FOR** · *CALL +01:20* | A call has started and your microphone hasn't. It pulses, for up to ten minutes, then shows MEETING: you're in it in person, or busy anyway. Someone come to your office for it? Press the Status key, double-click the bar or choose **In Person** and it's MEETING at once. |
| **LATE FOR** · *MTG +01:20* | A meeting in a meeting room has started and you're still at the Mac (it's unlocked and was used in the last two minutes). It pulses for up to ten minutes, or until you leave the Mac, then shows MEETING. |
| **FREE** after leaving early | You left a call before its slot ended, or pressed END: just **FREE**, whatever's next. Ten minutes before the next call or meeting it warns as usual. Left with the Stream Deck's **Leave** key, at once; with the app's own button, once the mic's let go (about ten seconds). A meeting somewhere else with a link that you dialled into too (from 2.11). Not a meeting in a room, your office or a company site, or a call you've said you're at in person: that says MEETING till you press END ([above](#mute-and-leave-keys-for-teams-and-zoom)). |
| **CALL TBC** / **BUSY TBC** | Show As **Tentative**: a countdown to the start, then the end time. Never LATE — you may not be going. |
| **DND** | An event titled **No meetings** or **Focus**. Warnings for calls inside it still show. |
| **LUNCH** · *38:12 TILL 13:25* | An event of your own with **lunch** in the title — Show As Out of Office too, since you're coming back. It counts down to when you're back (the Lunch key alone shows the clock), and beats any meeting over it, warnings included. |
| **AWAY** | Any other event of your own (no invitees) with no location, or one that says nothing about where (TBC, a dial-in, a call app, your office, a meeting room): "Gym", "Drive home". |
| **OUT OF OFFICE** | Show As **Out of Office** (except your own lunch), an all-day busy event, or **✈** in the title (flight apps put it there). |
| **OUT ON SITE** | With a client: a meeting somewhere other than your office, a meeting room or your company's sites — a venue, a client's office, a restaurant — Teams link or not. An event of your own with a location like that too, unless its title says lunch, focus or call — the dentist's included: anywhere with an address. Or **on site** in the title of your own event, an all-day one or one Show As Out of Office. No warning before it: you've already gone. Dial in to one with a Teams or Zoom link and it's the call: **ON A CALL**, counting down to its end, and **FREE** once you leave it (from 2.11). |

Ignored: Show As **Free**, cancelled meetings ("Canceled: …"), and all-day
events that aren't busy. Declined meetings leave Outlook, so they never count.

**Who wins**, highest first: your **Sign** setting; the microphone; the
[away keys](#while-youre-away); a double-click Do Not Disturb (which waits
while the Mac's locked); then the calendar — out of office, out on site,
lunch, away, a phone-call block, a meeting in a room you're late for, an
in-person meeting, a call you're late for, a call never joined, a warning, a
tentative meeting; then, with the Mac locked, NEARBY; then a no-meetings
block. A call you left early, or an event you ended early, is just FREE; a
meeting in a room, your office or a company site you left early is MEETING
till you press END. An event you've ended early is off the sign from then
on, as if it had finished.

**Where a meeting is** decides it before its Teams or Zoom link does: the
location says where you'll be, a link only that others can dial in.

- **Your office** — a location with **my office** or **Woody's office** in
  it: MEETING, even with a link.
- **A meeting room** — a room booked on the invite (whatever it's called),
  a location with **room**, **huddle** or **boardroom** in it, or a code like
  **MTL-210**: MEETING, even with a link, and LATE FOR MTG if you're still at
  the Mac when it starts. Exchange books a room as a *resource*, which can
  reach macOS Calendar as a room, a resource or a plain invitee; from 2.11
  all three count, the last when the location names it as Outlook does
  ("Microsoft Teams Meeting; CA MTL N3.101 - …"). Before, a room named like
  that, with no room word in it, read as somewhere else: OUT ON SITE.
- **A company site** — a location with one of the **Company sites** words
  in it: your company's name, so "Acme - Nashville" with **acme** there.
  MEETING, even with a link. Not LATE FOR MTG: it doesn't say which room,
  and it could be your office. There are none until you add your company's
  name (Settings ▸ Calendar).
- **Anywhere else** — OUT ON SITE.
- **No location**, or one that says nothing about where — "TBC", "Teams", a
  dial-in number, a link: by the link, a call; without one, MEETING.

The title words for your own events and the location words are in the
Calendar section (its Words tab): whole words, any case, separated by commas. Meetings are
sorted by their location, invitees and join link, so their titles never
matter.

If Outlook adds a Teams link to every meeting you send (new Outlook: Settings
▸ Calendar ▸ Events and invitations ▸ **Add online meeting to all meetings**),
a meeting in your office with no location reads as a call: CALL SOON, LATE,
then MEETING. Put your office or the room in the location, switch that
setting off (or take the link off one meeting with **Don't host online**), or
press the Status key when they arrive.

Worth knowing:

- **Exchange Web Services is being switched off.** macOS Calendar syncs
  Microsoft 365 over EWS, which Microsoft began turning off on 1 October 2026
  and removes on 1 April 2027; Apple says Calendar will move to Microsoft
  Graph in a macOS 27 update. The app reads whatever Calendar.app holds, so
  it won't need changing — but if your company's EWS goes off before Apple's
  update arrives, Calendar.app stops updating without saying so. The
  controls warn when nothing in the calendar has changed for a couple of
  working days.
- macOS can lag Exchange: a meeting moved in Outlook may take a while to
  move on the Mac. `killall exchangesyncd` makes it sync again.
- When the Mac is locked, the lock screen covers every display, the wall
  included; no app can draw over it. The sign's own screen saver can
  ([While you're away](#while-youre-away)).

## Time left

![ON A CALL with a line along the bottom two-thirds full; MEETING with two minutes left, the line amber and light sweeping across; BUSY IN 01:00 across the whole bar](docs/busy-bar-time-left.png)

On a call or in a meeting from your calendar, a **line along the bottom** of
the sign shows how much of the meeting is left: white on a faint track, so
you can see its full length, draining to the left. The pill and the clock
move up a row to make room, and as a call starts the line fills in beneath
them.

- **The meeting you're in.** The countdown on the right runs to when you're
  free, through back-to-back meetings; the line is for the meeting you're
  in, and **fills again** when the next one starts. Between two of them, or
  joined a few minutes early, it waits full for the next.
- **Amber** for the last five minutes.
- The line moves in whole seconds, as the countdown beside it, so the wall
  still draws only as the clock turns ([How the display
  works](#how-the-display-works)).
- **The last two minutes**: a band of light **sweeps** across the sign every
  3 seconds, drawn every frame while it crosses. No flashing: the muted mic and LATE FOR already blink, and a
  wall you see all day shouldn't.
- **Before a call**: in the last two minutes of CALL SOON or BUSY SOON, the
  pill widens across the bar for 3 seconds in every 9 to say **CALL IN
  01:42**, as the announcement does, then draws back. In the stacked layout,
  where the countdown is already large, it sweeps instead; the line sits in
  the spare rows between the pill and the clock.
- Only for a call or meeting with a slot in your calendar: on the mic with
  nothing in the calendar there's no end time, so no countdown and no line.
  Not for lunch, Do Not Disturb or Back In.
- The wall, the floating window and the screen saver show it. The Stream
  Deck's Status key keeps its countdown, without the line.

In the simulator, **Calendar day** has moments for each: 08:56 (amber),
10:59 (BUSY IN across the bar) and 11:28 (the sweep).

## The controls

The same controls are in three places:

- **The controls window** — click the app's Dock icon, or press ⌘, while the
  app is in front. It opens by itself on first launch. A list of
  sections down the left, as in System Settings:
  - **Status** — the bar live, why it says what it says, Sign, Do Not
    Disturb, the away keys, and whether the mic, calendar, Stream Deck and
    updates are working.
  - *The sign:* **Displays** (the full-screen display and the floating
    window side by side), **World clocks** (local time and three cities
    while FREE: the layouts, their timings, a preview, and which cities
    show), **Screen care** (the wall's hours, and what it does in them)
    and **Away & screen saver** (the Nearby key's word, and the screen
    saver).
  - *What it follows:* **Calendar** (which calendar and the warning and
    late times; an event guide to what to put in your calendar; the title
    and location words), **Microphone** (what counts as a call, and what's
    using the mic now, to ignore) and **Call apps** (Accessibility; which
    apps count as calls and what the sign can do in each — Teams and Zoom
    in full, FaceTime and WhatsApp with the Mute and Leave keys too, Meet,
    Slack and the rest on a call and muted where it finds the button — and
    **Add App…** for one of your own;
    showing you're muted, the post-call survey, and what to send if Teams or
    Zoom isn't read right).
  - *Devices and the app:* **Stream Deck** (the plugin, whether its keys
    reach the app, what each key does) and **Updates** — each with a red
    dot in the list while there's something to install: a newer plugin, or
    a new build.
- **The Dock icon's right-click menu** — full-screen on/off, which monitor,
  floating on/off.
- **The menu-bar icon** — the state's own mark: a tick when free, a
  microphone on a call, a bell before one, a moon for Do Not Disturb, a
  knife and fork at lunch. On a crowded menu bar macOS may hide it; the other
  two always work.

The full menu:

- **Status** — what the sign says and why, e.g. "Call soon: “Weekly review”",
  and what the detector sees, e.g. "Source — zoom.us · mic active · cam active".
- **Sign** — Automatic, or force ON A CALL / FREE (for in-person meetings, recording).
- **Detect** — *Any app except ignored* (default) or *Known call apps only*.
- **Do Not Disturb (30 min)** / **End Do Not Disturb**.
- **In Person: “…”** — while the sign warns of a call or says you're late for
  one: you're there in person, so MEETING till it ends (in the Dock menu and
  the controls' Status section too).
- **End Now: “…”** — while the sign shows an event from your calendar that
  finished early: the sign moves on to what's next (also the Leave key's
  END, the Dock menu and Settings ▸ Status ▸ Finished early?).
- **Nearby** (or your word for it) and **Lunch** (on/off), **Back In 10 Minutes** (then **Back
  In: 10 More Minutes**) and **I'm Back**: the away keys.
- **Microphone** — every app holding the mic right now, each with an
  **Ignore** toggle. If something that isn't a call lights the sign, ignore it
  here; it's remembered.
- **Full-screen display** (on/off), **Show on** (which monitor; the
  controls window calls it Monitor) and **Layout** (Wide bar, or Stacked
  for small screens).
- **Floating window** (on/off) and **Floating size**.
- **Follow My Calendar** (on/off).
- **Install Update and Reopen** when a new build is waiting, **Update the
  Stream Deck Plugin…** when there's a newer plugin, and **Check for
  Updates**.
- **Settings…** (⌘,) opens the controls window; **Quit** (⌘Q). Opening the app again with nothing showing brings the
  full-screen display back.

## How it decides you're on a call

Once a second it asks Core Audio which processes have microphone input
running (`kAudioProcessPropertyIsRunningInput`, macOS 14.2+). For each one:

1. **Helpers count as their app.** Browsers and Electron apps capture audio in
   helper processes, so each process is traced to the outermost `.app` it runs
   from: Meet in a Chrome helper counts as Chrome.
2. **Dictation, voice-assistant and audio tools are ignored** — Wispr Flow,
   Claude (a Duet voice conversation isn't a call), superwhisper, MacWhisper,
   Talon, Krisp, DAWs, OBS — by bundle ID, and dictation tools and Claude by
   name too, in case the bundle ID is one it doesn't know.
3. **Apple's own processes are ignored** — Siri, Dictation, Live Captions,
   Sound Recognition (which listens all the time) — **except** FaceTime (whose
   audio runs in `avconferenced`) and Safari (whose audio runs in WebKit).
4. **Anything else counts**, under the default policy. *Known call apps only*
   restricts it to a list in `CallDetector.swift`, plus any app you add under
   **Settings ▸ Call apps ▸ Add App…** (from Applications, or anywhere: a
   Chrome web app such as Meet's works too). An app you add always counts —
   whatever Detect says, and even if it was ignored — and is searched for a
   mute button while you're on a call in it.

The sign follows only once a change has held: **2 seconds** before it lights,
**10 seconds** before it goes dark, so a moment's silence never flickers it —
or at once, when you leave with the Stream Deck's Leave key.
Zoom, Teams and Meet keep the mic open while you're muted, so the sign stays
lit through mute — and shows that you're muted, if it can
([below](#muted-on-a-call)).

Worth knowing:

- Some apps release the mic when you mute (Slack huddles and Discord, reportedly).
  During a long mute in those, the sign returns to FREE after 10 seconds.
- The Wispr Flow bundle IDs in the ignore list are best guesses. If dictation
  lights the sign, use **Microphone ▸ Ignore Wispr Flow** once. Same for
  Claude: if a Duet conversation lights it, **Microphone ▸ Ignore Claude**.
- Claude in a browser tab (claude.ai in Chrome or Safari) holds the mic as the
  browser, which can't be told apart from Meet in the same browser — so that
  one counts as a call. Use the Claude desktop app for voice.
- If Core Audio's per-process API ever fails to answer, it falls back to "is
  the default input device in use by anyone" — which can't tell dictation
  from a call. The status line then says "unattributed".

## Muted on a call

![ON A CALL with the pill dimmed and the slashed mic flashing slowly](docs/busy-bar-muted.gif)

With people in the room on a call, they need to know whether they can talk.
While you're muted the bar still says **ON A CALL** — a passer-by sees the
same red — but the mic gets a slash and flashes slowly (on a second, off
half a second), and the pill dims to a glow: bright means quiet, dim and
flashing means the room can talk. Muting and unmuting change it straight
away, without the change animation.

The Mac's audio system can't see a mute in Teams or Zoom (they keep the mic
open), so the app reads the call app's own mute button through **macOS
Accessibility** — as MuteMe and MuteDeck have done for Teams since Microsoft
retired its device API on 30 June 2026. It reads only the app that has the
mic and counts as your call, so Wispr Flow and the other dictation tools are
never read.

- **Teams and Zoom** are read as the Stream Deck's Mute key reads them
  (`Sources/Meeting/`, a port of Teams Meeting Keys' helper): Teams' mic
  button found by its own id (`microphone-button`) in the meeting window,
  its name read with the patterns below; Zoom's **Meeting** menu, which says
  "Mute audio" or "Unmute audio" only in a meeting. `Checks/meeting` runs a
  scripted Teams and Zoom through it.
- **FaceTime and WhatsApp** are read from the button the Stream Deck's Mute
  key presses (`Sources/Meeting/CallAppKeys.swift`): the mic button in the
  call's window, or FaceTime's ticked "Mute" menu item. FaceTime's audio runs
  in `avconferenced`, which has no windows, so FaceTime itself is read for it
  (before 2.8.7 it wasn't, and FaceTime's mute never showed). A "Mute" that
  keeps its name while you're muted is read by its state — switched on,
  ticked or selected.
- **Anything else** — Meet in Chrome, Edge, Arc or Safari ("Turn off
  microphone"), Webex, Slack huddles — is searched for a button whose name
  reads as a mic mute. `Checks/mute` tries each.

Each control is read in one round trip and the search walks the window in
order, which is what lets it reach the button in a big Teams window. Teams
is asked to build its accessibility tree quietly first
(`AXManualAccessibility`); if it comes back empty, it's asked as VoiceOver
asks (`AXEnhancedUserInterface`), which in some apps upsets window managers
such as Rectangle, and is known to slow apps built on Chromium. Teams needs
the second: on a real Mac it showed its meeting controls only once asked
that way. Once asked, Teams keeps the tree up to date for as long as the
switch stays on.

So from 2.8.9 the app asks as lightly as it can:

- Teams is asked only once a meeting window is open, not as soon as it's
  running.
- Each switch it turned on is turned off again once there's no meeting to
  read (after the 75 seconds it watches for the survey), when Teams quits,
  when the reading's switched off and when Busy Bar Sign quits. If it's
  stopped without the chance (a crash), the next launch puts them back.
- A switch something else turned on first, VoiceOver say, is left alone.
- With no meeting window, Teams' and Zoom's windows are listed less and less
  often, up to every 16 seconds, and nothing is walked; nor is Zoom's menu
  bar, but for a look every 16 seconds (a meeting full screen on another
  desktop isn't in its window list).
- An app that takes the mic is looked at straight away.

- macOS asks once for the permission (System Settings ▸ Privacy & Security ▸
  Accessibility), and keeps it across updates as long as each build is signed
  the same way ([Signing](#signing)). If the app says it
  isn't allowed though Busy Bar Sign is switched on in that list, the entry
  belongs to a build signed differently, and switching it off and on doesn't
  help: press **Reset and ask again** in Settings ▸ Call apps (or remove the
  entry with **–**, or run `tccutil reset Accessibility com.woodall.BusyBarSign`),
  then switch Busy Bar Sign on when System Settings opens.
- If it can't tell — no permission, no mute button found, a label it doesn't
  know — it shows the mic as **live**. It never tells the room it can talk
  unless the app says you're muted.
- A redesign of Teams' or Zoom's meeting window can hide the button until the
  patterns are updated. Settings ▸ Call apps shows what it's reading, e.g.
  "“Eagle Dragon crew | Microsoft Teams” · “Unmute mic” · muted", and
  **Inspect meeting controls** lists every button it can see — copy that and
  send it over. The words it reads (mute labels, survey wording, which
  buttons it may press) are in `~/Library/Application Support/Busy Bar
  Sign/meeting-ui.json` (**Edit patterns…**), in the same format as Teams
  Meeting Keys' `teams-ui.json`; **Reload** picks up a change.
- Switch it off in Settings ▸ Call apps ▸ **Show when I'm muted**.
- The Stream Deck key still reads a muted call as ON A CALL; the local API
  adds `"muted": true` for it.

## On camera

![CAMERA ON across the bar, then ON A CALL with the green tally light lit along the top of the case, then CAMERA OFF and the tally out](docs/busy-bar-camera.gif)

From 2.10. With people in the room on a video call, they need to know
they're in shot. The sign follows the camera — any camera on the Mac, from
any app, by the signal that lights the green light beside the lens
(`CameraProbe`, no permission needed). In a Teams meeting it follows Teams'
own camera button instead, as it reads Teams' mute: in a Teams test call
with Settings ▸ Devices open, its camera preview kept the camera running
with your video off, so the first 2.10 preview never said CAMERA OFF (found
on a real Mac). The button is the truth whatever else has the camera open. If the
button can't be found, the camera itself is used, and Settings ▸ Call apps
▸ **Inspect meeting controls** shows Teams' camera reading.

- **ON A CALL stays the resting state**, as before, camera or not.
- **The camera comes on during a call**: the sign says **CAMERA ON** across
  the bar for about 3.4 seconds, with the usual wave, then goes back to ON A
  CALL. A green **tally light** along the top of the case, under the
  control strip, comes on with it, and breathes — full to a third and back, once every 4
  seconds, never blinking — for as long as the camera's on. While you're
  muted it holds steady, as the slashed mic flashes.
- **Join with the camera already on**: the call's own announcement says
  CAMERA ON rather than ON A CALL, so you don't get two.
- **The camera goes off mid-call**: **CAMERA OFF** across the bar, the tally
  fades out, and it's ON A CALL again. Every change is announced, however
  often.
- **Leaving never says CAMERA OFF.** Teams and Zoom let go of the camera
  and the mic together as you hang up, but the sign waits up to 10 seconds
  before it believes the mic's free. So a camera that's gone off is followed
  after 2 seconds, and announced only if the mic is still in use then.
- **Not outside a call**: a preview before you join, or Photo Booth, lights
  nothing.
- **Stacked layout**: no case, so the tally is a round green dot of LEDs to
  the right of the countdown, breathing the same way. The screen saver,
  which draws the LEDs without a case, shows the dot stacked, and the
  announcements either way.
- The local API says it too: `"camera": true` while the tally's lit, and
  `"cameraCue"` for the last change announced.

From 2.11 the tally runs along the top of the case: a channel 1260 × 28
pixels on a 4K screen — about 47 cm by 1 cm on a 65-inch TV, seven times
the width of the 180 × 18 sensor notch it was in before — exactly under the
control strip, and 2 pixels clear of the LEDs at the top of their orbit
(`Checks/geometry`). It's drawn with depth: a light pipe set back in a dark
channel, shaded under the rim, its reflection on the face below, and on the
wall a soft wash on the wall above the case (not in the floating window,
which has no wall). CAMERA ON is what catches the eye; the tally is the
reminder you can see from across the room. Its breathing runs in Core
Animation, on the case, so it doesn't make the LED panel redraw. An app other than Teams that kept the camera open with your
video off would keep the tally lit: Zoom lets it go, and so does Teams in
a real call (both checked on a real Mac); Meet, FaceTime and WhatsApp
haven't been checked yet.

## How the display works

The bar is **118 × 16 LEDs**. Sixteen rows is what gives the BUSY Bar's type its
chunk, so that's kept; the real device is 72 columns, too narrow to set
"ON A CALL" beside a clock, so this one runs wider. At 32 pixels per LED it
spans a 4K screen exactly: full width, 31% tall, every LED on whole pixels.

Almost everything comes from the BUSY Bar's own open-source firmware:

- **Pixel fonts** — decoded from the firmware (OFL-licensed): `busy_bold_10`
  for the status and the announcement, `busy_bold_7` and
  `busy_regular_5` for the clock, as the firmware's clock app uses them,
  and `busy_regular_14` for the stacked layout's big clock.
- **Colours** — sampled from its animation frames: the pill's red and green
  gradients, highlight row and rim.
- **Dots** — Flipper's own preview shader: rounded squares at 85% of the
  pitch, shading toward their corners; unlit LEDs vanish into the black face.
  Colours are corrected for the firmware's LED gamma (value^2.6–2.8).
- **Layout** — its timer screen: lit pill on the left; time in white on black
  to the right, day beneath at half brightness; colon dimming on odd seconds.
- **A change of state** — as the device does it: the old screen presses down,
  a ring bursts from the top edge and floods the panel, and the new screen
  springs up. The status fills the bar for a few seconds, in the pill's own
  bold face across the whole bar (from 2.10; before, most states announced in
  the firmware's 14-row face), then the pill draws back and the time slides
  in beside it.

The words are **ON A CALL** rather than the firmware's own "ON CALL", which in
British English means on standby. The mic pictogram echoes the firmware's
on-call theme; the tick is the "available" mark meeting apps use.

**Drawing it** (from 2.8.8). The engine is a function of time, but most of
the time the bar only changes as the clock turns. So the panel works out a
frame on every display refresh (up to 60 a second) only while something on
it moves: a change of state, the sheen crossing the pill, the quarter-hour
scroll, the LEDs easing down to rest, the muted mic's flash, LATE's
breathing, the world clocks. Otherwise it wakes once a turn: on the clock's
whole second (the time, the colon), or on its countdown's own whole second,
or when the next thing starts to move — and at once on any change of state.
A frame whose LEDs are all as they are on the screen isn't drawn at all.
One that differs goes into an **IOSurface** that Core Animation shows as it
is: no copy of the 7.7 MB frame, and no colour conversion on the CPU (it's
tagged sRGB, as the images before were, and the window server converts it as
it composites). There are up to three: one on the screen, one the window
server may still be letting go of, one to draw into; each remembers what its
LEDs show, so only the LEDs that changed since are drawn into it. Each LED is
drawn from its colour to 16 bits a channel, so the same LEDs are the same
pixels whenever they're drawn. Before 2.8.8 the panel drew every refresh
and handed Core Animation a new image each time: on a Mac Studio with the
wall FREE that was about 0.9 of a core all day.

The sheen is what moves most: it's on the pill for about 7 s of every 8,
so while it runs the panel still draws about 50 frames a second, just much
more cheaply. It stops while the wall rests (half an hour into FREE or
another quiet state, [above](#looking-after-the-screen)), so for most of a
quiet day the wall draws once a second: as the colon blinks. `Checks/raster`
plays the panel's own schedule against drawing every frame, through FREE
before and after it rests, easing down, the scroll, a change, a call, muted,
LATE, DND, CALL IN, AWAY, the stacked layout and the [time-left line](#time-left)
(its last two minutes' sweep and CALL SOON's big countdown, as they start and
once they have, wide and stacked), and finds no display frame
where they differ; it prints the wakes, frames drawn and idle, LEDs drawn
and CPU per second for each. With the world clocks showing, the panel still
draws every frame (their timings aren't in the schedule yet), and the sheen
keeps crossing.

In the code:

| | |
|---|---|
| `Sources/Bar/BarEngine.swift` | Decides every LED's colour for a moment in time. A line-for-line port of `simulator/engine.js`. |
| `Sources/Bar/LEDRaster.swift` | Turns a frame into panel pixels: dots, shading, gamma, glass. Draws only the LEDs that differ from what a buffer already shows. |
| `Sources/Bar/LEDPanelView.swift` | Runs engine and raster when the schedule says, and shows the pixels from IOSurfaces. |
| `Sources/Bar/PanelSchedule.swift` | When the panel draws: every display refresh while something moves, else as the clock turns. |
| `Sources/Bar/BarDisplayView.swift`, `BarGeometry.swift` | The screen: the device body, where the LEDs go, and their orbit. |
| `Sources/WallHours.swift` | The wall's hours: when it goes dark. |
| `Sources/Bar/PixelFonts.swift`, `FontData.swift` | The firmware's fonts. |
| `Sources/CallDetector.swift`, `AudioProbe.swift`, `CameraProbe.swift` | Call detection. |
| `Sources/StatusRules.swift` | Decides what the sign says from the controls, the mic and the calendar. A line-for-line port of `simulator/rules.js`. |
| `Sources/CalendarSource.swift` | Reads the calendar from macOS Calendar (EventKit). |
| `Sources/MuteDetector.swift`, `MuteLabels.swift` | Whether you're muted, from the call app's own mute button (Accessibility). |
| `Sources/Meeting/` | Teams and Zoom through Accessibility, for the sign and the Mute and Leave keys: `MeetingEngine` (a port of Teams Meeting Keys' helper), `MeetingPatterns` (the words it reads), `AXMeetingBackend` (the Mac's side, and the shortcut fallback), `MeetingKeys` (a key press, start to finish); `CameraKey` (the Camera key's press, in any call app). |
| `Sources/CameraFollower.swift` | The camera as the sign follows it: the tally, and CAMERA ON and OFF announced mid-call, never as you hang up. |
| `Sources/StatusModel.swift` | Runs the rules once a second and on every change; everything that shows the sign reads it. |
| `Sources/DisplayWindow.swift` | The full-screen window, and keeping the Mac and its displays awake (or letting them sleep, out of hours). |
| `Sources/FloatingWindow.swift` | The floating window. |
| `Sources/BusyBarSignApp.swift`, `ControlsWindow.swift` | The menus and the controls window. |
| `Sources/Away.swift`, `AwayState.swift` | The away keys, and whether you're at the Mac: locked, or the screen saver on. Starts the screen saver after a key. |
| `Saver/` | The screen saver: the sign on every screen while you're away, asking the app as the Stream Deck does. Built from the bar's own engine files. |
| `Sources/SaverInstaller.swift` | Keeps the screen saver the app carries in `~/Library/Screen Savers`. |
| `Sources/LocalAPI.swift`, `LocalServer.swift` | The web server on 127.0.0.1 that the Stream Deck plugin and the screen saver ask. |
| `Sources/Updater.swift`, `UpdateCheck.swift` | Updates: which release is newer, and the download, signature check and swap. |
| `tools/make-developer-id.sh`, `tools/check-signing-secrets.sh`, `tools/sign.sh`, `tools/notarize.sh` | Signing with an Apple Developer ID: setting it up, and how CI signs each build and has Apple notarise it. `tools/BusyBarSign.entitlements` is what the app asks of macOS. |
| `tools/make-signing-cert.sh` | The project's own self-signed certificate, for signing without a Developer ID. |
| `streamdeck/` | The Stream Deck plugin: `src/key.js` draws the keys with the simulator's engine; `src/live.js` asks the app once a second for every key; `src/status-action.js`, `src/meeting-actions.js` and `src/away-actions.js` handle presses. |
| `tools/icon/make_icon.py` | Draws the app icon (`Resources/Assets.xcassets`). |
| `simulator/` | The browser version, where the look and the rules are designed. `day.js` is the sample day the day player and the checks use. |
| `Checks/` | Tests that run anywhere Swift does. |

## What's been verified — and what hasn't

**Built on macOS** by GitHub Actions with Xcode 16.4 (Swift 6.1.2): the whole
app, as a universal (Apple silicon + Intel) binary, signed with an Apple Developer ID and notarised by Apple (from
2.12), and opened once signed to check it answers; no compiler
errors or warnings in its code.

**Verified by running**, on macOS by GitHub Actions on every build (`Checks/run.sh`):

- **The Swift engine matches the simulator LED for LED** across 244 moments —
  every state, wide and stacked, through the press, shockwave, announcement,
  collapse, slide-in, LATE FOR CALL's and MTG's pulse and the muted call's glow and flashing mic,
  the time-left line filling in, white, amber and swept, and CALL SOON's
  last two minutes widening across the bar, held and drawing back,
  NEARBY and BACK IN counting down, each with the countdown the app gives
  it, LUNCH counting down to when you're back, words of your own for
  Nearby through every way of fitting one, the quarter-hourly scroll
  out and back in, and the world clocks through each layout, wide and
  stacked — settling into the split, a city rolling in, the board rolling
  up, held and away, the ticker, resting, a skipped clash, the board over
  the rest, FREE pressed down as a call starts, and with one or two
  cities fewer — to within float rounding. Both
  take and turn away the same words for Nearby, and rest the LEDs at the
  same brightness at the same moments, and stop the sheen on a resting wall
  after the same pass. What you see in the
  simulator is what the app draws.
- **The Swift status rules decide exactly what the simulator's do** in 3,281
  cases, down to the meeting each call's time-left line is for, and pick the
  same events for the Leave key to end: a scripted working day every 15 seconds — a call joined late and
  left early with nothing after it, one left early with a call straight
  after, one never joined, an in-person meeting, a tentative one, lunch
  with a call inside it, a no-meetings block, phone calls, a venue, a
  flight — with and without the manual controls, plus back-to-back chains,
  overruns and how each kind of Outlook event is read (safelinks, Teams
  rooms, cancelled titles, Show As, and where it is: a booked room, a room
  code, your office, a venue, a restaurant, a dial-in, "TBC"), calls marked
  in person, a meeting in a room started with you at the Mac, and the away
  keys and a locked Mac across the day, your own appointments elsewhere,
  events ended early, and calls left with the Leave key (a meeting in a room
  with a link, a phone-call block, one joined early, an overrun into the next,
  a call inside lunch, a meeting somewhere else you dialled into, a call on a
  day on site), calls and meetings left with the app's own button, and a
  meeting in a room left, then ended with END. The rules themselves have 335
  hand-checked cases (`simulator/tools/rules-check.js`).
- **The wall's hours** (`Checks/hours`): in hours from 07:30 to just before
  19:00 on weekdays, out all weekend, the same either side of the clocks
  going back; dark only out of hours and only with nothing going on; a span
  past midnight belonging to the day it starts; the settings kept, and
  nonsense in them left out.
- **The away keys** (`Checks/away`): Nearby and Lunch on and off, Back
  In ten minutes a press from the first (and from then, once it's run out),
  no further than a working day, and running out on time.
- **The screen saver loads and shows the sign** (on every build, after it):
  loaded as macOS's host loads it — the bundle's principal class, made with
  `initWithFrame:isPreview:` — on a screen with a stand-in for the app, it
  shows BACK IN, laid out as the wall on the wall's monitor and as the wide
  bar on any other, asks once a second as the app expects, and stops asking
  when stopped (`Checks/saver-load`). It reads every kind of the app's
  answer right (`Checks/saver`).
- **Every LED lands on whole pixels** on eight common displays — 4K at 1× and
  2×, 1080p, 1440p, 5K, 6K, ultrawide — and at all three floating sizes at 1×
  and 2×, with the whole device inside the window. (This check caught a real bug.)
  **The orbit** steps a pixel at a time, stays within an LED and visits every
  position evenly at nine pitches, and at its furthest the wide bar's LEDs
  stay on the case's face (which they don't with smaller corners). The
  camera's light (2.11) sits under the control strip, inside the face, and
  clear of the LEDs at the top of their orbit.
- **A frame takes under 3 ms** for the wide bar at 4K in the worst case, and
  under 1 ms for the stacked layout at 960 × 540, on four slow virtual
  cores — the display allows 16.7 ms.
- **The panel draws only what's needed, and shows exactly what drawing every
  frame did** (`Checks/raster`): its own schedule against every display frame
  through 22 scenes, seven of them the time left's, with not one frame
  different; a buffer drawn a changed LED at a time is the frame drawn whole.
  Cutting the schedule short — the sheen's reach at 26 LEDs rather than 34.7,
  or the muted mic's flash left out — fails it.
- **The call detector makes the right decisions** on a scripted 52 seconds:
  Zoom lights the sign after exactly 2 s and it goes dark exactly 10 s after;
  dictation through a helper, an always-listening Apple process and a
  one-second blip don't light it; both overrides are instant; Meet in a
  Chrome helper does light it; the Leave key goes back to FREE at once, not
  Do Not Disturb, and stays FREE while the app lets go of the mic, and with
  Force ON A CALL on puts it back to Automatic — but a mic still held once
  the grace is up lights the sign again; and the microphone's own sessions,
  which the calendar rules use, come out as Zoom 1–7 s, Meet 31 s to the
  Leave key, Zoom 41 s to the Leave key, and Zoom again from 48 s.
- **The Stream Deck plugin works end to end** against a stand-in Stream
  Deck and a stand-in app (`streamdeck/test/e2e.js`): it registers, draws
  the key in the sign's colour, redraws a countdown once a second within
  300 ms of the second turning, starts and ends Do Not Disturb on a press,
  shows a tick on a call, turns the Mute key from LIVE to MUTED on a press,
  warns when a press didn't take, leaves only when a held Leave key is held,
  and with the Leave key left on a press, leaves on release and ends the
  meeting for everyone when held a second, says END outside a meeting
  while the sign shows a calendar event and ends it on a press, lights Back In with ten minutes
  a press and ends it on a hold, turns Lunch and Nearby on and off one at
  a time, has Nearby say the word the app gives it,
  says APP OFF and warns on a press while the app is away, recovers when
  it's back, and stops asking when no key shows it. Its key drawing has 187
  checks of its own: every state the engine has, every word and countdown
  inside the key, the countdown text against the bar's, every face of
  the Mute, Leave and away keys, and the widest words of your own the sign
  takes for Nearby, on the Nearby and Status keys (`streamdeck/test/keys.js`).
- **Teams and Zoom are followed and pressed right** (`Checks/meeting`, Teams
  Meeting Keys' helper tests carried across, and more: 145 checks) against a scripted
  Teams and Zoom: the mute state from the mic button and Zoom's menu; a
  flyout covering the toolbar keeps the last reading for 20 s, a closed
  window or "Rejoin" ends the meeting at once; a press of the meeting's own
  button is checked, and one with no effect asks for the shortcut; Zoom's
  "Leave meeting?" answered with "Leave meeting" on a press, host or not,
  and "End meeting for all" on a hold only when it's offered, never a
  toolbar button of the same name; a host who leaves then gets "Assign and
  leave", only once Zoom has picked someone; a Teams meeting window showing only its
  title-bar buttons makes Teams be asked as VoiceOver asks;
  the survey closed with Dismiss and focus handed back, never Submit or a
  thumbs, a stubborn one tried once each way then left, a live meeting
  window never touched, an unknown popup reported once and left alone, a
  chat window full of text never taken for a survey; Inspect and Capture
  never showing chat; and Teams Meeting Keys' own `teams-ui.json` loading
  as a patterns file. And lightly (2.8.9): no switch turned on with no
  meeting window; AXManualAccessibility on for a meeting, and
  AXEnhancedUserInterface too when its page doesn't show, both put back off
  once it and its survey watch are over, in the opposite order, and when
  Teams quits; one VoiceOver turned on left on; one an earlier copy left on
  put back by the next; switched off, not one Accessibility call to Teams or
  Zoom in two minutes, Inspect, Capture and a key press included; windows
  listed less and less often with no meeting, Zoom's menu not walked but now
  and then, and an app taking the mic looked at at once. Taking out the
  putting back, the switch-off or the backing off each fails it.
- **Mute buttons are read right** (`Checks/mute`): 43 labels from Teams (in
  English and French), Zoom, Meet, Slack, Webex and FaceTime read as muted or
  live, a "Mute" that keeps its name read by its state, and the look-alikes —
  "Mute all", "Mute notifications", "Mute speaker", "Ask all to unmute" —
  ignored. And 34 names for what ends a call: "End", "Leave Call", "Close",
  "End call", "Hang up", WhatsApp's menu "End Call" and the French, against
  "Leave group", "End-to-end encrypted", "Voice call", "Decline" and the
  like.
- **FaceTime and WhatsApp are pressed right** (`Checks/callkeys`) against a
  scripted FaceTime and WhatsApp: Mute presses the call window's mic button
  (or FaceTime's menu-bar "Mute" when the window's controls are hidden) and
  is only claimed once it flips; Leave presses End, Leave Call, End call or
  Hang up and is only claimed once it's gone; FaceTime's buttons that show
  only under the pointer, shown by a nudge or by moving the pointer over its
  window and back, never outside a call; WhatsApp's menu "Mute Microphone"
  and "End Call", never its chats' "Mute"; a hold just leaves; focus is
  handed back; a press the app was slow to answer is still checked; and
  nothing is pressed outside a call — not WhatsApp's chat "Mute" or a
  group's "Leave", not a lone "End" away from a mic button, not FaceTime's
  recents. Inspect shows what each key would press and leaves chat names out.
- **The camera, as the sign follows it** (`Checks/camera`): CAMERA ON at
  once as it comes on mid-call; none for a camera already on as a call
  starts; CAMERA OFF 2 seconds after it goes off mid-call, but not as you
  hang up (camera and mic let go together, or a second apart), nor after the
  Leave key; every change announced, however often; a half-second dropout
  ignored; nothing outside a call. And CAMERA ON and OFF through every phase
  of the change, wide and stacked, and the stacked dot breathing and steady
  while muted, LED for LED with the simulator (above).
- **The Camera key presses the right thing** (`Checks/camerakey`) against
  scripted Teams (its `video-button`, beside "Camera options"), Zoom (Stop
  Video, never Video Settings…), FaceTime (its Camera button shown by a
  pointer nudge, never the camera's name in its Video menu, the pointer left
  where it was), WhatsApp (the call's "Turn off camera", never a chat's
  "Start video call") and Google Meet in Chrome (not its options or
  settings): each pressed, and checked by the camera starting or stopping.
  Nothing pressed where there's no camera button, and a press that changes
  nothing reported as not done.
- **The web server's request handling** (`Checks/http`): requests read
  whole when they arrive in pieces, anything from a web page (an Origin, or
  a Host that isn't 127.0.0.1 or localhost) turned away, and the exact JSON
  the plugin and the screen saver read, `dark` out of hours, `canEnd` and
  the time-left line's meeting included, and the END route.
- The pixel fonts decode correctly, and every source file parses.

**Run on a real Mac** — its author's, with an Outlook calendar through
Calendar.app and an Elgato Stream Deck:

- The app follows the microphone and the calendar through real calls.
- The Stream Deck plugin, installed from its release file, shows the sign
  live on a key through the app's web server.
- On real Teams and Zoom meetings: the mute state read on the sign and the
  Mute key, the Mute and Leave keys pressing the meeting (found here: Teams
  only shows its meeting controls to Accessibility once asked as VoiceOver
  asks, and Zoom's host gets a "Leave meeting?" prompt, then "Assign a new
  host" — both now answered, the second from 2.8.5 through its preview
  build), and no crash pressing a key with the settings window in front
  (that was found here too).
- An update installing itself — build 35 to build 36 — with no Open Anyway
  and Accessibility still allowed, both builds signed with the project's
  certificate. **Not yet**, from 2.12: an update between two builds signed
  with the Developer ID, which the app now swaps in itself before it quits,
  and the calendar under the hardened runtime.
- Where a meeting is, on the author's own Outlook calendar through the
  preview builds. That is how it was found that a typed location naming
  one of the company's sites, with no room booked, read as OUT ON SITE (it
  now reads as a company site: MEETING), and that a Lunch block shown as Out of Office
  said OUT OF OFFICE (your own lunch is now LUNCH, counting down to when
  you're back).
- The settings window's sidebar and its sections, World clocks with its
  preview, and the Call apps page, through the preview builds.

**In use on a real Mac (21–30 Nov 2026, 2.9.1 and 2.10):** no video
freezing in Teams through a week of real calls. It had been freezing while
the wall drew on every display refresh: about 0.9 of a core all day for Busy
Bar Sign, with WindowServer at 22–45%, on the author's Mac Studio. Drawing
only when something moves (2.8.8) and reading Teams and Zoom lightly (2.8.9)
took Busy Bar Sign to 7–18% of a core during Teams calls on the same Mac.

**Checked on a real Mac (25 Nov 2026, 2.10 preview):** CAMERA ON and
CAMERA OFF and the tally on a real Zoom meeting and a real Teams call,
turning video on and off with each app's own button. In a Teams test call
with Settings ▸ Devices open, the first preview never said CAMERA OFF: the
camera preview there kept the camera running. From build 120 Teams is read
from its own camera button, and the same test call says CAMERA OFF. The
Camera key on a real Stream Deck in Teams: grey OFF with no call, green ON
and red OFF in a call. And the bold announcements. **Not yet:** the Camera
key in FaceTime, WhatsApp and Meet (their camera buttons' names are
expected, not seen — **Inspect meeting controls** during a call lists what
the key would press), the stacked layout's dot and the screen saver on a
real call, and the tally on the floating window.

**Checked on a real Mac (4 Dec 2026, 2.11 preview):** the wider tally along
the top of the case, on the wall.

**Checked on a real Mac (21 Nov 2026, 2.9.1):** the Leave key on a real
Stream Deck putting the sign straight back. In a Teams call in the
calendar, FREE at once, not after the mic's 10 s, and the time-left line
gone with it; a meeting in a room with a Teams link, joined from the desk,
FREE rather than MEETING; CALL IN with a call or meeting in the next ten
minutes; Do Not Disturb ended by the press; a Zoom meeting you host, held
to end it for everyone; a FaceTime call, FREE at once; and ON A CALL back
within a couple of seconds on joining the next meeting straight after.
Outside a meeting, its END ends the event on the sign. And the time-left
line (2.9) on the wall through a real meeting: white, amber for the last
five minutes, and the sweep in the last two.

**Checked on a real Mac (3 Nov 2026, 2.8.7 preview):** the Mute and Leave keys
on a FaceTime call. Leave brings FaceTime's buttons up under the pointer —
"FaceTime", "Camera", "Microphone", "More", "End" — presses End, and the call
ends; Mute mutes and unmutes through its Video menu's "Mute". **Not yet:** a
WhatsApp call (its menus "Mute Microphone" and "End Call" were seen outside a
call, greyed out). If a key shows the warning triangle on a call,
**Inspect meeting controls** during the call lists what the app shows. Also:
the care of the screen in the app itself —
the orbit, resting and dark wall drawn by `BarDisplayView` and the screen
saver, the Working hours card, and above all `DisplayWindow` letting the
displays sleep out of hours and waking them when the hours begin
(`IOPMAssertionDeclareUserActivity`), on whatever the wall is. The engine,
the orbit and the hours beneath them are checked, and the simulator shows
the look. The world clocks on the wall itself, through a day of FREE —
the board, resting and the ticker at their real times. For places and in person: whether EventKit marks a room booked on an Outlook invite as a room (if
not, the location words and room codes still catch it), whether the Mac's
idle time reads right for LATE FOR MTG, and the Status key's press during
LATE. And the away keys and the screen saver — whether `Away.swift` sees the Mac lock and unlock and starts the screen
saver (`ScreenSaverEngine`), whether `SaverInstaller.swift` puts it in place,
and above all whether macOS 27's screen saver host shows it on every
monitor, lets it reach the app, and stops it when you're back. The
time-left line (2.9) refilling at the change from one back-to-back meeting
to the next, and the screen saver drawing it from the app's answer.

**Run, but on one Mac only:** the AppKit, SwiftUI, Core Audio, EventKit and
Network code — `DisplayWindow`, `FloatingWindow`, `ControlsWindow`,
`BusyBarSignApp`, `LEDPanelView`, `BarDisplayView`, `AudioProbe`,
`CameraProbe`, `CalendarSource`, `StatusModel`, `LocalServer`, `Updater`,
and the Accessibility side of `MuteDetector` and `Sources/Meeting/`
(`AXMeetingBackend`, `MeetingKeys`) — has no automated checks of its own;
the meeting logic beneath it does (`Checks/meeting`, `Checks/callkeys`, `Checks/camerakey`). If something
misbehaves on another Mac, these are the likeliest places:

1. `AudioProbe.swift` — the Core Audio process properties: does the menu's
   Microphone list show the app you're calling from?
2. `DisplayWindow.swift` — placement on the wall screen, and the scaled-mode
   warning (`CGDisplayCopyAllDisplayModes`).
3. `LEDPanelView.swift` — the display link (`NSView.displayLink`, macOS 14),
   and the IOSurfaces the panel is shown from. If the wall's colours look
   different from 2.8.7, the sRGB tag on them is where to look.
4. `FloatingWindow.swift` — the window's shadow, traced from the device's
   outline; if it's missing or boxy, that's where to look.
5. `CalendarSource.swift` — the permission prompt, and how Exchange events
   arrive through EventKit: does the Calendar section list your Outlook
   calendar, and during a Teams meeting does the Status section say "On
   “…”" rather than "Microphone in use"? If a Teams meeting shows MEETING
   instead of a call, its join link isn't where the rules look — or its
   location names your office or a room. In a booked room, the Status section
   should say "In a meeting, in a room"; if it says "In a meeting", EventKit
   isn't marking the room as one, so add a word from its name to
   **Meeting rooms**.
6. `LocalServer.swift` — if the Stream Deck key says APP OFF while the app
   is running, `curl http://127.0.0.1:47811/status` should answer with the
   sign's state; if it doesn't, the listener didn't start (the controls'
   Status section says why).
7. `Sources/Meeting/` and `MuteDetector.swift` — on a Teams call, Settings ▸
   Call apps should show the meeting window and its mute button (“Unmute
   mic” · muted). If it says "Not in a meeting" or "mute unknown", press
   **Inspect meeting controls**: it lists the meeting windows and every
   button with an id. No `#microphone-button` means Teams has renamed it, or
   isn't exposing its toolbar; a different label means a mute rule in the
   patterns file needs adding. The keys still work meanwhile, through the
   keyboard shortcut.

## Updates

Busy Bar Sign updates itself from this repository's releases. It looks at
launch and every four hours, and installs a newer build when you're not on a
call or in a meeting: it closes, swaps in the new copy and reopens, in a
second or two. **Settings ▸ Updates** shows the build you have,
checks or installs on demand, and can switch the automatic install off; the
menu-bar menu has **Check for Updates** too.

- Every copy follows main's **latest** release. Switch on **Get preview
  builds** and it follows the **preview** release too: a pull
  request's build, before it's merged, installed as main's are. There's one
  preview at a time, whichever pull request was pushed last. Each build is
  numbered by its CI run, and only a higher number is an update
  (`Sources/UpdateCheck.swift`, checked by `Checks/update`), so a preview
  gives way to main's build once its pull request is merged.
- A preview build says so in Settings ▸ Updates: an orange
  **PREVIEW** tag and the pull request it was built from. It
  starts with Get preview builds on. Switch it off and it waits for main's
  next build — or **Back to Main Release** installs main's current one now,
  though its number is lower.
- It only installs a download signed as the running copy is
  ([Signing](#signing)), so the update is the
  same app to macOS and keeps its permissions. A download the app makes
  itself isn't quarantined, so there's no Open Anyway. A copy signed ad hoc
  (built before the certificate, or locally in Xcode) never installs one,
  and one from before the Developer ID can't install the first build with it:
  install that by hand, once.
- It needs to be able to replace itself: in Applications, opened from there,
  by someone allowed to change Applications. Otherwise Settings says so, and
  the release page is the way.
- The Stream Deck plugin can't be installed for you — Stream Deck always
  asks first — so once the app is up to date, a newer plugin is opened in
  Stream Deck for you, once per version and only when you're off calls (and
  installing updates automatically): click **Install** when Stream Deck
  asks. Missed it? **Update…** in Settings ▸ Stream Deck, or the menu's **Update
  the Stream Deck Plugin…**, opens it again. Settings ▸ Stream Deck shows the
  plugin's version.
- An install can stop part way, leaving the new version's number over the
  old plugin's code: the keys then do what the old one did, though the
  version looks right. The plugin's code says its own version on its first
  line, and the app checks the two agree: if they don't,
  Settings says **not fully installed** with a **Reinstall…** button, and
  the menu offers **Reinstall the Stream Deck Plugin…**.

## Signing

macOS gives permissions such as Accessibility to an app as it's signed. A
build signed ad hoc (Xcode's "Sign to Run Locally") is known only by its own
contents, so every new build is a stranger and has to be allowed again. So
GitHub signs each build with a certificate (`tools/sign.sh`), and macOS knows
them all as the same app. Which one depends on the repository's Actions
secrets:

| Secrets | Signed with | First open |
|---|---|---|
| `DEVELOPER_ID_P12`, `DEVELOPER_ID_PASSWORD`, `NOTARY_KEY_P8`, `NOTARY_KEY_ID`, `NOTARY_ISSUER_ID` — all five | An Apple Developer ID, then notarised by Apple (`tools/notarize.sh`) | **Open** |
| `SIGNING_CERT_P12`, `SIGNING_CERT_PASSWORD` | The project's own self-signed certificate ([`tools/make-signing-cert.sh`](tools/make-signing-cert.sh)) | **Open Anyway** |
| None | Ad hoc; the build checks signing with a throwaway certificate | **Open Anyway** |

**Setting up the Developer ID**, on a Mac, as the Account Holder of an Apple
Developer Program membership:

1. `tools/make-developer-id.sh` makes a private key and a certificate
   request, and opens Apple's page to upload it to: choose **Developer ID
   Application**, and **G2 Sub-CA** if it asks.
2. `tools/make-developer-id.sh ~/Downloads/developerID_application.cer` turns
   the certificate into the first two secrets, and says where the other three
   come from (an App Store Connect API **team** key).
3. **Actions ▸ Build Mac app ▸ Run workflow** on `main`.

- **The first build signed with it is installed by hand, once.** A copy
  signed with the project's own certificate refuses it (Settings ▸ Updates
  says it's signed differently), and to macOS it's a new app: **Reset and ask
  again** in Settings ▸ Call apps, and allow the calendar if it asks. After
  that, updates install themselves and keep their permissions.
- **Don't go back.** With the Developer ID's secrets gone, builds are signed
  with the project's own certificate again, and every copy refuses them.
- **The certificate runs out** (Apple says after a year). Do the two steps
  again before then and replace the first two secrets. Copies out there keep
  working, and updating: they go by the developer team, not the certificate.
- If Apple turns a build down — or the membership has lapsed, or there's a
  new agreement to accept — the build fails with Apple's reasons and nothing
  is published.
- With only some of the five secrets, or one that isn't what it should be,
  the build stops at the start and says which
  (`tools/check-signing-secrets.sh`).
- The certificate carries the name on the Apple Developer account, and
  anyone with the app can read it.
- Notarising needs the **hardened runtime**, so every signed build has it.
  It refuses the calendar unless the app says it uses it
  (`tools/BusyBarSign.entitlements`); anything new that the hardened runtime
  guards needs adding there. The build opens the signed app and checks it
  answers before it's published.

Whoever has the secrets could sign an app macOS would take for Busy Bar
Sign, so they stay secret.

## Running the checks

```sh
Checks/run.sh          # needs swiftc (Xcode), node and npm
```

## Handing this to Claude Code on your Mac

From the project directory run `claude`, then:

> This SwiftUI macOS app, and its Stream Deck plugin in streamdeck/, are in
> use on one Mac — read README.md. Run `xcodegen generate`, build with
> xcodebuild, run Checks/run.sh (it tests the plugin too), then launch the
> app and compare it against simulator/index.html.

## Credits and licences

- Pixel fonts from the [BUSY Status Bar firmware](https://github.com/busy-app/busybar-firmware)
  — © 2021 TakWolf ([Ark Pixel](https://ark-pixel-font.takwolf.com/)), © 2024–2026 Flipper FZCO —
  under the SIL Open Font License 1.1 (`LICENSES/OFL-1.1.txt`).
- The transitions are original code, modelled on the firmware's CC BY-SA 4.0
  animations; no animation frames are included.
- BUSY Bar is a product of Flipper Devices; the name is used here to say what
  this imitates. Not affiliated with or endorsed by Flipper Devices.
