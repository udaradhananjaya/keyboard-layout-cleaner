@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "compiler=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%compiler%" set "compiler=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
"%compiler%" /nologo /optimize+ "/win32icon:KeyboardCleanup (4).ico" /resource:KeyboardCleanup.ps1,cleanup "/out:Keyboard Layout Cleaner.exe" Launcher.cs
set "result=%errorlevel%"
popd
exit /b %result%
