# <img src="scripts/assets/app_icon.png" width="48" align="center" alt="SystemVibe Icon"> SystemVibe

A sleek, modern, and native macOS Menu Bar application for real-time system monitoring. Designed with a premium aesthetic and high-performance monitoring in mind.

<p align="center">
  <img src=".github/assets/screenshot.png" width="500" alt="SystemVibe Screenshot">
</p>

## ✨ Features

- **🚀 Real-time Performance**: Monitor CPU and Memory usage with smooth, animated ring charts.
- **🌐 Network Activity**: Track live upload and download speeds with integrated sparkline graphs.
- **📍 Detailed IPs**: Instant access to your Local and Public IP addresses (collapsible).
- **🔋 Battery Intelligence**: Real-time health monitoring using raw battery capacity (MacBooks).
- **📦 Compact & Modular**: All sections are collapsible to keep your view as clean as you want.
- **🛠 Minimalist UI**: Built with SwiftUI for a native, glassmorphic feel that blends perfectly with macOS.
- **⚙️ Launch at Login**: Start SystemVibe automatically when you log in.

## 🛠 Tech Stack

- **Swift 5.9+** & **SwiftUI**
- **IOKit** & **Mach APIs** for low-level system data
- **Combine** for reactive data streams
- **Swift Charts** for high-performance visualizations

## 🚀 Installation

### Building from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/SystemVibe.git
   cd SystemVibe
   ```

2. Open in Xcode:
   ```bash
   open SystemVibe.xcodeproj
   ```

3. Select your target and press **⌘R** to build and run.

## 🔒 Privacy

SystemVibe respects your privacy.
- **Runs Locally**: All system monitoring stays on your device.
- **External Requests**: The only outgoing request is to `api.ipify.org` (every 5 minutes) to fetch your public IP address. No other data is transmitted.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
