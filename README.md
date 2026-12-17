# TGXDown 3.3.4

**Telegram desktop download manager** built with Python, Pyrofork/MTProto, aiohttp and a local web interface. TGXDown combines a queued downloader, Telegram chat and media browser, automatic chat monitor, statistics, download history and selected account-cleanup tools in one desktop panel.

> **Release status:** this repository documents the TGXDown 3.3.4 source package. The Windows executable is not prebuilt. The included audit does not claim live Telegram, Gemini or Windows-build validation.

## Features

### Download manager
- Accepts Telegram message links and message ranges, with an internal maximum of 100 messages per range.
- Queues downloads and exposes active, queued, paused, completed, skipped and failed states.
- Supports pausing, resuming, cancelling and batch management.
- Keeps partial files and checkpoints to resume interrupted downloads.
- Checks received block sizes and continuity before marking a file complete.
- Includes a TURBO mode that splits a download into parallel stream ranges.
- Handles Telegram FloodWait separately from transient network failures.
- Provides concurrency, speed-limit and low-resource settings.
- Offers duplicate handling, file renaming, subfolder organization, archive extraction options and configurable post-queue actions.

Download speed is not guaranteed. It depends on Telegram, the account's limits, the network, the file and local hardware.

### Telegram explorer
- Loads the account's chats and supports searching and filtering channels, groups, chats and Saved Messages.
- Browses chat content with media filters for video, documents, APKs, audio and images.
- Searches messages and lets users select items to add to the download queue.
- Shows available media details and previews when supported by Telegram and the file type.

### Automatic monitor
Users can select chats to monitor and define file-extension and minimum-size filters. Matching new content can be added to the download queue automatically.

### Statistics, history and logs
- Live transfer speed, peak and average speed, ping and disk usage.
- Daily and weekly summaries, total downloaded volume, completed files, file-type distribution and most active chats.
- Searchable history with status, type and chat filters.
- Download-data export/import and history export options exposed by the interface.
- Event and error logs for troubleshooting.

### Account cleanup
The Cleanup section scans chats and Saved Messages for entries Telegram reports as restricted, blocked or inaccessible. An optional deep scan checks some chats that cannot be classified from the initial information alone.

Scanning is separate from applying changes. Users must select entries and confirm before running supported actions. Depending on the entry, actions can include leaving a channel or group, removing a chat, or deleting Saved Messages content.

**Use caution:** leaving chats and deleting messages can be irreversible. Review scan results and selections before confirming. An inaccessible chat is not necessarily blocked; it may be private or the account may no longer be a member.

### Optional AI assistant (beta)
The AI tab integrates Google Gemini using an API key supplied by the user. The backend constrains available operations. It supports general conversation, searching recent chat history for audio clues by artist, and preparing audio copies from a selected chat to an eligible group in the account.

Audio copying presents a preview and requires confirmation; original messages are not deleted. The assistant does not have unrestricted access to Telegram. The included version references the model identifiers gemini-4-hydrogen and gemini-4-neon with fallback identifiers. Their availability must be verified against Google's API; the included audit did not test a live Gemini request.

### Interface and access
- Glass, AMOLED, Midnight and Light themes.
- Configurable accent colors and Spanish/English interface.
- Desktop window through pywebview, with a browser mode available using the --browser argument.
- Includes a web app manifest and service worker for PWA installation. It is not an offline application: the local process must be running and Telegram must be reachable.
- LAN access is disabled by default. When enabled, external requests require a token.

## Architecture

| Layer | Technology | Responsibility |
|---|---|---|
| Application/backend | Python 3.10+ | Queue, downloads, sessions, persistence, automation and application rules |
| Telegram client | Pyrofork 2.3.69 | MTProto connection to a personal Telegram account |
| Crypto acceleration | TgCrypto-pyrofork 1.2.8 | Cryptographic operations used by Pyrofork |
| Local web server/API | aiohttp | Serves the interface and handles local /api/... routes |
| Frontend | HTML, CSS and JavaScript | Download panel, explorer, monitor, statistics and settings |
| Desktop shell | pywebview | Native desktop window for the local panel |
| Persistence | SQLite and JSON | Queue, history, statistics and local configuration |
| Windows packaging | PyInstaller | Builds TGXDown.exe from TGXDown.spec |

The backend uses Pyrofork stream_media() with blocks up to 1 MiB. TURBO mode uses multiple streams over block ranges and checks the received blocks and continuous prefix before finalizing a file.

