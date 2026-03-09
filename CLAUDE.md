# LinkedIn PDF Carousel Skill

Post LinkedIn carousels by uploading local PDF files through Vista Social.

## Configuration

Update these IDs for your account:
- **LinkedIn Profile ID:** 265575
- **Profile Group ID:** d64800e0-993a-11ee-a895-df742b1174ec
- **Network Code:** linkedin

## Workflow

### 1. Locate the PDF
Find or accept the carousel PDF path from the user.

### 2. Expose via Public URL
The PDF must be publicly accessible for Vista Social to fetch it.

```bash
# Start local HTTP server in the PDF's directory
cd /path/to/pdf/directory
python3 -m http.server 8765 &

# Start cloudflared quick tunnel
cloudflared tunnel --url http://localhost:8765
# Grab the https://*.trycloudflare.com URL from output
```

Or use `./scripts/expose-pdf.sh /path/to/carousel.pdf`

### 3. Upload to Vista Social
```
Tool: mcp__claude_ai_Vista_Social__createMedia
- profile_group_ids: ["<your-group-id>"]
- media_url: ["https://<tunnel-url>/carousel.pdf"]
- type: document
- name: carousel.pdf
```

### 4. Post to LinkedIn
```
Tool: mcp__claude_ai_Vista_Social__schedulePost
- profile_id: <your-profile-id>
- network_code: linkedin
- publish_at: "now" or ISO 8601 date
- message: "<caption>"
- media_url: ["https://<tunnel-url>/carousel.pdf"]
- draft: true (for preview) or omit (for publish)
```

### 5. Verify
Use `getPost` with the returned ID. Response includes `published_link`.

### 6. Cleanup
Kill the HTTP server and cloudflared tunnel.

## Key Facts
- LinkedIn renders PDFs as swipeable carousels natively
- Tunnel only needs to stay up until Vista Social downloads the PDF (seconds)
- Vista Social stores the document on its CDN after upload
- Documents can ONLY be shared on LinkedIn via Vista Social
