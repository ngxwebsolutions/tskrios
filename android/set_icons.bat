@echo off
powershell -NoProfile -Command ^
  "Add-Type -AssemblyName System.Drawing; ^
  $src = 'C:\Users\donvc\OneDrive\Pictures\tasker\android-icon.png'; ^
  $base = 'C:\Users\donvc\OneDrive\Documents\AiCP\workspace_app\tasker\mobile_flutter\android\app\src\main\res'; ^
  $sizes = @{'^
    'mipmap-mdpi'=48; 'mipmap-hdpi'=72; 'mipmap-xhdpi'=96; 'mipmap-xxhdpi'=144; 'mipmap-xxxhdpi'=192^
  }; ^
  foreach ($dir in $sizes.Keys) { ^
    $size = $sizes[$dir]; ^
    $img = [System.Drawing.Image]::FromFile($src); ^
    $bmp = New-Object System.Drawing.Bitmap($size, $size); ^
    $g = [System.Drawing.Graphics]::FromImage($bmp); ^
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic; ^
    $g.DrawImage($img, 0, 0, $size, $size); ^
    $g.Dispose(); $img.Dispose(); ^
    $out = Join-Path $base (Join-Path $dir 'ic_launcher.png'); ^
    $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png); ^
    $bmp.Dispose(); ^
    Write-Host \"Saved $size x $size to $dir\"; ^
  }"
echo Icons updated!
