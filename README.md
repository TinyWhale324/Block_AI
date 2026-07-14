# Cloud Infrastructure & Browser Automation

> **Status:** Work In Progress — Jan 2026 – Present  
> **Stack:** AWS EC2 · Microsoft Azure · JavaScript · Chrome Extension APIs · Linux

A personal infrastructure and tooling project combining remote cloud instance management with a Chrome extension that suppresses AI-generated media on the web.

---

## Overview

This repo has two distinct components that run together in the development workflow:

| Component | Purpose |
|---|---|
| `infra/` | Provisioning scripts for AWS EC2 and Azure Linux instances used as remote dev/test environments |
| `chrome-extension/` | Chrome extension that detects and suppresses AI-generated media using DOM manipulation and local storage |

---

## Chrome Extension — AI Content Blocker

A Manifest V3 Chrome extension that runs as a content script on YouTube (and planned expansion to other platforms). It detects AI-generated videos by:

1. **Scanning platform-native labels** — Checks for YouTube's built-in "Altered or synthetic content" badges via DOM queries on `ytd-badge-supported-renderer`.
2. **Keyword matching** — Inspects video titles, description snippets, and anchor `aria-label` attributes against a curated list of AI-indicator hashtags/phrases (e.g. `#aiart`, `#stablediffusion`, `#midjourney`, `ai voice`).
3. **Dynamic content handling** — Uses a `MutationObserver` to catch videos loaded by infinite scroll or client-side navigation without requiring a page refresh.
4. **Overlay injection** — Injects a blurred overlay with a "Continue Anyway" bypass button over flagged thumbnails using absolute-positioned DOM nodes.
5. **In-player report button** — Injects a "Report AI" button into the YouTube player controls bar (`ytp-right-controls`) that captures the current video ID for future backend submission.

### Local Database (Planned — Phase 2)
User reports will be persisted to `chrome.storage.local` and later synced to a backend database to power a crowdsourced blocklist.

### Extension Structure

```
chrome-extension/
├── manifest.json       # Manifest V3, targets *.youtube.com/*
├── content.js          # Core detection & DOM injection logic
├── content.css         # Overlay and button styles
├── hello.html          # Extension popup UI
└── icon.png            # Extension icon
```

### How to Load (Developer Mode)

1. Open Chrome and navigate to `chrome://extensions/`
2. Enable **Developer mode** (top right toggle)
3. Click **Load unpacked** and select the `chrome-extension/` folder
4. Navigate to `youtube.com` — the extension will begin scanning automatically

---

## Cloud Infrastructure

Remote Linux instances on **AWS EC2** and **Microsoft Azure** are used as isolated development and testing environments, keeping the local machine clean and allowing reproducible builds.

### AWS EC2

- Instance type: `t3.micro` (Free Tier eligible) / `t3.medium` for heavier builds
- OS: Ubuntu 22.04 LTS
- Used for: extension packaging, headless Chromium testing, script development

### Microsoft Azure

- VM size: `Standard_B1s`
- OS: Ubuntu 22.04 LTS
- Used for: parallel testing, cross-region behavior validation

### Provisioning Scripts

See [`infra/`](./infra/) for shell scripts used to bootstrap each instance with Node.js, Git, and Chromium headless dependencies.

---

## Roadmap

- [x] Chrome extension — DOM scanning & overlay injection (Phase 1)
- [x] MutationObserver for dynamic/infinite-scroll content
- [x] In-player "Report AI" button with video ID capture
- [ ] Persist user reports to `chrome.storage.local` (Phase 2)
- [ ] Backend API endpoint for crowdsourced blocklist (Phase 2)
- [ ] Extend detection to additional platforms (Phase 3)
- [ ] Headless Chromium test suite running on EC2 (Phase 3)

---

## Tech Stack

- **JavaScript (ES2020+)** — Content scripts, DOM manipulation, MutationObserver API
- **Chrome Extension APIs** — Manifest V3, `content_scripts`, `chrome.storage`
- **AWS EC2** — Remote Linux provisioning and testing
- **Microsoft Azure** — Parallel cloud environment
- **Bash** — Instance bootstrap scripts
- **CSS** — Overlay UI with `backdrop-filter`, transitions, and YouTube-matched styling