## Requirements

- Python 3.10 or later.
- A personal Telegram account.
- Telegram API ID and API HASH from my.telegram.org.
- Internet access for authentication and Telegram communication.
- Windows PowerShell or CMD for the first run and Windows executable build.
- pywebview for the native desktop window; browser mode is available as an alternative.
- 7-Zip may be required for some archive extraction operations.

### Python dependencies

The package pins these principal dependencies in requirements.txt:

- pyrofork==2.3.69
- TgCrypto-pyrofork==1.2.8
- aiohttp==3.14.5
- PySocks>=1.7.1
- pywebview>=5.4

TgCrypto-pyrofork is required by this edition at startup; the application stops if the accelerator is not detected.

## Installation

From the project directory on Windows:

    py -3.10 -m venv .venv
    .venv\Scripts\activate
    python -m pip install --upgrade pip
    python -m pip install -r requirements.txt
    python tgxdown.py

On first startup, TGXDown requests:
1. Telegram API ID and API HASH from my.telegram.org.
2. Phone number with international prefix.
3. Login code sent by Telegram.
4. Two-step verification password, if enabled.

TGXDown checks the Telegram connection and authorization before starting the local server and opening the interface. If authentication fails, the panel does not start.

To open the panel in a browser instead of pywebview:

    python tgxdown.py --browser

Keep the terminal available during the first startup because authentication details and the login code are requested there.

## Build the Windows executable

Run the included batch file:

    buildear_exe.bat

The script installs dependencies and PyInstaller, then creates TGXDown exe\TGXDown.exe. The build configuration keeps the console available during initial authentication. The executable still requires an Internet connection to communicate with Telegram.

The source package does not include a prebuilt EXE. Build it on Windows with Python 3.10 or later.

## Local data and security

Configuration and user data are stored outside the source directory:

- Windows: %APPDATA%\TGXDown\
- Other systems: ~/.tgxdown/

This directory can contain config.json, history.json, tgxdown.db and Pyrofork session files in pyrofork_sessions/. The configuration may include Telegram API ID/API HASH, a Gemini API key and proxy credentials. Session files can preserve Telegram authorization.

**Never commit or share** config.json, pyrofork_sessions, personal databases, backups or downloaded files. The supplied .gitignore excludes these items if they are accidentally copied into the project.

By default, the server listens on 127.0.0.1 and LAN access is disabled. If LAN access is enabled, requests from other devices require the token generated or configured by the application. Treat that token as a password and do not share URLs containing it.

## Tests and validation

The source package includes:
- tests/test_pyrofork_download.py: 22 tests covering standard and TURBO downloads, resuming, block integrity, authentication, API validation and local/LAN access control.
- tests/test_cleanup.py: 24 tests covering classification, scanning, pagination, selection, wait limits and simulated cleanup actions.

The audit report AUDITORIA_3.3.4.md (dated 9 December 2026) records 22/22 tests passing in test_pyrofork_download.py, plus syntax, JSON and interface-resource checks. It also records that test_cleanup.py could not be run in that environment because it required the actual Pyrofork types.

The audit did not perform real Telegram authentication, a real transfer, a live Gemini request, a Windows build or a prolonged stress test. Those scenarios still need validation on the target machine.

Manual syntax checks:

    python -m py_compile tgxdown.py
    node --check web/app.js
    node --check web/fx.js
    node --check web/sw.js

## Project layout

    TGXDown/
    ├── tgxdown.py                 # Backend, application logic and local API
    ├── requirements.txt           # Python dependencies
    ├── buildear_exe.bat           # Windows build script
    ├── TGXDown.spec               # PyInstaller configuration
    ├── TGXDown.ico                # Application icon
    ├── README.md                  # Project overview and setup
    ├── AUDITORIA_3.3.4.md         # Version audit report
    ├── RATE_LIMITS.md             # FloodWait, pauses and resume behaviour
    ├── LEER.txt                   # Post-build note
    ├── tests/
    │   ├── test_pyrofork_download.py
    │   └── test_cleanup.py
    └── web/
        ├── index.html
        ├── app.css
        ├── app.js
        ├── fx.js
        ├── sw.js
        ├── manifest.json
        └── icons and image assets

## License

This package does not include a LICENSE file. Until a license is selected and added, this repository does not explicitly grant reuse, modification or redistribution permissions.
