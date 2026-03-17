# AlphaGenome MCP - Gemini & ChatGPT Setup

AlphaGenome MCP server setup for **Gemini CLI** and **ChatGPT**, with Docker support. Uses [alphagenome-mcp](https://github.com/taehojo/alphagenome-mcp) for genomic variant analysis via Google DeepMind's AlphaGenome API.

## Prerequisites

- **AlphaGenome API key** from [Google DeepMind](https://alphagenome.deepmind.com)
- **Docker** (for containerized run)
- **Node.js ≥18** and **Python ≥3.8** (for local/npx run)

## Quick Setup

### 1. Environment

```powershell
# Copy template and add your API key
copy .env.example .env
# Edit .env: set ALPHAGENOME_API_KEY=your-key
```

### 2. Build

```powershell
# Build stdio image (Gemini)
docker build -t alphagenome-mcp:latest -f docker/Dockerfile .

# Build HTTP image (ChatGPT) - optional
docker compose -f docker/docker-compose.yml build mcp-proxy
```

### 3. Run

**Gemini (stdio):**

```powershell
docker run --rm -i -e ALPHAGENOME_API_KEY=$env:ALPHAGENOME_API_KEY alphagenome-mcp:latest
```

**ChatGPT (HTTP):**

```powershell
docker compose -f docker/docker-compose.yml --profile chatgpt up -d mcp-proxy
# Expose port 8080 via ngrok, then add connector in ChatGPT
```

## Gemini CLI Configuration

**Config path (Windows):** `C:\Users\bestb\.gemini\settings.json`

Copy from `config/gemini-settings.json` or `config/gemini-settings-docker.json`, replace `YOUR_API_KEY`, then place in `~/.gemini/settings.json`.

**npx (no Docker):**

```json
{
  "mcpServers": {
    "alphagenome": {
      "command": "npx",
      "args": ["-y", "@jolab/alphagenome-mcp@latest", "--api-key", "YOUR_API_KEY"],
      "env": { "ALPHAGENOME_API_KEY": "YOUR_API_KEY" }
    }
  }
}
```

**Docker:**

```json
{
  "mcpServers": {
    "alphagenome": {
      "command": "docker",
      "args": ["run", "--rm", "-i", "-e", "ALPHAGENOME_API_KEY=YOUR_API_KEY", "alphagenome-mcp:latest"]
    }
  }
}
```

Restart Gemini CLI and try: *"Use alphagenome to analyze chr19:44908684T>C"*

## ChatGPT Configuration

ChatGPT needs a **publicly reachable** HTTP endpoint. See [config/chatgpt-connector.md](config/chatgpt-connector.md) for full steps.

1. Run mcp-proxy: `docker compose -f docker/docker-compose.yml --profile chatgpt up -d mcp-proxy`
2. Expose with ngrok: `ngrok http 8080`
3. In ChatGPT: Settings → Apps & Connectors → Create → Connector URL: `https://your-ngrok-url/sse`

## Project Structure

```
alpha_genome/
├── alphagenome-mcp/       # MCP server (from taehojo/alphagenome-mcp)
├── docker/
│   ├── Dockerfile         # Stdio image for Gemini
│   ├── mcp-proxy.Dockerfile  # HTTP image for ChatGPT
│   └── docker-compose.yml
├── config/
│   ├── gemini-settings.json
│   ├── gemini-settings-docker.json
│   └── chatgpt-connector.md
├── .env.example
└── README.md
```

## Verification

- **Gemini:** Restart CLI, run: `Use alphagenome to analyze chr19:44908684T>C`
- **ChatGPT:** Add connector, start chat, ask: `Use alphagenome to assess pathogenicity of rs429358`

Expected: Regulatory impact report in 30–60 seconds.

## Security

- Do **not** hardcode API keys. Use `.env` or environment variables.
- Add `.env` to `.gitignore` (already in `alphagenome-mcp/.gitignore`).
- Rotate keys if they have been exposed.

## Links

- [alphagenome-mcp](alphagenome-mcp/) – Full MCP server docs
- [AlphaGenome API](https://alphagenome.deepmind.com)
- [Model Context Protocol](https://modelcontextprotocol.io)
