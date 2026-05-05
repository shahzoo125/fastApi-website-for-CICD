# Quick Setup Guide

## Step 1: Initialize Git and Push to GitHub

```powershell
cd "c:\Users\Shahzaib\OneDrive\Desktop\code"

# Configure git
git config user.email "your-email@example.com"
git config user.name "Your Name"

# Stage and commit
git add .
git commit -m "Initial commit: FastAPI project setup"

# Rename branch to main if needed
git branch -M main

# Add GitHub remote (replace YOUR_USERNAME and YOUR_REPO_NAME)
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git

# Push to GitHub
git push -u origin main
```

## Step 2: Generate SSH Key (If You Don't Have One)

```powershell
# Generate SSH key pair
ssh-keygen -t rsa -b 4096 -f fastapi_key -N ""

# This creates two files:
# - fastapi_key (private key - keep secret!)
# - fastapi_key.pub (public key - add to VM)
```

## Step 3: Prepare Azure VM

```bash
# SSH into your VM
ssh -i fastapi_key azureuser@20.163.210.12

# Create app directory
mkdir -p /home/azureuser/app
cd /home/azureuser/app

# Initialize git with your repository
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git .

# Configure git for CI/CD
git config user.email "ci@github.com"
git config user.name "GitHub CI"

# Add your public key to authorized_keys (if not already there)
mkdir -p ~/.ssh
cat >> ~/.ssh/authorized_keys << 'EOF'
<PASTE_CONTENTS_OF_fastapi_key.pub_HERE>
EOF

chmod 600 ~/.ssh/authorized_keys

# Install Docker and Docker Compose
sudo bash /home/azureuser/app/deploy.sh
```

## Step 4: Add GitHub Secret

1. Go to your GitHub repository
2. Click **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Name: `VM_SSH_KEY`
5. Value: Paste the **complete contents** of your `fastapi_key` file (private key)
6. Click **Add secret**

## Step 5: Test Deployment

Push code to trigger CI/CD:

```powershell
git add .
git commit -m "Test deployment"
git push origin main
```

Monitor deployment in GitHub:
- Go to **Actions** tab
- Watch the CI/CD pipeline run
- Check **Run details** if any step fails

## Step 6: Access Your Application

Once deployed, access at:

```
HTTP: http://20.163.210.12:8000
API Docs: http://20.163.210.12:8000/docs
Health: http://20.163.210.12:8000/health
```

## Troubleshooting

### SSH Connection Fails

```bash
# Check SSH key permissions
chmod 600 fastapi_key

# Test SSH connection
ssh -i fastapi_key -v azureuser@20.163.210.12
```

### Docker Not Found on VM

```bash
ssh -i fastapi_key azureuser@20.163.210.12
sudo bash /home/azureuser/app/deploy.sh
```

### Application Not Starting

```bash
# Check logs on VM
ssh -i fastapi_key azureuser@20.163.210.12
cd /home/azureuser/app
docker-compose logs app
```

### Port 8000 Not Accessible

```bash
# Check firewall on VM
sudo ufw allow 8000
```

## Workflow Summary

```
1. Develop locally
   ↓
2. Push to GitHub (main branch)
   ↓
3. GitHub Actions runs tests
   ↓
4. GitHub Actions builds Docker image
   ↓
5. GitHub Actions deploys to VM (20.163.210.12)
   ↓
6. Access at http://20.163.210.12:8000
```

## Files Overview

- `app/main.py` - FastAPI application code
- `Dockerfile` - Docker image definition
- `docker-compose.yml` - Local development and VM deployment config
- `.github/workflows/ci-cd.yml` - GitHub Actions pipeline
- `deploy.sh` - Manual deployment script for Linux/macOS
- `deploy.bat` - Manual deployment script for Windows
- `requirements.txt` - Python dependencies
- `tests/` - Test cases

---

**Need help?** Check the main README.md for more details!
