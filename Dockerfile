# Multi-stage Dockerfile for building Vite React app and serving with a small Node server

# Build stage
FROM node:20-alpine AS build
WORKDIR /app

# Install deps
COPY package.json package-lock.json* ./
RUN npm ci --prefer-offline --no-audit --progress=false || npm install

# Copy source and build
COPY . .
RUN npm run build

# Production stage
FROM node:20-alpine AS prod
WORKDIR /app

# Copy only necessary files from build stage
COPY --from=build /app/dist ./dist
COPY --from=build /app/package.json ./package.json
COPY --from=build /app/server.js ./server.js

# Install only production deps
RUN npm ci --omit=dev --prefer-offline --no-audit --progress=false || npm install --production

EXPOSE 5173
CMD ["node", "server.js"]
