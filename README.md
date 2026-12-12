# LlanoFanSync for the ROG Strix SCAR 16 (2023)

A small, native Windows tray app that makes a **llano V12 Ultra** laptop cooling pad follow the fans of an
**ASUS ROG Strix SCAR 16 (2023, G634JZ)**: whichever of the laptop's three fans (CPU, GPU, system) is working
hardest sets the pad's speed, through curves you draw yourself.

The pad's own "AI" mode only looks at CPU temperature, so it lags behind the laptop and ignores the GPU.
This app watches the real fan speeds instead, the same values Armoury Crate shows.

![Main window](docs/main-window.png)

## Features

- **Pad follows the laptop fans.** One curve per laptop fan (GPU, CPU, system): laptop fan % → pad %.
  The highest of the three wins. Click to add a point, drag to move, right-click to remove; changes apply instantly.
- **Respects the pad's wheel.** Turn the speed wheel on the pad and the **Sync pad with the laptop fans** switch
  turns itself off, so the pad stays where you put it. Tick the switch again (or press *Turn sync back on*) to hand
  the pad back to the curves. The switch's state is remembered across restarts.
- **Live monitor:** fan rpm and %, CPU / GPU / system temperatures, CPU P-core and E-core clocks and usage,
  GPU clock, usage, power and memory (VRAM used, and its temperature where the driver reports it),
  CPU package / cores / iGPU power, memory used and committed, per-disk temperature,
  active time and read / write MB/s, FPS of the game in front, and the pad's speed, rpm and estimated noise.
- **History chart:** tick any combination of sensors. Each unit (%, rpm, °C, W, MHz, GB, MB/s, fps, dB) gets its own
  band on one shared time axis, so you can line up a power spike with the temperature and fan change it caused.
  Hover to read every value at that moment. 1 minute to 1 hour.
- **VRAM by app:** a window listing every app's dedicated memory on the GeForce (not the Intel iGPU), biggest first,
  with an **End** button per app (confirms first; asks for admin approval via UAC only if that app runs elevated;
  Windows-critical processes are refused). Its counters are read only while the window is open.
- **Use Intel switch (per app):** sets Windows' per-app graphics preference to Power saving (Intel) *and* NVIDIA's
  per-program profile values ("Enable application for Optimus" and "Optimus flags", the ones NVIDIA Control Panel's
  Preferred graphics processor uses) to Integrated, through NVIDIA's own NvAPI driver-settings interface.
  - How every value was before is recorded first. Switching off puts back exactly that: NVIDIA's own values via NVIDIA's
    reset-to-default call, your own values as they were, values that weren't there are removed again. Then it re-reads
    everything, compares it with a snapshot of the whole profile, and shows and logs anything that differs.
  - A program is never moved out of the NVIDIA profile it is in (NVIDIA's built-in entries can't be put back exactly).
    When that profile covers other programs too, it names them and asks first (Windows only / both / nothing).
    A profile of its own (`LlanoFanSync - <exe>`) is created only for programs NVIDIA has no entry for, and deleted again.
  - Several switched apps can share one profile: it goes back only when the last of them is switched off.
  - The **(i)** next to each switch shows exactly what was changed (or would be) and what switching it the other way does.
  - Admin approval (UAC) is asked only if NVIDIA's driver refuses the change without it.
