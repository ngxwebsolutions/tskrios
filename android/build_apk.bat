@echo off
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "ANDROID_HOME=C:\Users\donvc\AppData\Local\Android\Sdk"
set "PATH=%JAVA_HOME%\bin;%PATH%"
cd /d "C:\Users\donvc\OneDrive\Documents\AiCP\workspace_app\tasker\mobile_flutter\android"
call "C:\Users\donvc\OneDrive\Documents\AiCP\workspace_app\tasker\mobile_flutter\android\gradlew.bat" --stop
call "C:\Users\donvc\OneDrive\Documents\AiCP\workspace_app\tasker\mobile_flutter\android\gradlew.bat" assembleDebug
copy "C:\Users\donvc\OneDrive\Documents\AiCP\workspace_app\tasker\mobile_flutter\build\app\outputs\flutter-apk\app-debug.apk" "C:\Users\donvc\OneDrive\Documents\AiCP\workspace_app\tasker\mobile_flutter\build\app\outputs\flutter-apk\Tasker_OldFlutter.apk"
echo APK saved as Tasker_OldFlutter.apk
