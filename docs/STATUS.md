# Status: Solfège Master XR

Last updated 24 November 2026. The full history is in `git log`.

## Platforms

| Platform | State | Verified on |
|---|---|---|
| **Web** (main target) | Working; public at https://sterlingy.github.io/SolfegeXR/ (GitHub Pages, `tools/pages/publish_pages.sh`), test builds through the tunnel ([HOSTING.md](HOSTING.md)) | Desktop Chrome (mic), Android Chrome (mic), iPad Pro Safari (mic, audio-session fix active) |
| iPhone (Safari) | Should match iPad; silent-switch fix in place | Not yet |
| Desktop (native Windows) | Native mic plus C++ detector working | This PC: a 220 Hz tone through the speakers detected as 220.1 Hz |
| Native Android | Detector library built (`bin/libsolfege.android.template_debug.arm64.so`; release build not yet); APK via `tools/android/build_apk.ps1`, run from your own PowerShell | — |
| Android XR / OpenXR | After native Android; APK not yet built with the XR addons | — |
| **WebXR** (AR on glasses) | Working through the Shivoo XR addon's two-pass stereo | XREAL Aura (Chrome 157): `immersive-ar`, steady 72 fps, both hands tracked, pinch to tap, windows moved and recentered, manual window read (19 Nov 2026) |

## Features

| Area | State |
|---|---|
| Pitch trace, scoring, feedback | Done |
| Sheet music view (staff in the learner's key, voice overlaid, notes colored after singing) | Done; checked in desktop screenshots, not yet on a phone or in AR |
| Range test, key setup, tempo control | Done |
| Sirens and slides (pitch matching) | Done |
| Core curriculum (10 skills), mastery, progress over days | Done; thresholds are defaults to tune |
| 11 curated songs | Done, but melodies 2–10 are drafts to check ([SONGS.md](SONGS.md)); Carol is an original layering, not Leontovych's score |
| Song import (MusicXML, MIDI), song courses | Done |
| Choosing your part (voice) in a song: every voice of a score, including two-staff SATB, with the closest one marked | Done; God Rest Ye has S, A, T, B from the scan. Checked in desktop screenshots, not on a phone |
| Playback sounds: Warm, Flute, Choir (ooh), Soft organ, picked in Settings or at the top right of any exercise | Done; web and desktop render the same samples (`node tests/synth_parity.mjs`). Not yet heard on a phone |
| Lyrics display | Done; God Rest Ye has its words (verses 1–5 from the Open Hymnal scan; the app shows verse 1). Other built-in songs wait on lyric choices. A whole-song run shows its words under the notes only |
| Backing track (chords follow the melody) | Done; needs headphones |
| Ensemble stages (guide, fading guide, other parts) | Basic version done; needs headphones |
| Web synth (AudioWorklet), web mic (AudioWorklet YIN) | Done |
| Mic picker, silent-mic warning, no speaker bleed without headphones | Done |
| Installable app (PWA) with update prompt | Done; icon "Do re mi" (`icons/icon_source.svg`, rendered by `tools/make_icon.gd`) |
| Timing check | Done; real device numbers not measured yet |
| Sound in sync with the scrolling bars (output latency compensated) | Done; checked by ear on phone, web and WebAR |
| Smoothed voice line ("Smooth my voice line" in Settings, on by default) | Done; checked with a real voice |
| Drag anywhere to scroll, including on buttons (touch, mouse, XR pointer) | Done; checked in a desktop browser, not yet on a phone or the Aura |
| User manual, privacy page | Done (`/manual/`, `/privacy/`) |
| C++ detector as WebAssembly | Done: the web build runs `web/yin.wasm`, with the JS detector as fallback (`?detector=js`); matches JS exactly (`node tests/wasm_parity.mjs`) |
| XR: app panel, hand-sign window, movable windows, recenter | Done (web); every button responds to an XR tap (checked in the desktop preview) |
| XR: manual and privacy in their own window | Done |

## To do

- **Settings gear on every screen.** A gear icon button, the same on every screen, practice and whole-song runs included, so the learner can reach Settings from anywhere. On the home screen the gear takes the Settings button's place.
- **Home screen: swap Manual and Settings** in the top row, so it reads Progress, Free sing, Manual, then Settings (as the gear).
- **Lyrics on/off switch.** One remembered switch for everything: a "Lyrics" button in the practice controls row plus a matching Settings switch. It covers the words above the trace, under the note bars and under the sheet music notes, in phrase drills and whole-song runs.
- **Bigger words under the notes in the sheet music view on native builds.** Done on the web: the solfège and lyrics there are twice the old size, with the notes spaced further apart so the words don't collide (`SheetPainter.text_scale`). Android and desktop builds keep the original size until this is applied there too.
- **Level meter in the microphone button.** A live input level from the chosen microphone inside the button, so the learner can see sound is coming in.

## Needs a person

- **Check melodies 2–10** in MuseScore, and choose lyric versions.
- **Carol of the Bells:** a public-domain Leontovych score, if the original arrangement is wanted.
- **iPhone test; Timing check on real phones** (Settings → Check timing).
- **Approvals:**
  - a way to install on the phone

## Known limits

- The quick-tunnel address changes if the PC restarts.
- In AR, **Import a song → Choose a file** opens the browser's file picker behind the AR view, and the "A new version is ready" bar reloads the page, which ends AR. Use both outside AR for now.
- In AR, the manual's one diagram shows as its caption only, and links to other websites do nothing.
- On the web, a hidden tab pauses the app. The synth goes quiet, and the exercise picks up when the tab is back.
- When someone is remoted into the studio PC, Windows can hand audio to the remote session, so the PC's own mic may be unavailable to native builds. The app shows the silent-input warning.
