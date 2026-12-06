# Microsoft Works 2.0 for MS-DOS (Russian Edition) — Setup Utility

![Platform](https://shields.io)
![Language](https://shields.io)
![Encoding](https://shields.io)
![Media](https://shields.io)
![Author](https://shields.io)

A custom text-mode installer (`SETUP.BAS`) written in **Microsoft QuickBASIC 4.5** by **A. Lisitskikh** (`А. Лисицких`) for deploying a 3-floppy (1.44 MB) distribution of the Russian localization of **Microsoft Works 2.0 for MS-DOS**.

---

## ✨ Features

* **Classic 1990s Blue TUI Interface:**
  * Full-screen blue background with double-line CP866 box borders, drop shadows on modal dialogs, and a full-width bottom shortcut bar.
  * Interactive menu supporting both arrow keys (`↑`/`↓`) and number hotkeys (`1`–`3`), plus `C` to customize the target directory (defaults to `C:\WORKS`).
* **Three Installation Modes:**
  * **[1] Full Installation (3 Disks):** Core binaries, Help system, dictionaries, printer drivers/fonts, and *Learning Works* interactive tutorial.
  * **[2] Standard Installation (2 Disks):** Core binaries, Help system, dictionaries, and printer drivers/fonts.
  * **[3] Minimal Installation (1 Disk):** Core binaries and Help system only.
* **Floppy Verification & Integrity Check (`VerifyDisk`):**
  * Detects volume marker files (`DISK1.ID`, `DISK2.ID`, `DISK3.ID`) and displays a red alert dialog when a disk swap is required.
  * Performs a pre-copy integrity check on key files for each disk (verifying non-zero size and reading the first and last 512-byte blocks directly from drive `A:`).
* **System Configuration & Automatic Cleanup:**
  * Optionally appends the installation directory to `PATH` in `C:\AUTOEXEC.BAT` and adds `FILES=20` and `BUFFERS=15` to `C:\CONFIG.SYS` (creating `.BAK` backups beforehand).
  * Automatically removes installer binaries (`SETUP.*`) and disk ID markers (`DISK*.ID`) from the destination folder after copying.

---

## 💾 Floppy Disk Layout (1.44 MB)

| Disk | Volume Marker | Contents |
| :--- | :--- | :--- |
| **Disk 1** | `DISK1.ID` | `SETUP.EXE`, core binaries (`WORKS.EXE`, `WPS.EXE`, `RWORKS.COM`), overlays (`WORKS.OVL`, `HELP.OVL`, `SPELL.OVL`, `THESAUR.OVL`), `WORKS.HLP`, `SCREEN.VID`, `INTL.RSC`, `COMM.SCD`, and sample/template files (`COUNTRY.WPS`, `FINANCE.WKS`, etc.). |
| **Disk 2** | `DISK2.ID` | Dictionaries and indexes (`MAIN.DIC`, `THESAUR.LEX`, `SPELLHLP.ID`, `THESAUR.ID`), printer drivers (`TTY.PRD`, `EPSONFX.PRD`, `HPDJ.PRD`, etc.), and screen/printer fonts (`*.RFT`, `*.SFT`). |
| **Disk 3** | `DISK3.ID` | Interactive tutorial (`LEARN.EXE`, `LEARNONE.ID`, `LEARNTWO.ID`, `LEARNTHR.ID`, `WORKSONE.*`, `WORKSTWO.*`, `WORKSTHR.*`). |

---

## 🛠️ Building from Source

1. Ensure `SETUP.BAS` is saved in **OEM 866 (CP866)** encoding with **CRLF** line endings.
2. Compile into a standalone executable using **Microsoft QuickBASIC 4.5** (`/o` standalone, `/e` `ON ERROR` support, `/x` `RESUME NEXT` support):
   ```bat
   bc /o /e /x setup.bas
   link setup.obj
   ```
3. Copy the compiled `SETUP.EXE` onto **Disk 1** alongside `DISK1.ID`.

---

## 🚀 Usage

Boot into MS-DOS (or an emulator such as **DOSBox**, **PCem**, or **86Box** with CP866 Cyrillic support enabled), insert **Disk 1** into drive `A:`, and run:

```bat
A:\>SETUP
```

Once installation completes, launch the Russian edition from the target directory by running `RWORKS`.

