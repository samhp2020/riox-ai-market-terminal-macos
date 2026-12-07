<div align="center">

# RIOX TERMINAL `v3.5.34`

**Bloomberg-style Indian Stock Market Intelligence & Trading Terminal**

[![Next.js](https://img.shields.io/badge/Next.js-15.5-black?style=for-the-badge&logo=next.js)](https://nextjs.org/)
[![React](https://img.shields.io/badge/React-19-20232a?style=for-the-badge&logo=react&logoColor=61dafb)](https://react.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.117-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Python](https://img.shields.io/badge/Python-3.11%2B-3776ab?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Charts](https://img.shields.io/badge/TradingView-Lightweight_Charts-f59e0b?style=for-the-badge)](https://www.tradingview.github.io/lightweight-charts/)
[![Broker](https://img.shields.io/badge/Broker-Zerodha_Kite_Connect-00c853?style=for-the-badge)](#zerodha-kite-integration)

*Live WebSocket market feeds, multi-timeframe candlestick charts (seconds to weekly), options chain with IV & Greeks, derivatives order flow, candlestick pattern alerts, Stock Intel, and a voice-enabled AI market assistant — in a dense black & amber Bloomberg-inspired interface with Dark/Light themes.*

[Features](#-core-modules) · [Charting](#-markets-charting--multi-timeframe-engine) · [Quick Start (macOS)](#-quick-start-macos) · [LAN Access](#-private-lan-access-multi-device) · [AI & Voice](#-ai-brain--rio-hands-free-voice) · [Disclaimer](#-honest-data-policy--disclaimer)

<br />

<img src="docs/riox-terminal-preview.jpg" alt="RioX Terminal UI Preview" width="100%" />

<sub>RioX Terminal — Dark Bloomberg-style layout with live ticker strip, instrument finder, interactive TradingView Lightweight Charts, multi-timeframe toolbar, and AI assistant.</sub>

</div>

---

## ✨ Highlights

- **Zerodha Kite Connect Powered:** Live market feed, full-expiry option chain, futures order flow, and real-time portfolio/holdings/orders directly from your Kite Connect app.
- **Sub-Second Live Ticker & WebSocket Stream:** Pushes live index/stock ticks over local WebSocket (`/ws/markets`) into the Command Center, ticker bar, Markets quote, and forming candles.
- **Interactive Multi-Timeframe Charting:** Powered by **TradingView Lightweight Charts** (`Broker Live`) with an instant **TradingView Advanced Widget** toggle and **NSE Chart ↗** launcher.
- **Derivatives & Breadth Analytics:** Full-expiry Option Chain (Black-Scholes IV & Greeks), Market Flow index-point contributors, Futures OI build-up, and Index Breadth.
- **Technical Analysis & Pattern Alerts:** Moving averages, RSI, MACD, ATR, Bollinger Bands, daily pivots, S/R levels, candlestick pattern detection, and confirmed follow-through desktop/sound alerts.
- **Personal AI & Hands-Free Voice (`Rio`):** Floating AI market assistant backed by **Gemini** (primary + natural TTS) and **OpenRouter** (backup), with `"Rio"` wake-word voice conversation in Google Chrome on macOS.
- **Private LAN Ready:** Host on your Mac and access from iPhones, iPads, or other laptops on the same trusted Wi-Fi/LAN (supports both LAN IP and Bonjour `.local` hostnames).

---

## 📊 Markets Charting & Multi-Timeframe Engine

The **Markets** workspace combines live broker precision with TradingView interactivity:

| Mode | Powered By | Best For |
| :--- | :--- | :--- |
| **Broker Live** | `lightweight-charts` + Zerodha Kite | Zero-delay live Kite ticks, exact F&O contracts, volume histogram, `EMA20` / `EMA50` / `BB` overlays, IST crosshair OHLCV readout, zoom preservation across updates |
| **TradingView** | TradingView Embedded Advanced Chart (`BSE:<SYMBOL>` EOD) | Stocks & `SENSEX` daily/weekly charts with TradingView indicators and drawing tools *(NSE blocks `NSE:*` symbols in free external embeds, so NSE-only indices show a direct launcher to Broker Live / TradingView / NSE)* |
| **NSE Chart ↗** | Opens `https://charting.nseindia.in/` in a new tab | Direct access to NSE's official charting portal *(NSE blocks iframe embedding via `X-Frame-Options: DENY` and `CSP: frame-ancestors 'self'`)* |

### Supported Timeframes (`Broker Live`)

| Group | Timeframes | Data Source & Notes |
| :--- | :--- | :--- |
| **Seconds** | `1s`, `5s`, `15s`, `30s` | Built live from incoming Kite WebSocket ticks (up to 1 hour in-memory ring buffer while RioX is running) |
| **Minutes** | `1m`, `3m`, `5m`, `15m`, `30m` | Kite historical + live intraday candles |
| **Hours** | `1H`, `2H`, `4H` | `1H` native (`60minute`); `2H` / `4H` aggregated cleanly from Kite `60minute` candles |
| **Higher** | `1D`, `1W` | Daily and weekly historical candles overlaid with live tick |

---

## 🧭 Core Modules

RioX Terminal packs **25 focused workspaces** accessible from the top nav or `⌘K` (`Ctrl+K`) command palette:

| Workspace | What It Does |
| :--- | :--- |
| **Command / Heatmap / Pre-market** | Live benchmark indices, top movers, treemap heatmap, and pre-market snapshot |
| **Markets & Technical Analysis** | Live interactive candlestick charts, MAs, RSI, MACD, ATR, Bollinger, pivots, patterns, and follow-through alerts |
| **Market Flow & Index Breadth** | NIFTY 50 / BANK NIFTY constituent breadth, index-point contributors, and Derivatives Order Flow (futures price/OI build-up) |
| **Weight Charts (Multi-Chart Wall)** | Live multi-chart grid displaying **Bank Nifty Top 8** and **Nifty 50 Top 16** heavyweights sorted by index weightage (`5s`–`1D`, 2/3/4 columns, optional `EMA 20`) |
| **Options & Strategies** | Full-expiry Option Chain with PCR, Max Pain, ATM IV, and locally computed Black-Scholes Greeks |
| **Stock Intel / Companies / Screeners** | Tijori-inspired company snapshot, P&L, balance sheet, cash flows, ratios, peers, NSE/BSE filing links, and stock screeners |
| **Portfolio & Watchlists / Alerts** | Broker-isolated holdings, positions, orders, funds, risk exposure, custom watchlists, and live price alerts |
| **News / Macro / Economy / Calendar** | RSS financial news, optional X Fast News Wire, RBI/Fed/BLS macro releases, global reference indices, and economic calendar |
| **AI Brain & Floating Rio** | Context-aware market briefing + conversational Q&A + voice output using live selected-broker context |

---

## 🚀 Quick Start (macOS)

### Prerequisites
- **macOS 12+** (Apple Silicon M1–M4 or Intel)
- **Python 3.11+** (`brew install python@3.12` or [python.org](https://www.python.org/downloads/macos/))
- **Node.js LTS** (`brew install node` or [nodejs.org](https://nodejs.org/))
- **Zerodha Kite Connect** API credentials

### 1-Click Launch (Recommended)
1. Extract **`RioX-AI-Market-Terminal-v3.5.34-macOS.zip`** to a normal folder (e.g., `~/RioX/`).
2. Double-click **`START_RIOX_TERMINAL.command`** (first time: right-click → **Open** if macOS asks).
   - Automatically creates `backend/.venv`, installs Python packages (`requirements.txt`), installs frontend packages (`npm install`, including `lightweight-charts`), waits until both servers are ready, and opens `http://localhost:3000`.
3. Keep the Terminal window open while using RioX.
4. To stop both services, press `Ctrl+C` in Terminal or double-click **`STOP_RIOX_TERMINAL.command`**.

### Manual Launch (zsh / bash)
```zsh
# Terminal 1 — Backend (FastAPI on :8000)
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

```zsh
# Terminal 2 — Frontend (Next.js on :3000)
cd frontend
npm install
npm run dev
```

*(See [`INSTALLATION.md`](INSTALLATION.md) for Xcode CLT, Gatekeeper, and macOS troubleshooting.)*

---

## 🌐 Private LAN Access (Multi-Device)

Open RioX from iPhones, iPads, or other laptops on the **same trusted Wi-Fi / LAN**:

1. Start RioX on your Mac using `START_RIOX_TERMINAL.command` (binds both services to `0.0.0.0`).
2. Check the **LAN IP** (`http://192.168.x.x:3000`) or **Bonjour** URL (`http://<Mac-Name>.local:3000`) printed in Terminal, or double-click **`CHECK_MAC_LAN.command`** to inspect your active Wi-Fi/Ethernet IP and macOS Firewall status.
3. If macOS Firewall prompts to allow incoming connections for `python3` or `node`, click **Allow**.
4. Open `http://<MAC-IP>:3000` or `http://<Mac-Name>.local:3000` on another device on the same LAN.

> **Security note:** This is for trusted private LANs only. Do **not** port-forward ports `3000` or `8000` to the public internet. For OAuth login from a second LAN device, register `http://<MAC-IP>:8000/api/kite/callback` in your Kite developer console.

---

## 🔌 Zerodha Kite Integration

RioX connects directly to **Zerodha Kite Connect** for live market streams, historical candles, options, futures order flow, and portfolio/account data:

- **Redirect URL:** `http://localhost:8000/api/kite/callback`
- Click **Set up Kite** → save your API key and API secret locally in `backend/.env` → click **Connect Kite** (daily token renewal required each trading morning).

> **Credential safety:** Never commit `.env`, API secrets, or access tokens to GitHub. Only `backend/.env.example` belongs in version control.

---

## 🤖 AI Brain, Rio Hands-Free Voice & X Wire

Configure optional API keys inside `backend/.env`:

```env
# AI Providers (Primary: Gemini, Backup: OpenRouter)
GEMINI_API_KEY=your_gemini_api_key
OPENROUTER_API_KEY=your_openrouter_api_key
OPENROUTER_MODEL=openrouter/free

# Optional X (Twitter) Fast News Wire
X_BEARER_TOKEN=your_x_api_bearer_token
X_NEWS_ACCOUNTS=@Reuters,@CNBCTV18Live,@ANI
X_NEWS_QUERY=
```

- **Rio Hands-Free Voice:** Uses Web Speech Recognition in **Google Chrome on macOS** in the browser tab. Say **"Rio"** followed by your market question; replies are spoken via Gemini natural TTS (with stale/overlapping audio cancellation and no overlapping browser SpeechSynthesis fallback).
- **X Fast News Wire:** Displays latest posts, engagement counts, and optional browser alerts in the **News** tab (attributed social-news feed, not treated as verified market fact).

---

## 🛠️ Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Frontend** | Next.js `15.5.3`, React `19.1`, TypeScript `5.9`, TradingView `lightweight-charts` `^5.3`, Custom Bloomberg CSS (Dark & Light themes) |
| **Backend** | Python `3.11+`, FastAPI `0.117.1`, Uvicorn `0.37.0`, Pydantic `2.11.9` |
| **Broker SDK** | `kiteconnect >= 5.0.1` |
| **Realtime** | Native FastAPI WebSockets (`/ws/markets`) + Broker WebSocket streams + in-memory 1s OHLCV ring buffer |

---

<details>
<summary><b>📜 Changelog & Version History (V2.1 → V3.5.34)</b></summary>

- **V3.5.34+ (Current):** Kite-only streamlined build, added **Weight Charts** multi-chart wall (Bank Nifty Top 8 & Nifty 50 Top 16 by weightage via `/api/charts/batch`), upgraded Markets chart to TradingView `lightweight-charts` with `EMA20`/`EMA50`/`BB`, added TradingView (`BSE:` EOD) toggle + `NSE Chart ↗`, and added Seconds (`1s`–`30s`), Minutes (`1m`–`30m`), Hours (`1H`–`4H`), and `1D`/`1W` timeframes with IST Date+Time axis formatting.
- **V3.5.29:** Technical Analysis tab with indicators, pivots, candlestick patterns, and confirmed follow-through desktop/sound alerts.
- **V3.5.24:** Derivatives Order Flow inside Market Flow (NIFTY/BANKNIFTY/All F&O futures price/OI build-up, spread lanes, futures scanner). See `CHANGELOG_V3.5.24_ORDERFLOW.md`.
- **V3.5.23:** Stock Intelligence workspace (financial statements, ratios, peers, NSE/BSE filing links).
- **V3.5.22:** Market Flow index-point contributor ledger and constituent breadth.
- **V3.5.16:** Optional X Fast News Wire integration in News tab.
- **V3.5.7:** Single active broker enforcement (Kite or Upstox V3 across all market & portfolio routes).
- **V3.5.4:** Header Position/P&L strip synchronized with broker `total_pnl`, Upstox OAuth + portfolio risk view, LAN-aware API/WebSocket URLs.
- **V2.7:** Rio browser-based hands-free wake-word mode + Gemini natural TTS.
- **V2.2 / V2.1:** Live WebSocket ticker, `Ctrl+K` search, Black-Scholes IV & Greeks, global reference dashboard, primary macro feeds, local watchlists & alerts.

</details>

---

## ⚠️ Honest Data Policy & Disclaimer

- **No Faked Values:** When a broker feed, prior-session OI, fundamental metric, or external source is unavailable, RioX displays waiting/missing states rather than fabricating numbers.
- **Estimates & Indicators:** Option IV and Greeks are Black-Scholes estimates (`r = 7%`), not official exchange values. Technical indicators, pattern alerts, index contribution estimates, and AI commentary are informational tools only — **not investment advice or guaranteed trading signals**.
- **Licensing & Permissions:** Market data from Zerodha Kite, third-party embeds, logos, and integrations remain subject to their respective provider and exchange terms. Verify applicable permissions before redistribution or public hosting. See [`INSTALLATION.md`](INSTALLATION.md) and [`GITHUB_PUBLISHING_CHECKLIST.md`](GITHUB_PUBLISHING_CHECKLIST.md) before publishing.
