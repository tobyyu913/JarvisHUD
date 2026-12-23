<p align="center">
  <img src="docs/hud.png" width="820" alt="JarvisHUD chat panel">
</p>

<h1 align="center">JarvisHUD</h1>

<p align="center">
  Replace Siri on your Mac with an Iron Man <b>J.A.R.V.I.S.</b> style assistant.<br>
  Chat through <b>Groq, Gemini, OpenAI, Anthropic, OpenRouter, Ollama</b> or any OpenAI-compatible API, a live telemetry overlay with real sensor data, and fan control. All from the menu bar.
</p>

---

## What it does

| Shortcut | Action |
|---|---|
| **⌥ Space** (default) | Summon JARVIS. A glowing ring spins up in the top-right corner, a panel expands leftward, and you type. Press again or hit Esc to dismiss. |
| **⌃⌥ Space** | Toggle the telemetry overlay. Live stats are painted around the edges of the screen. |
| **"Jarvis, …"** | Wake word. While listening (automatically on AC power, or forced on from the menu) just say *Jarvis* followed by your question. The HUD pops up, your words appear as you speak, and the question is sent when you pause. |
| **◎ menu** | AI provider, web search, wake word, memory, risky-action confirmation, fan control, clear conversation, quit. |

On macOS, open **◎ → Summon Shortcut…**, press a key combination, and click **Save**. Use **Restore Default** to switch back to **⌥ Space**.

### JARVIS is an agent

He doesn't just answer, he acts. Every reply can call a tool, read the result and continue, up to eight steps, with each step shown dimly in the panel as it happens. Tools:

- **shell**: run any zsh command
- **applescript**: control apps, Finder, Music, volume, notifications
- **open**: launch an app, URL or file
- **read_file / write_file**
- **search**: web search, if configured
- **telemetry**: a fresh sensor snapshot
- **fans**: set or release cooling fans
- **clipboard**: read or set
- **recall**: search everything he has heard (see below)
- **remember / forget**: keep or drop a note permanently

> *Clean up the screenshots on my desktop into a folder.*
> *What's using port 3000? Kill it.*
> *Open the last PDF I downloaded.*
> *Set the volume to 20 and play some jazz.*

Risky actions (deleting, sudo, AppleScript, writing files, installs, network downloads) ask first, right inside the panel: press Return to allow or Esc to deny. Turn that off under ◎ → *Ask Before Risky Actions* if you trust him completely. This works with every provider because it uses a plain-text tool protocol rather than provider-specific function calling.

### Always listening, with a memory

With the wake word on, JARVIS listens 24/7 through the Mac's microphone using Apple's **on-device** speech recognition. Audio never leaves the machine; only the question you ask him is sent to your AI provider. Everything he hears is written, with a timestamp, to a plain-text log in `~/Library/Application Support/JarvisHUD/heard/` and kept for 14 days. That log is what lets him answer about your day:

> *Jarvis, remember I left the car keys in the blue bowl by the door.*
> *Jarvis, where did I leave my keys?*
> *Jarvis, what did we decide about the deadline in that call this morning?*
> *Jarvis, what happened today?*

"Remember" stores a permanent note (`notes.json`, always visible to him). Anything else he looks up with the **recall** tool, which searches the heard log by keyword or by time window. Speech-to-text is imperfect, so he treats the log as approximate.

Listening modes under ◎ → *Wake Word "Jarvis"*: **Automatic** (on while plugged in, off on battery), **Always On**, **Off**. The menu bar icon shows 🎙 while he is listening, and macOS shows its orange microphone indicator. The same submenu has *Forget Today's Transcript*, *Forget Everything Heard*, *Forget Remembered Notes* and *Show Memory Folder*. It is your Mac and your log: delete it whenever you like.

### JARVIS, in character

Replies come back the way he talks in the films: calm British butler, dry deadpan wit, "sir" when it fits, and short status-readout answers. Works with any model. Every question also carries a snapshot of your Mac's live telemetry, so you can just ask:

> *How's the machine running?*
> *Are the fans okay? Spin them up to 4000.*
> *What's eating my CPU?*

### Web search

On macOS, **◎ → Web Search… → Background Chromium** uses the browser bundled with the app. It runs in a separate, muted session without opening visible tabs or accessing your usual browser profile. No search key is required. Existing search preferences are preserved.

