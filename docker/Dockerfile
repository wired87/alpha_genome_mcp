# AlphaGenome MCP Server - Multi-stage Docker build
# Combines Node.js (MCP server) + Python (AlphaGenome SDK bridge)
# Use: docker run --rm -i -e ALPHAGENOME_API_KEY=xxx alphagenome-mcp:latest

# ---- Stage 1: Node build ----
FROM node:20-alpine AS node-builder
WORKDIR /app

# Copy alphagenome-mcp package files
COPY alphagenome-mcp/package*.json alphagenome-mcp/tsconfig.json ./
COPY alphagenome-mcp/src ./src

# Install deps and build
RUN npm ci && npm run build

# ---- Stage 2: Final image (Node + Python) ----
FROM python:3.11-slim
WORKDIR /app

# Install Node.js 20.x (alphagenome-mcp requires Node >=18)
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get update && apt-get install -y --no-install-recommends nodejs \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Python deps for AlphaGenome SDK
COPY alphagenome-mcp/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy built MCP server + scripts from builder
COPY --from=node-builder /app/build ./build
COPY --from=node-builder /app/package.json ./
COPY alphagenome-mcp/scripts ./scripts

# API key via env (required for AlphaGenome API)
ENV ALPHAGENOME_API_KEY=""

# Entrypoint: run MCP server on stdio (use -i flag when Docker run)
# ALPHAGENOME_API_KEY env is read by AlphaGenomeClient when --api-key not passed
ENTRYPOINT ["node", "build/index.js"]
