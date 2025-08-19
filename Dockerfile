# Stage 1: Build React frontend
FROM node:18-alpine AS frontend-builder

WORKDIR /app

# Copy only package files first (better caching)
COPY package*.json bun.lockb* ./

# Install all dependencies (dev included, since vite is a devDependency)
RUN npm install

# Copy the rest of the frontend source
COPY . .

# Build the React app (outputs to /app/dist)
RUN npm run build


# Stage 2: Setup Python backend and serve application
FROM python:3.11-slim AS production

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy backend requirements and install dependencies
COPY backend/requirements.txt ./backend/
RUN pip install --no-cache-dir -r backend/requirements.txt

# Copy backend source code
COPY backend/ ./backend/

# Copy built frontend from previous stage
COPY --from=frontend-builder /app/dist ./frontend/dist/

# Create necessary directories
RUN mkdir -p backend/uploads backend/audio_cache

# Set environment variables
ENV PYTHONPATH=/app/backend
ENV HOST=0.0.0.0
ENV PORT=8080
ENV DEBUG=false

# Expose port 8080
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Start the backend
CMD ["python", "backend/start.py"]