Public search phrases go to Bing and Wikipedia, with Google News for news or fallback. The selected AI provider can see search results. Use Off to disable the built-in search tool. You can also use a keyed provider.

| Provider | Key |
|---|---|
| Tavily | app.tavily.com (free tier) |
| Brave Search | api.search.brave.com (free tier) |
| Serper (Google results) | serper.dev (free tier) |

### Local models on macOS

Start Ollama or the LM Studio server and select its local preset under **◎ → AI Provider…**. Choose a model from the dropdown. Use refresh after downloading more models. The Reasoning menu offers Auto and any levels reported by the server. Changing only the reasoning level keeps your conversation.

Local presets use the default localhost addresses and disable API key entry. Choose Custom (OpenAI-compatible) for a different server address or authentication.

### AI modes on macOS

**Auto** can send difficult questions to Codex through your ChatGPT login. **Provider Only** keeps questions with the selected provider. **Codex Only** uses the read-only adviser without local action tools. Sign in from **◎ → AI Mode** using the installed ChatGPT app with Codex CLI. ChatGPT usage limits apply. Local Ollama Qwen4 chooses High or XHigh based on the request.

### Telemetry overlay

<p align="center">
  <img src="docs/telemetry.png" width="900" alt="JarvisHUD telemetry overlay">
</p>

Click-through, refreshed every second, and it re-fits itself when you enter or leave a full-screen app.

- **CPU** total plus every core
- **Memory, swap, disk, load average**
- **Top processes** by CPU
- **Thermal and fans** read straight from the SMC: each fan in rpm against its maximum, plus CPU, GPU, battery, SSD, ambient, PMU and palm-rest temperatures
- **Network** down and up throughput, **battery** percent and time remaining
- **System** chip, macOS version, uptime, thermal pressure, IP, hostname
- Bars turn amber past 60 percent and red past 85 percent

### Fan control

Apple Silicon fans can only be set as root, so JarvisHUD ships a tiny helper binary (`jarvisfan`) that you install once from the menu with an admin password prompt. After that:

- **◎ → Fans** gives you Automatic, fixed speeds, or Maximum
- Or ask JARVIS in plain English. He confirms in character and the app executes it.
- The overlay shows `[AUTO]` or `[MANUAL]` in the thermal card title
- Fans always return to automatic when the app quits

Speeds are clamped to the fan's own min and max as reported by the SMC.

## Install

### From the DMG

1. Download `JarvisHUD.dmg` from the [latest release](../../releases/latest).
2. Open it and drag **JarvisHUD** to **Applications**.
3. Launch it. The build is signed with a personal developer certificate, not notarized, so the first time macOS may block it: open **System Settings → Privacy & Security** and click **Open Anyway**.

### From source

```sh
git clone https://github.com/tobyyu913/JarvisHUD.git
cd JarvisHUD
./build.sh          # builds build/JarvisHUD.app
./make-dmg.sh       # optional: also packages build/JarvisHUD.dmg
open build/JarvisHUD.app
```

Needs the Xcode command line tools, Node.js with npm, and internet access to fetch the pinned browser runtime. Edit `SIGN` in `build.sh` to your own signing identity. Ad-hoc signing (`-`) works too, but macOS will re-ask for permissions after every rebuild because the app's identity changes.

## First-run setup

1. **Permissions.** Grant **Accessibility** and **Input Monitoring** when prompted, then quit and relaunch from the ◎ menu. This is what lets the app see the hotkey and swallow it before Siri does.
2. **AI provider.** ◎ → *AI Provider…*, pick a preset, paste your key. Groq is the default (fast and free tier friendly). Presets fill in the base URL and a sensible model; edit either freely.

   | Preset | Protocol | Default model | Key |
   |---|---|---|---|
   | Groq | OpenAI-compatible | `llama-3.3-70b-versatile` | console.groq.com/keys |
   | Gemini | Google native | `gemini-2.5-flash` | aistudio.google.com/apikey |
   | OpenAI | OpenAI | `gpt-4o-mini` | platform.openai.com |
   | Anthropic | Messages API | `claude-opus-5-5` | console.anthropic.com |
   | OpenRouter, xAI, Mistral | OpenAI-compatible | varies | their consoles |
   | Ollama, LM Studio | OpenAI-compatible, local | whatever you've pulled | none |
   | Custom | OpenAI-compatible | yours | yours |

   Anything that speaks the OpenAI `chat/completions` format works via *Custom*: just set the base URL (ending in `/v1`) and model name.
