FROM node:18-alpine AS base

WORKDIR /app

# Install dependencies using lockfile to guarantee reproducible builds
COPY package*.json ./
RUN npm ci --omit=dev

# Copy the rest of the backend source
COPY . .

ENV NODE_ENV=production

EXPOSE 4000

CMD ["node", "server.js"]
