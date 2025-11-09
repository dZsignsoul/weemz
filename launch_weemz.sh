#!/bin/bash

echo "🚀 Launching Weemz IDE - Your Custom VSCodium"
echo "================================================"

cd vscode

# Check if electron is installed
if [ ! -d "node_modules/electron" ]; then
    echo "📦 Installing Electron..."
    npm install electron@32.0.0
fi

echo "🎯 Starting Weemz IDE..."
echo "💡 Your custom IDE is now launching!"

# Launch the IDE
npm start

echo "✅ Weemz IDE session ended"