3. **Wake word.** On first launch (on AC power) macOS asks for **Speech Recognition** and **Microphone**. Allow both. Apple's prompt says speech "may be sent to Apple"; this app requests on-device recognition, which every Apple Silicon Mac supports, so it stays local.
4. **Web search (optional).** ◎ → *Web Search…*, choose Background Chromium for key-free search or configure a keyed provider.
5. **Fans (optional).** ◎ → Fans → *Install Fan Control Helper…*

The API key is stored in the app's own preferences on your Mac and is sent only to the provider you chose. The search key goes only to the search provider you chose.

## Finding and installing apps

Describe what you need ("an app to record my screen with my face in the corner"). JARVIS searches Homebrew casks and formulae, GitHub releases, the Mac App Store and the web, ranks everything by popularity (Homebrew 30-day installs, GitHub stars, App Store rating counts), and offers the big, established apps first. Smaller or less-proven projects are only brought up if you turn those down. Pick one. Before anything is installed he downloads the real artifact and vets it: code signature, Apple notarization and Gatekeeper verdict, architecture and minimum macOS, and ClamAV if installed. Trusted downloads (App Store, or Developer-ID-signed and Apple-notarized apps from established repos) install without further questions. Only when something is off, such as an unsigned or un-notarized app or a tiny or archived repo, does he suggest an antivirus look-up: add a free VirusTotal key (◎ → VirusTotal Key…) and he checks the file's hash against 70 engines (the file is never uploaded), or proceed at your own risk. With a key set, every download is looked up silently. PASS installs after you confirm in the HUD; WARN means signed but not notarized and is your call; FAIL is refused. Then he reads the README or App Store page and walks you through first launch, permissions, setup, main features, shortcuts and how to uninstall. Installs that need an admin password (.pkg) are opened for you to click through.

## Troubleshooting

Ask JARVIS why the Mac is lagging, hot, frozen, why an app won't open or keeps crashing, why Wi-Fi drops… He takes a one-second health snapshot (load, memory pressure, swap, thermal throttling, runaway processes, Spotlight / Time Machine / photo analysis activity, disk, crash reports, stuck processes, login items, network, power), inspects a named app in depth (architecture vs your Mac, minimum macOS, quarantine, code signature, Gatekeeper verdict, crash reports, unified-log errors), reads the system log, and searches the web for the error when the local evidence isn't enough. Then he explains the cause plainly and fixes it himself when the fix is safe: quitting or restarting a runaway process, relaunching Finder/Dock, restarting user services, removing a quarantine flag, resetting caches or a preference file, flushing DNS, reindexing Spotlight. Fixes that change the system still go through the HUD confirm. Anything needing admin rights or a restart, he tells you how to do.

## Languages

JARVIS answers in whatever language you use (Chinese gets 先生 and the same dry manner). For the wake word and the 24/7 transcript, pick the languages to listen in under ◎ → Wake Word → Languages. Each language runs its own on-device recognizer on the same microphone stream, with its own wake word: "Jarvis", 「贾维斯」, 「ジャービス」, 「자비스」, «джарвис»… Only the most confident transcript is logged. Languages marked *(server)* are not downloaded for on-device use on your Mac; add them under System Settings → Keyboard → Dictation → Languages to keep everything offline. The default is English plus your system languages that are available on-device.

## Disk clean-up

Say "clean up my drive" (or use ◎ → Clean Up Disk…). JARVIS scans first (about 20 s) and explains the drive in three groups with sizes:

- **Safe to clean**: Trash, logs, crash reports, Mail attachment previews, installers in Downloads older than 30 days (those go to the Trash, not straight to deletion).
- **Can clean, but something gets slower afterwards**: app and browser caches, Xcode DerivedData and device support, simulator caches, Homebrew / npm / pip / Gradle / Cargo / Go caches, Docker leftovers, Spotify cache, Quick Look thumbnails. Each item says what rebuilds.
- **Never cleaned**: Documents, Desktop, Pictures, Music, Movies, iCloud Drive, Mail, Messages, device backups, Application Support, Applications, the system. Shown only so you understand where the space went.

