#!/bin/bash
set -e

REPO_URL="https://github.com/gnmyt/MySpeed.git"
PROJECT_DIR="MySpeed"
IMAGE_NAME="myspeed"
CONTAINER_NAME="myspeed-container"

git_clone() {
    echo "Cloning the repository..."

    if [ -d "$PROJECT_DIR" ]; then
        echo "Repository already exists. Pulling latest changes..."
        cd $PROJECT_DIR
        git pull
    else
        git clone $REPO_URL
        cd $PROJECT_DIR
    fi
}

installing_dependencies() {
    echo "Installing dependencies..."

    sudo apt-get update -y
    sudo apt-get install -y docker.io docker-compose nginx

    sudo systemctl enable docker
    sudo systemctl start docker

    sudo systemctl enable nginx
    sudo systemctl start nginx
}

running() {
    echo "Running application..."

    # Stop old container if exists
    if sudo docker ps -aq -f name=$CONTAINER_NAME | grep -q .; then
        echo "Stopping existing container..."
        sudo docker stop $CONTAINER_NAME || true
        sudo docker rm $CONTAINER_NAME || true
    fi

    # Build image
    sudo docker build -t $IMAGE_NAME:latest .

    # Run container
    sudo docker run -d \
        --name $CONTAINER_NAME \
        -p 5216:5216 \
        $IMAGE_NAME:latest
}

echo "********** Deployment Started ***************"

git_clone
installing_dependencies
running

echo "*************** Deployment Done **************"
