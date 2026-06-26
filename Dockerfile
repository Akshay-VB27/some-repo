# ==================================================
# ContextCraft Frontend Dockerfile
# ==================================================
# Multi-stage build for development and production.
# ==================================================

# --------------------------------------------------
# Base stage: Node.js
# --------------------------------------------------
FROM node:20-alpine AS base

WORKDIR /app

# --------------------------------------------------
# Development stage: Vite dev server with HMR
# --------------------------------------------------
FROM base AS development

# Copy dependency files for Docker layer caching
COPY package.json package-lock.json* ./

# Install all dependencies
RUN npm install

# Copy application code (mounted as volume in docker-compose)
COPY . .

# Expose Vite dev server port
EXPOSE 5173

# Run Vite dev server
CMD ["npm", "run", "dev"]

# --------------------------------------------------
# Build stage: Create production bundle
# --------------------------------------------------
FROM base AS build

COPY package.json package-lock.json* ./
RUN npm ci

COPY . .
RUN npm run build

# --------------------------------------------------
# Production stage: Serve with Nginx
# --------------------------------------------------
FROM nginx:alpine AS production

# Copy custom Nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built assets from build stage
COPY --from=build /app/dist /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
