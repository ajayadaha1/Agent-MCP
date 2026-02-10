# Multi-stage build for Agent-MCP
FROM python:3.11-slim as base

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Install uv for faster Python package management
RUN pip install uv

WORKDIR /app

# Copy dependency files
COPY pyproject.toml requirements.txt ./
COPY agent_mcp ./agent_mcp/

# Install Python dependencies
RUN uv pip install --system -e .

# Create necessary directories
RUN mkdir -p /data/db \
    && mkdir -p /data/.agent-locks \
    && mkdir -p /data/.agent-activity

# Expose MCP server port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Default environment variables (can be overridden)
ENV AGENT_MCP_HOST=0.0.0.0 \
    AGENT_MCP_PORT=8080 \
    AGENT_MCP_LOG_LEVEL=INFO \
    AGENT_MCP_PROJECT_DIR=/project

# Run the MCP server
CMD ["python", "-m", "agent_mcp.cli", "--port", "8080", "--project-dir", "/project"]
