# TGXDown 3.3.4

First packaged release of TGXDown 3.3.4, a Telegram desktop download manager built with Python, Pyrofork/MTProto, aiohttp and a local web interface.

## Highlights

- Queued Telegram media downloads with pause, resume, cancel and batch controls.
- TURBO multi-stream download mode with block-integrity and resume checks.
- Telegram chat and media explorer with search and media filters.
- Automatic chat monitor with extension and minimum-size filters.
- Download history, statistics, transfer monitoring and logs.
- Account cleanup scanner with explicit selection and confirmation for supported actions.
- Optional Gemini assistant (beta).
- Desktop interface through pywebview or browser mode.
- Windows packaging configuration and build script.

## Package contents

The accompanying source archive is expected to contain the complete 22-file project package, including:

- Python backend: `tgxdown.py`
- Frontend: HTML, CSS, JavaScript, service worker, manifest and icons
- Tests: download and cleanup test suites
- Windows build files: `TGXDown.spec` and `buildear_exe.bat`
- Dependency list, audit report and documentation

## Validation notes

The included audit report records 22/22 tests passing in `tests/test_pyrofork_download.py`, along with syntax, JSON and interface-resource checks.

The audit did **not** verify a real Telegram login or transfer, a live Gemini request, a Windows executable build, or a prolonged stress test. The cleanup test suite was not run in that audit environment because the actual Pyrofork types were unavailable.

## Installation

Requires Python 3.10+ and Telegram API credentials from https://my.telegram.org.

```powershell
py -3.10 -m venv .venv
.venv\Scripts\activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python tgxdown.py
```

For the Windows executable, run `buildear_exe.bat`.

## Security

Do not publish Telegram session files, local configuration, API credentials, Gemini API keys, proxy credentials, databases or personal download data. The project .gitignore excludes common local-data paths.

## License

No LICENSE file is included in this package. Reuse and redistribution permissions have not been explicitly granted.
