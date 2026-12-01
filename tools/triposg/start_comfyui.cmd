@echo off
rem Starts the local ComfyUI (AMD/ROCm portable) used for Depths' TripoSG shape generation.
rem Opens http://127.0.0.1:8188 in your browser when ready. Close this window to stop it.
rem See docs/local-3d-generation.md.
set COMFY=C:\AI\ComfyUI_windows_portable
if not exist "%COMFY%\run_amd_gpu.bat" (
  echo ComfyUI was not found at %COMFY%. See docs/local-3d-generation.md.
  pause
  exit /b 1
)
cd /d "%COMFY%"
call run_amd_gpu.bat
