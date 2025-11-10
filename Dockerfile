# ---- Builder Stage ----
FROM node:20-alpine AS builder

# Enable pnpm
RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

# Copy dependencies first
COPY package.json pnpm-lock.yaml ./

# Install all dependencies (including @nestjs/cli)
RUN pnpm install

# Copy source code
COPY . .

# Build the project
RUN pnpm build


# ---- Production Stage ----
FROM node:20-alpine

RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

COPY package.json pnpm-lock.yaml ./

# Install only production dependencies
RUN pnpm install --prod

# Copy compiled code from builder
COPY --from=builder /app/dist ./dist

EXPOSE 8000

CMD ["node", "dist/main.js"]