Cleaning goes through a single tool that only accepts items from the first two groups, refuses the third, and always asks you to confirm in the HUD (Return / Esc) with the total it will free.

## Windows version

The same JARVIS as a tray app for Windows 10/11, in [`windows/`](windows/). **Alt+Space** opens him (Win+J if Alt+Space is taken), Ctrl+Alt+Space shows the telemetry overlay. Same providers (Groq, Gemini, OpenAI, Anthropic, Aliyun 百炼, OpenRouter, Ollama…), same memory, same tools translated to Windows: PowerShell instead of zsh/AppleScript, winget + Microsoft Store + GitHub for app shopping with Authenticode + Microsoft Defender + VirusTotal vetting, Event Log / startup apps / disk health for troubleshooting, a Windows three-tier disk clean-up, a malware sweep with quarantine, automatic vetting of new downloads, and the wake word through Windows' offline speech recognition (any language whose speech pack is installed).

**Install:** download `JarvisHUD-win-x64.zip` (or `-arm64`) from Releases, unzip, run `JarvisHUD.exe` (SmartScreen: *More info → Run anyway*, the exe is unsigned), then right-click the ◎ tray icon → AI Provider…. Details in [windows/README.md](windows/README.md).

## Android version

The same JARVIS for your phone, in [`android/`](android/). It registers as the phone's **default digital assistant**, the same hook 小爱同学 (XiaoAI) or Google Assistant use, so long-press home / the power-button gesture summons the cyan ring and panel instead.

- Same persona, same providers (Groq, Gemini, OpenAI, Anthropic, any OpenAI-compatible URL), same web search keys.
- Agent tools on Android: open apps, open URLs, alarms, timers, reminders for deadlines, clipboard, telemetry (battery, memory, storage, network), plus remember / forget / recall.
- Speech is fully **offline** with a bundled Vosk English model, so it works on Xiaomi phones without Google services. Nothing but the question text leaves the phone.
- Wake word "Jarvis" runs as a foreground service (Automatic while charging / Always on / Off) and logs everything heard, for 14 days, to the app's private storage, like the Mac version.

**Install:** download `JarvisHUD-android.apk` from Releases, install it, open JARVIS, grant microphone + notifications, set your AI key, then tap *Open assistant settings* and choose JARVIS as the digital assistant app. On Xiaomi / HyperOS also allow **"Display pop-up windows while running in the background"** for JARVIS under App info → Other permissions, otherwise the system blocks the HUD from appearing over other apps.

**Xiaomi power button:** HyperOS wires "long press power" straight to 小爱's own package, ignoring the assistant setting. In JARVIS tap **Take over power button (Xiaomi)** (it asks for *Modify system settings* once); it switches the shortcut to the one value that goes through the system assistant, so holding power summons JARVIS. The same change by hand: Settings → Additional settings → Button shortcuts → Long press power → Google Assistant. Updating the APK on HyperOS can reset the microphone and pop-up permissions, so re-check them after an update.

Build from source: `cd android && ./gradlew assembleDebug` (Gradle 8.9, AGP 8.7.3, JDK 17).

## Compatibility

Built and tested on an M4 Max MacBook Pro running macOS 27. It should work on any Apple Silicon Mac, but SMC temperature key names differ between chips. If some sensors are missing or look wrong on your machine, adjust the `tempKeys` list in `Sources/Stats.swift`.

## Project layout

```
Sources/main.swift      app, hotkeys, chat HUD, multi-provider AI client, agent tool loop, JARVIS persona, fan-control bridge
Sources/Voice.swift     always-on wake word (on-device speech recognition, AC-power auto mode)
Sources/Memory.swift    persistent heard-log and remembered notes
Sources/Overlay.swift   edge telemetry overlay and full-screen handling
Sources/Stats.swift     SMC reader/writer, CPU/memory/disk/network/battery metrics
Helper/main.swift       jarvisfan setuid helper
build.sh                compile and sign the .app
make-dmg.sh             build and package the .dmg
```

## Credits

Visual style inspired by the J.A.R.V.I.S. interfaces in Marvel's Iron Man films. Not affiliated with Marvel, Apple, Google, Groq, OpenAI or Anthropic.
