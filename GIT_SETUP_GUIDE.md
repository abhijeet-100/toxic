# Git & GitHub Setup Guide

## Prerequisites

**Git is required to use GitHub. Follow these steps:**

### 1. Install Git on Windows

1. Visit: https://git-scm.com/download/win
2. Download the installer
3. Run the installer and accept defaults (important: Git Bash, Git Credentials)
4. Restart your terminal/PowerShell

### 2. Verify Git Installation

```powershell
git --version
```

Expected output: `git version 2.x.x` (or higher)

---

## GitHub Setup Steps

### Step 1: Initialize Local Git Repository

After installing Git, open PowerShell in `D:\Toxic Web` and run:

```powershell
cd "D:\Toxic Web"
git init
git config user.email "your-email@example.com"
git config user.name "Your Name"
git add .
git commit -m "Initial commit: Toxic Web admin panel with realtime Socket.IO"
```

**Expected output:**
```
Initialized empty Git repository in D:\Toxic Web\.git\
...
create mode 100644 server/package.json
create mode 100644 admin/package.json
...
```

### Step 2: Create GitHub Repository

1. Go to: https://github.com/new
2. Fill in details:
   - **Repository name**: `toxic-web`
   - **Description**: "Admin panel and public site with realtime Socket.IO and KeyAuth"
   - **Choose**: Private (recommended) or Public
   - **Click**: "Create repository"

### Step 3: Add GitHub Remote & Push

Copy these commands from GitHub after creating repo and run in PowerShell:

```powershell
git remote add origin https://github.com/YOUR_USERNAME/toxic-web.git
git branch -M main
git push -u origin main
```

**Replace `YOUR_USERNAME` with your actual GitHub username**

### Step 4: Configure GitHub Actions Secrets

Required for automated deployment:

1. Go to: `https://github.com/YOUR_USERNAME/toxic-web/settings/secrets/actions`
2. Click "New repository secret" for each:

| Secret Name | Value | Example |
|---|---|---|
| `SSH_HOST` | Your server IP address | `192.168.1.100` or `example.com` |
| `SSH_PORT` | SSH port (usually 22) | `22` |
| `SSH_USERNAME` | Deploy user on server | `deploy` or `ubuntu` |
| `SSH_PRIVATE_KEY` | Your private SSH key | (see SSH Key Generation below) |
| `DEPLOY_PATH` | Path on server for files | `/var/www/toxic-web` |
| `PM2_PROCESS_NAME` | PM2 process name | `toxic-web-server` |

### Step 5: Generate SSH Key (Windows)

1. **Generate key** (run in PowerShell):
```powershell
ssh-keygen -t ed25519 -C "deploy@toxic-web" -f $HOME\.ssh\toxic-web-deploy -N ""
```

2. **View private key** (paste into `SSH_PRIVATE_KEY` secret):
```powershell
cat $HOME\.ssh\toxic-web-deploy | clip
```

3. **View public key** (save to server in `~/.ssh/authorized_keys`):
```powershell
cat $HOME\.ssh\toxic-web-deploy.pub
```

---

## Verification Checklist

After setup:

- [ ] Git installed: `git --version` shows version
- [ ] Local repo initialized: `.git` folder exists in `D:\Toxic Web`
- [ ] Files committed: `git log` shows "Initial commit"
- [ ] GitHub repo created and accessible
- [ ] Remote added: `git remote -v` shows origin URL
- [ ] Code pushed: GitHub shows files in repo
- [ ] All 6 GitHub Secrets configured
- [ ] SSH key generated and copied

---

## First Deployment

Once you have a remote server set up:

1. Add server SSH public key to `~/.ssh/authorized_keys` on server
2. Deploy script will run automatically on:
   - Push to `main` branch
   - Release published

**Check deployment status**: Actions tab in GitHub repo

---

## Troubleshooting

### "git: The term 'git' is not recognized"
- Git not installed. Download from: https://git-scm.com/download/win
- Restart PowerShell after installation

### "fatal: remote origin already exists"
- Run: `git remote remove origin` then add again

### "Permission denied (publickey)"
- SSH key not in server's `~/.ssh/authorized_keys`
- Check GitHub Actions logs for details

### "This repository is empty"
- Commit and push code first: `git push -u origin main`

---

## Next Steps

After GitHub setup is complete:

1. **Read** `GITHUB_DEPLOYMENT.md` for complete server deployment guide
2. **Provision** a remote server (DigitalOcean, Linode, AWS, etc.)
3. **Configure** NGINX and SSL/TLS on server
4. **Push** to trigger automatic deployment via GitHub Actions

See `GITHUB_DEPLOYMENT.md` for detailed server setup instructions.
