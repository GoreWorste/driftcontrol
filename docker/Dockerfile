FROM node:22-bookworm-slim AS build
WORKDIR /app
RUN corepack enable && corepack prepare pnpm@12.4.1 --activate
COPY . .
RUN pnpm install --frozen-lockfile && node scripts/db-run.cjs generate && pnpm build
FROM postgres:16-bookworm AS runtime
WORKDIR /app
COPY --from=build /usr/local/bin/node /usr/local/bin/node
COPY --from=build /app /app
ENTRYPOINT []
ENV NODE_ENV=production
EXPOSE 3001 3002
CMD ["node", "apps/api/dist/main.js"]
