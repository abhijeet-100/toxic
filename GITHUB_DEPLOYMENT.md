# GitHub Hosting & Deployment Guide

## Step 1: Initialize Git Repository

If you haven't already, initialize Git in your project:

```bash
cd "D:\Toxic Web"
git init
git add .
git commit -m "Initial commit: Full-stack app with realtime Socket.IO"
```

## Step 2: Create GitHub Repository

1. Go to https://github.com/new
2. Enter repository name: `toxic-web` (or your preferred name)
3. Add description: "Admin panel and public site with realtime Socket.IO"
4. Choose: **Private** (if you want to keep it private) or **Public**
5. Click "Create repository"

## Step 3: Push to GitHub

```bash
git remote add origin https://github.com/YOUR_USERNAME/toxic-web.git
git branch -M main
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username.

## Step 4: Set Up GitHub Secrets for CI/CD

1. Go to your GitHub repo → **Settings** → **Secrets and variables** → **Actions**
2. Click **"New repository secret"** and add each of these:

| Secret Name | Value | Example |
|---|---|---|
| `SSH_HOST` | Your server's IP or hostname | `192.168.1.100` or `deploy.example.com` |
| `SSH_PORT` | SSH port (usually 22) | `22` |
| `SSH_USERNAME` | Deploy user on server | `deployuser` |
| `SSH_PRIVATE_KEY` | Private SSH key (without passphrase) | `-----BEGIN PRIVATE KEY-----...` |
| `DEPLOY_PATH` | Remote deploy directory | `/var/www/toxic-web` |
| `PM2_PROCESS_NAME` | PM2 process name | `toxic-web-server` |

### How to Generate SSH Key (if you don't have one)

**On your local machine (Windows PowerShell):**

```powershell
ssh-keygen -t rsa -b 4096 -C "deploy@yourdomain.com"
# Press Enter to save to default location
# Enter empty passphrase (just press Enter twice)

# Copy the private key content
Get-Content $env:USERPROFILE\.ssh\id_rsa
# Copy entire output including "-----BEGIN PRIVATE KEY-----" and "-----END PRIVATE KEY-----"
```

**On remote server (copy public key):**

```bash
# Add your public key to server
mkdir -p ~/.ssh
echo "YOUR_PUBLIC_KEY_CONTENT" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

To get public key content:
```powershell
Get-Content $env:USERPROFILE\.ssh\id_rsa.pub
```

## Step 5: Prepare Remote Server

If you don't have a server yet, options include:
- **DigitalOcean** (recommended, $6-12/month)
- **Linode** ($5+/month)
- **AWS EC2** (free tier available)
- **Azure VMs**
- **Heroku** (easier but more expensive)

### Server Setup (Ubuntu/Debian)

```bash
# SSH into your server
ssh deployuser@your-server-ip

# Update system
sudo apt update && sudo apt upgrade -y

# Install Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install PM2 globally
sudo npm install -g pm2

# Install Git
sudo apt install -y git

# Create deploy directory
sudo mkdir -p /var/www/toxic-web
sudo chown -R deployuser:deployuser /var/www/toxic-web

# Create .env file for production
nano /var/www/toxic-web/.env
```

Add to `.env`:
```dotenv
PORT=5000
NODE_ENV=production
USE_LOCALHOST=false
KEYAUTH_NAME=Toxic_Website_admin
KEYAUTH_OWNERID=your_real_keyauth_ownerid
KEYAUTH_VERSION=1.0
ALLOWED_ORIGINS=https://yourdomain.com
```

## Step 6: Configure Reverse Proxy (NGINX)

```bash
# Install NGINX
sudo apt install -y nginx

# Create NGINX config
sudo nano /etc/nginx/sites-available/toxic-web
```

