# -*- mode: python ; coding: utf-8 -*-
# TGXDown empaquetado con PyInstaller. Requiere Python 3.10+.
from PyInstaller.utils.hooks import collect_submodules, collect_data_files

hidden = collect_submodules("pyrogram") + ["socks", "tgcrypto", "webview"]
datas = [("web", "web")] + collect_data_files("pyrogram")

a = Analysis(
    ["tgxdown.py"],
    pathex=["."],
    datas=datas,
    hiddenimports=hidden,
    excludes=["tkinter.test", "unittest", "pydoc"],
    noarchive=False,
)
pyz = PYZ(a.pure)
exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name="TGXDown",
    debug=False,
    strip=False,
    upx=False,
    console=True,  # Necesaria para el primer inicio de sesion Pyrofork.
    icon="TGXDown.ico",
)
