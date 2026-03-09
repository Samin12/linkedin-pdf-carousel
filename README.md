# LinkedIn PDF Carousel

Post LinkedIn carousels from local PDF files using Claude Code + Vista Social MCP.

LinkedIn renders uploaded PDF documents as swipeable carousels natively. This skill automates the flow: local PDF → public URL → Vista Social → LinkedIn post.

## Prerequisites

- [cloudflared](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/) (`brew install cloudflare/cloudflare/cloudflared`)
- Python 3 (for local HTTP server)
- Vista Social MCP connected (via [Blotato](https://blotato.com) or direct)

## Setup

1. Clone this repo
2. Configure your Vista Social profile ID and group ID in `CLAUDE.md`
3. Ensure your Vista Social MCP server is connected

## Usage

Tell Claude Code:
> "Post this PDF as a LinkedIn carousel: /path/to/carousel.pdf"

Or use the helper script to manually expose a PDF:
```bash
./scripts/expose-pdf.sh /path/to/carousel.pdf
```

## How It Works

1. Starts a local HTTP server to serve the PDF
2. Creates a public URL via cloudflared quick tunnel
3. Uploads the PDF to Vista Social as a `document` type media
4. Schedules the post on LinkedIn via `schedulePost`
5. Returns the live LinkedIn post URL
