@echo off
rem ============================================================
rem  install-apk.bat - ビルド済みAPKをPCから一発でインストール（＆起動）
rem
rem  使い方:
rem    scripts\install-apk.bat <APKファイル> [パッケージ名]
rem
rem  例:
rem    scripts\install-apk.bat app-debug.apk
rem    scripts\install-apk.bat app-debug.apk com.yourcompany.yourgame
rem ============================================================
setlocal

set "APK=%~1"
set "PACKAGE=%~2"

if "%APK%"=="" (
  echo 使い方: %~nx0 ^<APKファイル^> [パッケージ名] 1>&2
  exit /b 1
)

if not exist "%APK%" (
  echo エラー: APKが見つかりません: %APK% 1>&2
  exit /b 1
)

where adb >nul 2>&1
if errorlevel 1 (
  echo エラー: adb が見つかりません。README の手順2を参照してください。 1>&2
  exit /b 1
)

rem 端末が接続・認証されているか確認
for /f "delims=" %%s in ('adb get-state 2^>nul') do set "STATE=%%s"
if not "%STATE%"=="device" (
  echo エラー: 端末が接続されていません。 1>&2
  echo   - USBケーブルで接続し、スマホ側の「USBデバッグを許可」ダイアログで許可してください。 1>&2
  echo   - 'adb devices' で 'device' と表示されるか確認できます。 1>&2
  exit /b 1
)

echo ==^> インストール中: %APK%
adb install -r -d "%APK%"
if errorlevel 1 (
  echo エラー: インストールに失敗しました。 1>&2
  exit /b 1
)
echo ==^> インストール完了

if not "%PACKAGE%"=="" (
  echo ==^> 起動中: %PACKAGE%
  adb shell monkey -p "%PACKAGE%" -c android.intent.category.LAUNCHER 1 >nul 2>&1
  if errorlevel 1 (
    echo 警告: 起動に失敗しました。パッケージ名を確認してください: %PACKAGE% 1>&2
  ) else (
    echo ==^> 起動しました
  )
)

endlocal
