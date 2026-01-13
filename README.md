# Safe Hands (Kindred)

An iOS application for safety and connection, built with SwiftUI and Python.

## Getting Started

### Prerequisites

- **Xcode** (Latest version recommended)
- **Python 3.x** (For the backend server)

### 1. Setup Backend

The backend is required for the app to function (authentication, data, etc.).

1.  Open Terminal and navigate to the project directory.
2.  Run the backend setup/start script:

    ```bash
    ./backend/start_server.sh
    ```

    This script will:
    - Check for Python 3.
    - Create a virtual environment (if needed).
    - Install dependencies from `requirements.txt`.
    - Start the server on your local network (usually `0.0.0.0:8000`).

    *Note: The server log will show the IP address you should use.*

### 2. Run iOS App

1.  Open `Safe Hand.xcodeproj` in Xcode.
2.  Ensure your `Info.plist` or networking configuration points to the IP address shown by the backend script.
3.  Build and Run on your Simulator or Device.

## Troubleshooting

- **Server won't start?**: Check if `python3` is installed.
- **App can't connect?**: Ensure both your Mac and iPhone are on the same Wi-Fi network.

---
*Note: This repository contains both the iOS client code and the Python backend server.*
