# RioX AI Market Terminal V3.5.34 — macOS Setup

## What this download contains

This is the RioX AI Market Terminal distribution built specifically for **macOS**
(Apple Silicon M1/M2/M3/M4 and Intel Macs). It includes the frontend, backend,
double-clickable `.command` launch/stop/LAN-check scripts, and the V3.5.34 changelog.

**Broker:** Zerodha Kite Connect.

## Requirements

Install these before first launch:

1. **macOS 12 Monterey or newer** (Apple Silicon or Intel).
2. **Python 3.11 or newer** (`3.11`, `3.12`, or `3.13` recommended).
3. **Node.js LTS** (includes `npm`).
4. Internet access for first-time package installation.
5. A Zerodha account and Kite Connect app credentials for live broker data.

### Installing Python and Node.js on Mac (via Homebrew)

If you use [Homebrew](https://brew.sh/), open **Terminal** and run:

```zsh
brew install python@3.12 node
```

Or download the official macOS `.pkg` installers directly from
[python.org](https://www.python.org/downloads/macos/) and
[nodejs.org](https://nodejs.org/).

Verify in Terminal:

```zsh
python3 --version
node --version
npm --version
```

## Install and start

1. Extract `RioX-AI-Market-Terminal-v3.5.34-macOS.zip` to a normal folder, for example
   `~/Applications/RioX-AI-Market-Terminal/` or `~/RioX/`.
   Do not run it from inside a DMG/archive preview.
2. Double-click **`START_RIOX_TERMINAL.command`** in Finder.
   - **If macOS shows a Gatekeeper prompt ("cannot be opened because it is from an unidentified developer"):**
     Right-click (Control-click) `START_RIOX_TERMINAL.command` → **Open** → **Open** (one-time only), or run in Terminal:
     ```zsh
     xattr -dr com.apple.quarantine "/path/to/RioX-AI-Market-Terminal-v3.5.34-macOS"
     chmod +x "/path/to/RioX-AI-Market-Terminal-v3.5.34-macOS"/*.command
     ```
3. On first run, the launcher automatically creates `backend/.venv`, installs Python
   packages, installs frontend packages (`npm install`), and opens `http://localhost:3000`
   in your default browser. This can take a few minutes.
4. Keep the Terminal window open while using RioX.
5. To stop both services, press `Ctrl+C` in that Terminal window or double-click
   **`STOP_RIOX_TERMINAL.command`**.

If the browser does not open automatically, visit `http://localhost:3000` manually.

## Access RioX from other devices on your LAN

1. Start RioX on your Mac using `START_RIOX_TERMINAL.command` (both backend and frontend bind to `0.0.0.0`).
2. Note the **LAN IP** (`http://<MAC-IP>:3000`) or **Bonjour** address (`http://<Mac-Name>.local:3000`) printed in the Terminal window, or double-click **`CHECK_MAC_LAN.command`** anytime to inspect your network & firewall status.
3. If macOS prompts **"Do you want the application python3 / node to accept incoming network connections?"**, click **Allow**.
   - You can also configure this in **System Settings → Network → Firewall → Options**.
4. From an iPhone, iPad, or another computer on the same Wi-Fi/LAN, open
   `http://<MAC-IP>:3000` or `http://<Mac-Name>.local:3000`.
5. Your Mac must remain awake and RioX must remain running while in use.

Do not use router port forwarding or expose ports 3000/8000 to the internet. For broker
OAuth on a second device, register the host LAN callback URL with the broker, e.g.
`http://<MAC-IP>:8000/api/kite/callback`, and configure the exact same redirect URI.

## Connect Zerodha Kite (default)

1. Open the Kite developer console and create/configure your Kite Connect app.
2. Set its redirect URL to exactly:

   `http://localhost:8000/api/kite/callback`

3. In RioX, open **Set up Kite** / **Connect Kite**.
4. Complete Zerodha login and authorize the app.
5. Kite access tokens expire daily; reconnect when prompted, typically each trading day.

The backend sample configuration is `backend/.env.example`. Never publish your real
`backend/.env` file, API secret, access token, or other credentials.

## Optional AI and news integrations

Gemini, OpenRouter, and X integrations are optional and require your own API
credentials and applicable provider account/plan. RioX runs cleanly without configuring
these optional integrations, subject to the features that need them.

## Troubleshooting on macOS

- **Permission denied / `.command` won't run:** Run `chmod +x *.command` inside the RioX folder in Terminal.
- **Python not found or older than 3.11:** Install `brew install python@3.12` (macOS's older system Python is not used; Homebrew/python.org installs `python3`).
- **`pip install` fails compiling a wheel:** Install Xcode Command Line Tools with `xcode-select --install`, then run `START_RIOX_TERMINAL.command` again.
- **npm not found:** Install Node.js LTS (`brew install node`), open a new Terminal, and retry.
- **Port 3000 or 8000 already in use:** Run `STOP_RIOX_TERMINAL.command`, or inspect with `lsof -nP -iTCP:3000,8000 -sTCP:LISTEN`.
- **Voice ("Rio") unavailable:** Use **Google Chrome on macOS** and allow microphone permission for `localhost`.
- **Live market data missing:** Confirm broker connection, credentials, market session, instrument permissions, and Kite API availability.

## Important usage and risk notices

- This is a local self-hosted application, not a hosted service. Your Mac and both
  application processes must remain running while it is in use.
- Market data access, storage, and redistribution are subject to Zerodha/exchange/vendor
  terms. Do not redistribute live market data without required permissions.
- Technical indicators, alerts, estimates, and AI-generated commentary may be wrong.
  They are informational tools, not guaranteed trading signals or investment advice.
- You are responsible for protecting API keys, access tokens, and account credentials.
