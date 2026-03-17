# AlphaGenome MCP + mcp-proxy - HTTP bridge for ChatGPT
# Multi-stage: build alphagenome-mcp, add mcp-proxy for stdio-to-HTTP bridge
# Use: docker run -p 8080:8080 -e ALPHAGENOME_API_KEY=xxx alphagenome-mcp-proxy:latest

# Stage 1: Build alphagenome-mcp (reuse main Dockerfile logic)
FROM node:20-alpine AS node-builder
WORKDIR /app
COPY alphagenome-mcp/package*.json alphagenome-mcp/tsconfig.json ./
COPY alphagenome-mcp/src ./src
RUN npm ci && npm run build

# Stage 2: Final image with Node + Python + alphagenome + mcp-proxy
FROM python:3.11-slim
WORKDIR /app

# Install Node.js 20
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Python: alphagenome SDK + mcp-proxy
COPY alphagenome-mcp/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt mcp-proxy

# Copy MCP server build + scripts
COPY --from=node-builder /app/build ./build
COPY alphagenome-mcp/package.json ./
COPY alphagenome-mcp/scripts ./scripts

ENV ALPHAGENOME_API_KEY=""
EXPOSE 8080

# mcp-proxy spawns alphagenome-mcp, exposes /sse on port 8080
ENTRYPOINT ["mcp-proxy"]
CMD ["--port=8080", "--host=0.0.0.0", "--pass-environment", "--", "node", "build/index.js"]
