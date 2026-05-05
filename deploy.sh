#!/bin/bash

# FastAPI Deployment Script for VM

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}FastAPI Deployment Script${NC}"
echo "======================================"

# Configuration
APP_DIR="/home/azureuser/app"
APP_NAME="fastapi-app"
DOCKER_COMPOSE_FILE="docker-compose.yml"

# Check if running as root or with sudo
if [ "$EUID" -ne 0 ]; then 
   echo -e "${RED}Attempting to run with sudo...${NC}"
   sudo bash "$0"
   exit
fi

# Create app directory if it doesn't exist
mkdir -p "$APP_DIR"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker is not installed. Installing Docker...${NC}"
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo -e "${YELLOW}Installing Docker Compose...${NC}"
    curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
fi

echo -e "${GREEN}✓ Prerequisites installed${NC}"

# Navigate to app directory
cd "$APP_DIR"

# Check if git repo is initialized
if [ ! -d ".git" ]; then
    echo -e "${YELLOW}Initializing git repository...${NC}"
    git init
fi

echo -e "${GREEN}✓ Repository ready${NC}"

# Stop existing containers
echo -e "${YELLOW}Stopping existing containers...${NC}"
docker-compose down || true

# Pull latest code
echo -e "${YELLOW}Pulling latest code...${NC}"
git pull origin main || echo "Note: Pull may fail on first deployment"

# Build and start containers
echo -e "${YELLOW}Building and starting containers...${NC}"
docker-compose up -d

# Wait for app to be ready
echo -e "${YELLOW}Waiting for application to be ready...${NC}"
for i in {1..30}; do
    if curl -f http://localhost:8000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Application is healthy${NC}"
        break
    fi
    echo "Waiting... ($i/30)"
    sleep 1
done

# Show status
echo ""
echo -e "${GREEN}======================================"
echo "Deployment completed successfully!"
echo "=====================================${NC}"
echo ""
echo "Application URL: http://20.163.210.12:8000"
echo "API Docs: http://20.163.210.12:8000/docs"
echo ""
echo "Container Status:"
docker-compose ps
