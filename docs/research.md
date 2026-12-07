# Research — Nelex Windows (December 2026)

Sources checked 2026-12-07. All figures below come from the cited sources;
nothing here is invented. Where a number is a single test (not a guarantee),
it is labelled as such.

## 1. Base version: Windows 11 26H2

- **Windows 11 version 26H2** (the "Windows 11 2026 Update") reached general
  availability on **29 September 2026**, build **26300**.
- It is delivered as an **enablement package** on the same servicing branch as
  24H2/25H2 (platform "Germanium") — no core platform change vs 25H2, so app
  compatibility is identical.
- Support: Home/Pro until **10 October 2028** (24 months); Enterprise/Education
  until 9 October 2029.
- **24H2 Home/Pro support ended 13 October 2026** — do not build on 24H2.
- 25H2 is supported until 12 October 2027, but 26H2 is the current base.
- Official ISO: Microsoft's download page
  (https://www.microsoft.com/software-download/windows11), ~7 GB (x64, pt-BR
  ~6.9 GB). 26H1 (Snapdragon X2 / NVIDIA RTX Spark only, platform "Bromine")
  cannot upgrade to 26H2 — not relevant for a normal x64 PC.
- Sources: Windows Central 26H2 FAQ / GA article; NotebookCheck (26H2 auto
  rollout, support dates); gHacks; SysOpsInsiders.

## 2. What debloat actually saves (honest numbers)

Microsoft's official minimum for Windows 11: **4 GB RAM**, ~20 GB disk for a
standard install (TechSpot roundup).

Published, sourced results:

| Build / test | Disk | RAM | Source |
|---|---|---|---|
| Stock Windows 11 | ≥ 20 GB installed | 4 GB minimum (official) | Microsoft / TechSpot |
| Tiny11 (NTDEV) | **< 9 GB** installed, runs with **2 GB RAM** | 2 GB usable | TechSpot, "Stop the Slop" |
| Tiny11 Builder custom ISO test | ISO **5.5 GB** (from 8.9 GB original) | **~1 GB more free RAM** than a previously debloated install | Geeky Gadgets (Sid The Geek test) |
| Tiny11 Automated, Core-Gaming on 26H2 | **~7 GB** install footprint | **~1.8 GB RAM near-idle** (i5-4570 / 8 GB) | Sensei002/tiny11-automated README |
| Pico11 experiment (NTDEV) | ISO **~700 MB** | ~883 MB used in VM | Tom's Hardware via LavX News |
| Windows 11 26H2 on 128 MB RAM (NTDEV) | boots, desktop + Notepad | 128 MB | Tom's Hardware via LavX News — **boundary test, "painfully slow", not usable** |

**What this means for Nelex Windows (realistic expectation, Safe tier):**
- ISO ~5.5–6.5 GB (from ~7 GB), installed footprint ~10–14 GB (from ~20 GB),
  idle RAM ~2–2.5 GB (from ~3–4 GB on stock).
- These are **targets to measure**, not promises — the verification script
  (`scripts/Test-Nelex.ps1`) records the real numbers on Josué's PC.
- The extreme numbers (128 MB, 700 MB ISO) are lab stunts that remove so much
  the system is barely usable; they are **not** the goal here. The goal is a
  daily-driver Windows that still runs everything.

## 3. What is safe to remove vs what breaks things

**Safe (keeps updates + security + Store):** inbox apps (TikTok, Clipchamp,
Solitaire, weather/news widgets apps), telemetry/diagnostic data settings,
Start suggestions, ads, consumer features. AtlasOS and Win11Debloat use this
approach for their safe presets.

**Risky (breaks real functionality):**
- Removing **Windows Update** → no security patches. Tiny11 Core keeps the
  update stack intact (paused, not removed) for this reason.
- Removing **Microsoft Defender / VBS / Memory Integrity** → no antivirus;
  AtlasOS offers it as an *opt-in toggle*, off by default in sane configs.
- Removing **Microsoft Store** → cannot reinstall inbox apps or get app updates.
- Removing **Edge** → some Windows features (Widgets, web search) depend on
  its WebView2 runtime; removing the browser is fine, removing WebView2 is not.
- Aggressive service removal → broken printing, Bluetooth, search indexing,
  Windows Hello, etc.

Nelex Windows therefore defaults to **Safe**, keeps Defender + Update + Store,
and gates Aggressive behind a typed confirmation.

## 4. Windows Subsystem for Android (WSA) — status

- Microsoft **announced deprecation 5 Mar 2024**; WSA + Amazon Appstore were
  **removed from the Microsoft Store on 5 Mar 2025** (end of support).
- Microsoft's WSA GitHub repo was **archived 20 May 2025**.
- A PC that already had WSA may still launch old apps, but: no security fixes,
  no new installs, no Appstore, no support. Treat any surviving copy as frozen.
- **No official reinstall path exists for a new/clean Windows install.**
- Community repacks exist (e.g. MustardChef WSABuilds on GitHub, Android 13
  base, hotfix Sep 2026). Reported problems: Google-apps builds crashing on
  Windows 11 since June 2025. Unofficial, unaudited, no security updates.
- Sources: Microsoft Learn (WSA notice), blog.rottenwifi.com, codersera.com,
  mefmobile.org, androidhire.com (Nov 2026), memstechtips.com (Nov 2026).

## 5. What replaces WSA in 2026 (verified working routes)

| Route | Runs APKs? | Best for | Cost |
|---|---|---|---|
| **BlueStacks 5** | Yes (drag APK / `adb install`) | Everyday apps + games, full Play Store | Free (ads / optional paid) |
| **Google Play Games for PC** | No (Play catalog only) | Android games, official Google client | Free; needs 4 cores, 8 GB RAM, SSD, virtualization |
| **Android Studio emulator** | Yes (drag APK) | Developers / testing, latest Android | Free |
| **LDPlayer / MuMuPlayer** | Yes | Games, low-end PCs (LDPlayer 9: 2 GB min) | Free |
| **Phone Link** | No (mirrors phone) | Apps tied to your phone | Free |
| **BlissOS in a VM** | Yes (full Android OS) | Tinkerers; public images paused | Free, open source |
| **WSABuilds (community)** | Yes | Legacy WSA feel; **unsupported, frozen Android 13** | Free; use at own risk |

**Conclusion for Nelex Windows:** there is no way in 2026 to make "any APK runs
natively inside Windows" as a built-in OS feature. The honest design is:
BlueStacks 5 as the default Android runtime, pre-configured by the installer,
with a right-click "Install APK" shell integration — so from the user's point of
view, double-clicking an APK installs and runs it. It is an emulator running
*inside* Windows (not a separate Android OS), which is the closest achievable
thing to what Josué asked for, and the README/docs say so plainly.

## 6. Tools this kit is modelled on (not bundled)

- **Tiny11 Builder (NTDEV)** — offline ISO customizer (PowerShell + DISM).
  Three modes: Tiny11 / Tiny11 Core / Custom. This kit follows the same
  approach, with safer defaults.
- **AtlasOS** — playbook applied over a fresh install; gaming/privacy focus;
  warns against applying over an existing install.
- **Win11Debloat (Raphire)** — in-place PowerShell debloater (last updated
  Sep 2024 per TechSpot).
- **Chris Titus Tech WinUtil** — PowerShell-driven tweaks/installs.
- None of these tools are copied or bundled here; the scripts in this repo are
  original, written for this project, and only call Microsoft's own tools
  (DISM, PowerShell, winget) plus the official installers of the chosen
  Android runtime.
