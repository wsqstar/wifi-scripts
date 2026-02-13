如何搜索所有进程
wmic process where "name like '%powershell%' or name like '%cmd%'" get ProcessId,Name,CommandLine
CommandLine                                                                                                                                                    Name            ProcessId
"C:\WINDOWS\system32\cmd.exe" /C set PATH=C:\Users\Admin\AppData\Local\Programs\Ollama;%PATH% & "C:\Users\Admin\AppData\Local\Programs\Ollama\ollama app.exe"  cmd.exe         28804
C:\WINDOWS\system32\cmd.exe C:/ "cd /d d:\workspace\scripts && run_wifi_monitor.bat"                                                                           cmd.exe         28880
C:\WINDOWS\system32\cmd.exe C:/ d:\workspace\scripts\wifi_monitor.bat                                                                                          cmd.exe         35536
"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"                                                                                                    powershell.exe  44456

PS C:\WINDOWS\system32> Stop-Process -Id 28880 -Force
PS C:\WINDOWS\system32> Stop-Process -Id 35536 -Force
PS C:\WINDOWS\system32>

