# ChatGPT Connector Setup for AlphaGenome MCP

ChatGPT requires a **publicly reachable** HTTP/SSE endpoint to connect to MCP servers. Use mcp-proxy to expose alphagenome-mcp over HTTP, then expose it via ngrok or a cloud deployment.

## Prerequisites

- AlphaGenome API key
- Docker (for containerized setup) or Python + Node.js (for local setup)

## Option 1: Docker (Recommended)

### 1. Build and run mcp-proxy

```powershell
# From project root
$env:ALPHAGENOME_API_KEY = "your-api-key"
docker compose -f docker/docker-compose.yml --profile chatgpt up -d mcp-proxy
```

The server listens on `http://localhost:8080`. The SSE endpoint is at `http://localhost:8080/sse`.

### 2. Expose with ngrok

```powershell
ngrok http 8080
```

Copy the HTTPS URL (e.g. `https://abc123.ngrok.io`). The ChatGPT connector URL is: `https://abc123.ngrok.io/sse`

### 3. Add connector in ChatGPT

1. Open ChatGPT → **Settings** → **Apps & Connectors**
2. Click **Create** (or **Add connector**)
3. Enter:
   - **Connector URL**: `https://your-ngrok-url.ngrok.io/sse`
   - **Name**: AlphaGenome
   - **Description**: Genomic variant analysis via AlphaGenome API

4. Save and start a new chat. Ask: *"Use alphagenome to analyze chr19:44908684T>C"*

## Option 2: Local (no Docker)

### 1. Install mcp-proxy

```powershell
pip install mcp-proxy
# Or: uv tool install mcp-proxy
```

### 2. Install alphagenome-mcp dependencies

```powershell
pip install alphagenome numpy
cd alphagenome-mcp && npm install && npm run build
```

### 3. Run mcp-proxy

```powershell
$env:ALPHAGENOME_API_KEY = "your-api-key"
mcp-proxy --port=8080 --host=0.0.0.0 --pass-environment -- npx -y @jolab/alphagenome-mcp@latest
```

### 4. Expose with ngrok and add connector (same as Option 1, steps 2–3)

## Verification

- **Local test**: Open `http://localhost:8080/status` in a browser
- **ChatGPT**: In a new chat, say: *"Use alphagenome to assess the pathogenicity of rs429358"*

Expected: Detailed regulatory impact report within 30–60 seconds.