Paste this config:
```nginx
server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com;
    
    # Redirect HTTP to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name yourdomain.com www.yourdomain.com;
    
    # SSL certificates (use Let's Encrypt certbot)
    ssl_certificate /etc/letsencrypt/live/yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/yourdomain.com/privkey.pem;
    
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Enable and start NGINX:
```bash
sudo ln -s /etc/nginx/sites-available/toxic-web /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl start nginx
sudo systemctl enable nginx
```

### Set Up SSL with Let's Encrypt (FREE)

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot certonly --standalone -d yourdomain.com -d www.yourdomain.com
# Follow prompts to verify domain
```

## Step 7: Test GitHub Actions Workflow

1. Go to your GitHub repo → **Actions** tab
2. You should see your workflow file (`.github/workflows/deploy.yml`)
3. Make a small change to your code and push:

```bash
git add .
git commit -m "Test deployment workflow"
git push origin main
```

4. Watch the workflow run in GitHub Actions tab
5. If all green ✅, deployment succeeded!

## Step 8: Monitor Deployment

On your server, monitor the PM2 process:

```bash
# View logs
pm2 logs toxic-web-server

# View status
pm2 status

# View resource usage
pm2 monit
```

## Step 9: Custom Domain Setup

1. Buy a domain (GoDaddy, Namecheap, etc.)
2. Point DNS to your server IP:
   - Add **A record**: `@` → Your Server IP
   - Add **A record**: `www` → Your Server IP
3. Wait for DNS propagation (5-30 minutes)
4. Update `ALLOWED_ORIGINS` in server `.env`:
   ```dotenv
   ALLOWED_ORIGINS=https://yourdomain.com,https://www.yourdomain.com
   ```
5. Redeploy or manually restart:
   ```bash
   pm2 restart toxic-web-server
   ```

## Deployment Workflow

After initial setup, deployment is automatic:

1. Make changes locally
2. Commit and push to main branch:
   ```bash
   git add .
   git commit -m "Your change description"
   git push origin main
   ```
3. GitHub Actions automatically:
   - Builds both frontends
   - Installs server dependencies
   - Transfers files to server via SSH
   - Restarts PM2 process
   - Runs health check

## Troubleshooting

### GitHub Actions Fails
1. Check Actions tab for error logs
2. Common issues:
   - SSH key not valid (check permissions: `chmod 600`)
   - Wrong DEPLOY_PATH
   - Server firewall blocking SSH

### Site Not Loading
```bash
# Check if process is running
pm2 status

# Check logs
pm2 logs toxic-web-server

# Check NGINX
sudo systemctl status nginx
sudo tail -20 /var/log/nginx/error.log

# Check firewall
sudo ufw status
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

### Realtime Not Working
1. Check browser console for socket errors
2. Check CORS: `curl -H "Origin: https://yourdomain.com" http://localhost:5000/api/health`
3. Verify SSL certificate is valid

## Updates & Maintenance

### Update Dependencies
```bash
cd admin && npm update
cd ../user-site && npm update
cd ../server && npm update
git add package-lock.json
git commit -m "Update dependencies"
git push origin main
```

### View Production Logs
```bash
# On server
pm2 logs toxic-web-server --lines 100

# Or via SSH from local
ssh deployuser@yourdomain.com "pm2 logs toxic-web-server --lines 50"
```

### Rollback to Previous Version
```bash
# On server
git reset --hard HEAD~1
pm2 restart toxic-web-server
```

## Cost Estimate

| Service | Cost |
|---------|------|
| Server (DigitalOcean) | $6-12/month |
| Domain | $10-15/year |
| SSL (Let's Encrypt) | FREE |
| GitHub (private repos) | FREE |
| **Total** | **~$1-2/month** |

---

## Next Steps

1. ✅ Initialize Git and push to GitHub
2. ✅ Set up GitHub Secrets
3. ✅ Provision remote server
4. ✅ Configure NGINX + SSL
5. ✅ Set up domain
6. ✅ Trigger first deployment via GitHub Actions
7. ✅ Monitor and maintain

You're all set for hosting! 🚀
