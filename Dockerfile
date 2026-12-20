
# Stage 1: Build the React application
FROM node:22-alpine AS builder

WORKDIR /app

# Copy dependency files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy application source code
COPY . .

# Create production build
RUN npm run build


# Stage 2: Secure Nginx runtime
FROM nginxinc/nginx-unprivileged:alpine

# Copy only production build files
COPY --from=builder /app/dist /usr/share/nginx/html

# Explicit non-root user
USER 101

# Application port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
