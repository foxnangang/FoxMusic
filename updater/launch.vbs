' FoxMusic auto-update hidden launcher (ASCII only).
' Usage: wscript.exe //B //Nologo launch.vbs <updater.ps1> <targetExe> <newExe> <resultFile> <tag>
Set sh = CreateObject("WScript.Shell")
ps1 = WScript.Arguments(0)
target = WScript.Arguments(1)
newf = WScript.Arguments(2)
resf = WScript.Arguments(3)
tag = WScript.Arguments(4)
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1 & """ -TargetExe """ & target & """ -NewExe """ & newf & """ -ResultFile """ & resf & """ -Tag """ & tag & """"
sh.Run cmd, 0, False
