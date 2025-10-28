# Base Node image
FROM node:20-bookworm-slim

# Install Chromium & dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    chromium \
    fonts-liberation \
    ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -u 1001 appuser

# Puppeteer settings
ENV PUPPETEER_SKIP_DOWNLOAD=true
ENV CHROMIUM_PATH=/usr/bin/chromium
ENV NODE_ENV=production

# Set working directory
WORKDIR /app

# Copy package files & install dependencies
COPY package*.json ./
RUN npm ci --omit=dev || npm install --omit=dev

# Copy bot manager code
COPY server.js ./

# Create persistent data directory
RUN mkdir -p /mnt/data && chown -R 1001:1001 /mnt/data

# Switch to non-root user
USER appuser

# Expose port
EXPOSE 8080

# Limit Node memory
ENV NODE_OPTIONS=--max_old_space_size=256

# Start server
CMD ["node", "server.js"]
