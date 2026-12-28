@echo off
set "JAVA_HOME=D:\jdk21\jdk-21.0.13.1+2"
set "PATH=D:\jdk21\jdk-21.0.13.1+2\bin;%PATH%"
set "ANDROID_HOME=C:\Users\dvbir\AppData\Local\Android\Sdk"
cd /d "C:\Users\dvbir\.gemini\antigravity\scratch\LinoVPN_v3\LinoVPN3"
call gradlew.bat assemblePlaystoreRelease --no-daemon
