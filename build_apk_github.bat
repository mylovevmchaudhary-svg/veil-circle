@echo off
title Build VeilCircle APK via GitHub Releases
cd /d "%~dp0"

echo =========================================================================
echo        VEILCIRCLE - ZERO-STORAGE GITHUB RELEASE APK BUILD
echo =========================================================================
echo.
echo 1. GitHub par ek New Repo banayein (e.g. veil-circle)
echo 2. Repo URL copy karke neeche paste karein:
echo.
set /p REPO_URL="GitHub Repo URL paste karke ENTER dabayein: "

if "%REPO_URL%"=="" (
    echo Koi URL enter nahi kiya gaya! Exiting...
    pause
    exit /b
)

git init
git add .
git commit -m "feat: VeilCircle Mystery Reveal Circle & Reels app"
git remote remove origin >nul 2>&1
git remote add origin %REPO_URL%
git branch -M main
git push -u origin main

echo.
echo =========================================================================
echo   UPLOAD COMPLETE! GitHub Actions build finish hone par APK seedha
echo   Repo ke "Releases" section me (VeilCircle_App.apk) mil jayega!
echo =========================================================================
pause