- **Bigger windows:** the corner icon on each curve and on the chart opens it in its own resizable window.
- **Overlay:** always-on-top readout over games. Numbers, a chart, or both; its own sensor list and time range;
  background on/off, colour and opacity; text colour, size and outline; overall opacity; 9 anchor positions or drag it
  anywhere; lock it in place to make it click-through.
  - **Update every 0.25 s – 5 s**, independent of the main sampling. Between full samples it reads only the overlay's own
    sensors (GPU ones at most once a second), adds nothing to the history and doesn't touch the pad sync; it hands
    Windows a new frame only when its pixels actually changed.
  - **Stays above borderless games** that make themselves always-on-top while in front (e.g. a game plus a full-screen
    backdrop): when the app in front fills the screen and covers the overlay, the overlay is put back on top (checked on
    each update and right after an app comes to the front; never above Windows' shell or screenshot tools).
- **Light / dark / follow Windows** theme. Every window resizes and scrolls when smaller than its content.
- **Starts with Windows** (optional) straight into the tray, through a shortcut in your Startup folder, so it shows up in
  Task Manager › Startup apps right away with its own icon, name and publisher (and can be disabled there).
- **Startup apps window:** everything Windows starts at sign-in or boot: the Run / RunOnce keys (per-user, machine
  64- and 32-bit, policies), both Startup folders, Store apps' startup tasks, scheduled tasks that run at logon or boot,
  automatic services and Winlogon. Status is exactly what Task Manager shows (the same `Explorer\StartupApproved`
  data), and each entry says whether Task Manager lists it at all.
  Every entry (except Winlogon) has an on / off switch, and **switching something off saves how it was first**, so
  switching it back restores exactly that:

  | Entry | Off does | Back on restores |
  |-------|----------|------------------|
  | Run key / Startup folder | the `StartupApproved` flag Task Manager uses | the original flag (or none) |
  | RunOnce / policy Run keys (no flag exists) | removes the registry value, kept in the backup | the exact value |
  | Store app startup task | state "disabled by you" | the original state |
  | Scheduled task | disables it | enabled |
  | Service | start type Manual | Automatic or Automatic (delayed), as it was |

  Backups live in `LlanoFanSync.ini` (`[startup_backup]`). Changes that need admin rights ask for approval (UAC) at the
  moment you make them: an elevated copy of the exe applies that one change and exits (`LlanoFanSync.exe /startup-set …`);
  the app itself never runs elevated.
- **Close to zero cost:** about 0.005 % of the CPU and ~3 MB of RAM in the tray (measured on an i9-13980HX).

![History window](docs/history-window.png)

![Overlay settings](docs/overlay-settings.png)

## Requirements

- **Laptop:** ASUS ROG Strix SCAR 16 (2023), G634JZ. Other ASUS laptops with the ATKACPI driver will probably read
  their fans the same way, but the fans' 100 % rpm values are set for the G634JZ (see *Adapting to another laptop*).
- **Pad:** llano V12 Ultra (USB HID `374A:B101`, HOLTEK).
- **Windows 10 or 11, x64.** No admin rights needed.
- Quit llano's own **Myth.Cool** app, otherwise both fight over the pad.

## Build

You need **Visual Studio 2019 or newer** (any edition, or the free *Build Tools for Visual Studio*) with the
**Desktop development with C++** workload. Nothing else: no CMake, no packages, one source file.

```bat
git clone https://github.com/sijav/LlanoFanSyncWithStrixScar16_2023.git
cd LlanoFanSyncWithStrixScar16_2023
build.bat
```

The result is `build\LlanoFanSync.exe` (a single self-contained exe, the C runtime is linked in).

Building by hand from a *x64 Native Tools Command Prompt*:

```bat
rc /nologo /fo LlanoFanSync.res src\LlanoFanSync.rc
cl /nologo /std:c++17 /O2 /MT /EHsc /W3 /DUNICODE /D_UNICODE /utf-8 src\LlanoFanSync.cpp LlanoFanSync.res ^
   /Fe:LlanoFanSync.exe /link /SUBSYSTEM:WINDOWS /OPT:REF /MANIFEST:EMBED
```

`src\LlanoFanSync.rc` embeds the icon (`assets\LlanoFanSync.ico`) and the version info Task Manager displays.
The icon is drawn by `tools\make-icon.ps1` (every size rendered natively, 16 to 256 px):

```bat
powershell -ExecutionPolicy Bypass -File tools\make-icon.ps1
```

<img src="assets/icon-256.png" width="96" alt="Icon">

## Repository layout

| Path | What |
|------|------|
| `src/LlanoFanSync.cpp` | the whole app (one file) |
| `src/LlanoFanSync.rc` | icon + version info |
| `assets/` | `LlanoFanSync.ico`, `icon-256.png` |
| `tools/make-icon.ps1` | regenerates the icon |
| `build.bat` | finds Visual Studio and builds `build\LlanoFanSync.exe` |
| `docs/` | screenshots |

## Install and run

1. Copy `LlanoFanSync.exe` to a folder of your choice, for example `D:\Apps\LlanoFanSync`.
   Start it yourself (Explorer, a shortcut): if it's started from inside a packaged (MSIX) app's process, Windows
   redirects its AppData / Startup-folder writes into that app's private container.
2. Run it. The window opens and a tray icon showing the pad's speed appears.
3. Tick **Start with Windows** to start it at login, minimised to the tray (`/background`). This puts a
   "Llano Fan Sync" shortcut in your Startup folder, so it appears in Task Manager › Startup apps immediately.
   (Older versions used the `HKCU\…\Run` key; they're moved over automatically. Windows only lists Run-key entries in
   Task Manager after the next sign-in, Startup-folder shortcuts straight away.)
4. Optionally make a desktop shortcut to the exe.

Closing the window hides it to the tray; use the tray menu's **Exit** to quit. Starting the exe again while it runs
just opens the existing window.

Settings are saved in `LlanoFanSync.ini` next to the exe (created on first run). Everything can be changed in the
window; manual edits to the ini are picked up within a few seconds. A small `LlanoFanSync.log` records starts, the pad
connecting / disconnecting and wheel take-overs.

## How it works

### Laptop fans

The ASUS `ATKACPI` driver (the one Armoury Crate and G-Helper use) answers the ACPI `DSTS` method through
`DeviceIoControl(\\.\ATKACPI, 0x0022240C)`, without admin rights:

| Device id    | Value                                |
|--------------|--------------------------------------|
| `0x00110013` | CPU fan: `(value - 0x10000) * 100` rpm |
| `0x00110014` | GPU fan                              |
| `0x00110031` | system (middle) fan                  |
| `0x00120094` | CPU temperature, low 16 bits = °C    |

Fan % = rpm / the fan's maximum. On the G634JZ: **CPU 6800, GPU 6600, system 7300 rpm** (`kCpuMaxRpm`,
`kGpuMaxRpm`, `kSysMaxRpm` in the source).

