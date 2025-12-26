@echo off
REM Initialize Git repository and push to GitHub

echo.
echo =========================================
echo Toxic Web - GitHub Setup
echo =========================================
echo.

REM Check if git is installed
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Git is not installed. Please install Git from https://git-scm.com
    pause
    exit /b 1
)

REM Initialize git repo if not already
if not exist .git (
    echo [1/4] Initializing Git repository...
    git init
    git config user.email "your-email@example.com"
    git config user.name "Your Name"
) else (
    echo [1/4] Git repository already initialized
)

REM Add files
echo [2/4] Adding files to Git...
git add .

REM Create initial commit
echo [3/4] Creating initial commit...
git commit -m "Initial commit: Toxic Web admin panel and public site with realtime Socket.IO" || (
    echo Note: May have existing commits, continuing...
)

REM Display remote setup instructions
echo.
echo [4/4] Git setup complete!
echo.
echo =========================================
echo Next Steps:
echo =========================================
echo.
echo 1. Go to https://github.com/new
echo.
echo 2. Create a new repository:
echo    - Name: toxic-web
echo    - Description: Admin panel and public site with realtime Socket.IO
echo    - Choose: Private or Public
echo    - Click "Create repository"
echo.
echo 3. Copy the commands below and run in PowerShell:
echo.
echo    git remote add origin https://github.com/YOUR_USERNAME/toxic-web.git
echo    git branch -M main
echo    git push -u origin main
echo.
echo 4. After pushing, set up GitHub Secrets:
echo    - Go to Settings ^> Secrets and variables ^> Actions
echo    - Add these secrets:
echo      * SSH_HOST (your server IP)
echo      * SSH_PORT (usually 22)
echo      * SSH_USERNAME (deploy user)
echo      * SSH_PRIVATE_KEY (your private SSH key)
echo      * DEPLOY_PATH (e.g., /var/www/toxic-web)
echo      * PM2_PROCESS_NAME (e.g., toxic-web-server)
echo.
echo 5. Read GITHUB_DEPLOYMENT.md for complete guide
echo.
pause
