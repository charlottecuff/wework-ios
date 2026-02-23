# weWork iOS App

A coursework assignment for ITEC31041 - iOS Swift Application

## Overview
This is an iOS application built with Swift using Xcode.

## Requirements
- Xcode 15.0 or later
- iOS 14.0 or later
- macOS 12.0 or later (for development)

## Setup Instructions

### iOS App
1. Clone the repository
2. Open the `.xcodeproj` or `.xcworkspace` file in Xcode
3. Build and run on the iOS Simulator or physical device

### Backend Setup (Docker)
1. Copy `.env.example` to `.env` and configure secure passwords:
   ```bash
   cp .env.example .env
   ```
2. Edit `.env` with your secure credentials (DO NOT commit this file)
3. Start Docker containers:
   ```bash
   docker-compose up -d
   ```
4. Access phpMyAdmin at `http://localhost:8080`

## Project Structure
```
weWork-ITEC31041/
├── README.md
├── .gitignore
└── [Your project files will go here]
```

## Development
- Language: Swift
- Platform: iOS
- Framework: SwiftUI/UIKit (as required)

## Author
Charlotte

## License
Coursework Assignment - ITEC31041
