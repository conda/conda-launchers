setlocal EnableDelayedExpansion

@rem Patch manually
patch.exe -Np0 -i cpython-launcher-c-mods-for-setuptools.3.7.patch --binary
IF %ERRORLEVEL% NEQ 0 exit 1

@rem rename patched source file to be used for building
move /Y launcher.c.orig launcher.c
IF %ERRORLEVEL% NEQ 0 exit 1

if %target_platform% == win-32 (
    set ZIG_TARGET=x86-windows-gnu
    set EXE_TARGET=32
)

if %target_platform% == win-64 (
    set ZIG_TARGET=x86_64-windows-gnu
    set EXE_TARGET=64
)

if %target_platform% == win-arm64 (
    set ZIG_TARGET=aarch64-windows-gnu
    set EXE_TARGET=arm64
)

@rem Zig 0.16 cross-target wrappers lose argument quoting. Use the native
@rem compiler directly, with build.zig selecting the target via -Dtarget.
set "ZIG_EXE=%BUILD_PREFIX%\Library\bin\%CONDA_ZIG_BUILD%.exe"

@rem build cli launcher
"%ZIG_EXE%" build -Doptimize=ReleaseSmall -Dtarget=%ZIG_TARGET% -Dgui=false --prefix-exe-dir "%PREFIX%\share\conda-launchers"
if %ERRORLEVEL% neq 0 exit 1

@rem build gui launcher
"%ZIG_EXE%" build -Doptimize=ReleaseSmall -Dtarget=%ZIG_TARGET% -Dgui=true --prefix-exe-dir "%PREFIX%\share\conda-launchers"
if %ERRORLEVEL% neq 0 exit 1

@rem install launcher scripts
cd "%PREFIX%\share\conda-launchers"
(
echo from pathlib import Path

echo print^("cli-%EXE_TARGET%.exe successfully launched the accompanying Python script"^)
echo Path^("cli-%EXE_TARGET%-output.txt"^).write_text^("cli-%EXE_TARGET%.exe successfully launched the accompanying Python script"^)
)> "cli-%EXE_TARGET%-script.py"

if %ERRORLEVEL% neq 0 exit 1

(
echo import tkinter as tk
echo root = tk.Tk^(^)
echo text = tk.Label^(root, text ="Hello and Bye!"^)
echo text.pack^(^)
echo root.geometry^("150x100"^)
echo root.after^(1000, lambda: root.destroy^(^)^)
echo root.mainloop^(^)
)> "gui-%EXE_TARGET%-script.pyw"

if %ERRORLEVEL% neq 0 exit 1