### llano V12 Ultra

The pad is a HID device (`VID 374A`, `PID B101`) controlled with one 8-byte feature report (report id 0):

```
[ mode, fan_speed %, on_off, light_on_off<<7 | light_mode, light_color_mode, light_speed, light_power, ~sum(bytes 0..6) ]
```

- Writing `mode = 1` puts the pad under software control at `fan_speed %`. The other bytes are kept as read,
  so on/off and lighting are untouched.
- Reading back, `mode` is `0x80` under software control and `0x88` when the pad's own **speed wheel** is in control;
  `fan_speed` is always the pad's real current speed.
- The pad's rpm, as its own display shows it: 1 % = 300, 4 % = 400, then `300 + 25 × %` (100 % = 2800 rpm).
- Noise (dB) is estimated from rpm using published review measurements (room noise subtracted).

The protocol was worked out from llano's own software (Myth.Cool / `GPP_USB_Center.exe`) and by watching the pad.

### Other sensors

| Sensor                                   | Source                                                   | When it is read |
|------------------------------------------|----------------------------------------------------------|-----------------|
| CPU P/E clocks and usage                 | PDH `Processor Information`, split by CPU-set efficiency class | always |
| CPU package / cores / iGPU power         | PDH `Energy Meter` (Intel RAPL)                          | always |
| System temperature                       | PDH `Thermal Zone Information`                            | always |
| Memory used / committed                  | `GlobalMemoryStatusEx`                                   | always |
| Disk active time, read / write MB/s      | PDH `PhysicalDisk`                                       | always |
| GPU temperature, clocks, usage, power    | NVML (`nvml.dll` from the NVIDIA driver)                 | only while shown* |
| SSD temperature                          | `IOCTL_STORAGE_QUERY_PROPERTY`, `StorageDeviceTemperatureProperty` | only while shown* |
| FPS                                      | real-time ETW session: DXGI / D3D9 *Present* events      | only while shown* |

The "always" group costs well under a millisecond or two per read and has no side effects, so its history is always
complete. The other three do have side effects, so they're read only while a window, chart or overlay shows them
(\*or with **Also record GPU, SSD temps and FPS in the background** turned on):

- polling NVML every couple of seconds can keep the dGPU from going to sleep (battery);
- the SSD temperature is a command to the drive;
- FPS counting runs inside the game.

NVML is never called while the dGPU is asleep (D3), so the app never wakes it.

FPS needs either admin rights or membership of the Windows group **Performance Log Users** (to start an ETW
session). It follows the app in front; if that app isn't drawing frames, the busiest one that is.

- **FPS** from each frame event's own timestamp. Events are delivered every 200 ms (millisecond flush timer).
  - **Frames shown** (default): every frame handed to the screen (*Present* calls), generated ones included, e.g. the
    "(56)" in a game's "28 (56)".
  - **Rendered frames**: games that send NVIDIA's PC Latency markers (Reflex / DLSS Frame Generation; provider
    `PCLStatsTraceLoggingProvider`) report the start of every rendered frame, so this matches the game's own counter
    with frame generation on (the "28"). Games without the markers count frames shown.
  - **FPS shown** (optional sensor) always counts frames shown.
- **1% low** = the average frame rate of the slowest 1% of frames in the newest 10 s.
- **Overlay settings** set each separately: what FPS counts and what the 1% low counts (frames shown, the default, or
  rendered frames), how often FPS updates (0.25–5 s; it's averaged over that time), how often the 1% low updates
  (1–10 s), and how often all other sensors update.
- Cost inside the game: one tiny event per frame (Present), plus ~14 markers per frame from NVIDIA's own
  latency-stats code in games that have it — microseconds per frame.

## Adapting to another laptop

- Fan maximums: change `kCpuMaxRpm`, `kGpuMaxRpm`, `kSysMaxRpm` near the top of `src/LlanoFanSync.cpp`.
- Fan device ids: the three `g_atk.Rpm(0x0011….)` calls in `Tick()`. A laptop without a third fan reports 0 for it.
- Default curves: `kGpuDefault`, `kCpuDefault`, `kSysDefault`.

## Limitations

- **No memory (DIMM) temperature.** DDR5 modules have a sensor on their SPD hub, but it sits on the SMBus, which
  only a kernel driver can reach; this app has none.
- The pad doesn't report rpm, only its speed %, so rpm and noise are derived from %.
- Not affiliated with, or endorsed by, ASUS or llano. It talks to your hardware the same way their own software does,
  but use it at your own risk.

## License

[MIT](LICENSE)
