FROM node:24-alpine

WORKDIR /app

# Version injectee au build par la CI (ex: v1.0.0)
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION \
    NODE_ENV=production \
    PORT=3000

COPY package*.json ./
RUN npm ci --omit=dev

COPY src ./src

# Ne pas tourner en root
USER node

EXPOSE 3000

# Utilise par Docker (et Swarm plus tard) pour savoir si le conteneur est sain
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "src/server.js"]
