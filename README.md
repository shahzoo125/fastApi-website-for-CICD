# FastAPI Application

A production-ready FastAPI application with Docker support and CI/CD pipeline for automated deployment to Azure VM.

## Features

- ✅ FastAPI with automatic API documentation
- ✅ Docker & Docker Compose support
- ✅ GitHub Actions CI/CD pipeline
- ✅ Automated deployment to Azure VM (20.163.210.12)
- ✅ Health checks and monitoring
- ✅ CORS middleware configured
- ✅ Structured endpoints with versioning
- ✅ Comprehensive test suite

## Prerequisites

- Python 3.11+
- Docker & Docker Compose
- Git
- GitHub account

## Local Development

### 1. Clone or Initialize Repository

```bash
# Initialize local git repo (if new)
git init
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git

# Or clone existing repo
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
cd YOUR_REPO_NAME
```

### 2. Set Up Virtual Environment

```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On macOS/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

### 3. Run Locally

**Option A: Direct Python (with auto-reload)**
```bash
uvicorn app.main:app --reload
```

**Option B: Docker Compose**
```bash
docker-compose up
```

Application will be available at: `http://localhost:8000`

## API Endpoints

- `GET /` - Welcome message
- `GET /health` - Health check endpoint
- `GET /api/v1/items` - Get all items
- `GET /api/v1/items/{item_id}` - Get specific item
- `POST /api/v1/items` - Create new item

## API Documentation

- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

## GitHub Setup

### 1. Create GitHub Repository

```bash
# First, create a new repository on GitHub
# Then:

git add .
git commit -m "Initial commit: FastAPI project setup"
git branch -M main
git push -u origin main
```

### 2. Set Up GitHub Secrets for Deployment

Go to **Settings → Secrets and variables → Actions** and add:

```
VM_SSH_KEY      - Your private SSH key for authentication
```

**To generate SSH key (if you don't have one):**
```bash
ssh-keygen -t rsa -b 4096 -f fastapi_key
```

Then add the contents of `fastapi_key` to the GitHub secret `VM_SSH_KEY`.

### 3. Set Up Remote Git on VM

SSH into your VM with the credentials:
- **Host:** 20.163.210.12
- **User:** azureuser
- **Key:** fastapi_key

```bash
# SSH into VM
ssh -i fastapi_key azureuser@20.163.210.12

# Create app directory and clone repository
mkdir -p /home/azureuser/app
cd /home/azureuser/app
git clone https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git .

# Set up git configuration for CI/CD
git config user.email "ci@github.com"
git config user.name "GitHub CI"

# Install Docker and Docker Compose
sudo bash ~/app/deploy.sh
```

## Deployment

### Automated Deployment (Recommended)

The GitHub Actions workflow automatically:
1. Runs tests on pull requests and pushes
2. Builds Docker image on successful tests
3. Deploys to VM (20.163.210.12) on push to main branch
4. Stores images in GitHub Container Registry

**Deployment Workflow:**
```
Push to main → Tests → Build Docker Image → Deploy to VM
```

### Manual Deployment to VM

```bash
# SSH into your VM
ssh -i fastapi_key azureuser@20.163.210.12

# Navigate to app directory
cd /home/azureuser/app

# Run deployment script
sudo bash deploy.sh
```

## Production Deployment

For production, consider:

1. **Reverse Proxy**: Set up Nginx to proxy traffic to FastAPI
2. **SSL/HTTPS**: Configure SSL certificates (Let's Encrypt recommended)
3. **Environment Variables**: Create `.env` file with production settings
4. **Database**: Add PostgreSQL or other database as needed
5. **Monitoring**: Set up application monitoring and logging

### Example Nginx Configuration

```nginx
server {
    listen 80;
    server_name 20.163.210.12;

    location / {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## Docker Commands

```bash
# Build image
docker build -t fastapi-app .

# Run container
docker run -p 8000:8000 fastapi-app

# Using Docker Compose
docker-compose up                 # Start containers
docker-compose down              # Stop containers
docker-compose logs app          # View logs
docker-compose ps                # Show status
```

## Troubleshooting

### Port Already in Use

```bash
# Find process using port 8000
lsof -i :8000  # macOS/Linux
netstat -ano | findstr :8000  # Windows

# Kill process
kill -9 <PID>  # macOS/Linux
taskkill /PID <PID> /F  # Windows
```

### Docker Issues

```bash
# Rebuild without cache
docker-compose build --no-cache

# View detailed logs
docker-compose logs -f app

# Clean up (warning: removes all containers)
docker system prune -a
```

### SSH Connection Issues

```bash
# Test SSH connection
ssh -i fastapi_key -v azureuser@20.163.210.12

# Fix permissions on SSH key
chmod 600 fastapi_key
```

## Contributing

1. Create a feature branch: `git checkout -b feature/your-feature`
2. Commit changes: `git commit -am 'Add feature'`
3. Push to branch: `git push origin feature/your-feature`
4. Submit pull request

## License

MIT License - feel free to use this template for your projects!

## Support

For issues and questions, create an Issue on GitHub.
