@echo off
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
set "PATH=%JAVA_HOME%\bin;%PATH%"
echo Testing Java network...
"%JAVA_HOME%\bin\java.exe" -version
curl -v --connect-timeout 10 -o nul "https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-stdlib/2.0.21/kotlin-stdlib-2.0.21.pom" 2>&1 | head -20
echo Done
