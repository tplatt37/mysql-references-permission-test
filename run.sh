#!/bin/bash

# Pull the specific image
docker pull mysql:8.0.34

# Run the container
docker run --name mysql-test \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=testdb \
  -p 3306:3306 \
  -d mysql:8.0.34

# Verify it's running
docker ps

# Connect as root to set everything up
docker exec -it mysql-test mysql -u root -prootpassword
