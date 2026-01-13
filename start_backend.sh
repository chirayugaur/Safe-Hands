#!/bin/bash

# Kindred Project - Backend Launcher
# Run this script to start the backend server

echo "🎯 Kindred Backend Launcher"
echo "=========================="

# Check if backend directory exists
if [ ! -d "backend" ]; then
    echo "❌ Backend directory not found!"
    echo "Please run this script from the Kindred project root directory"
    exit 1
fi

# Start the backend server
echo "🚀 Starting backend server..."
cd backend
./start_server.sh
