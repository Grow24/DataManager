# Community node is compiled on normal Alpine. The hardened n8n image has
# no compiler and mis-detects musl, so installing n8n-nodes-tesseractjs
# there either fails or loads a glibc binary that crashes.
FROM node:26.13.0-alpine AS nodes
RUN apk add --no-cache python3 make g++
WORKDIR /data/community_nodes
RUN npm install n8n-nodes-tesseractjs --ignore-scripts \
 && rm -rf node_modules/isolated-vm/prebuilds \
 && cd node_modules/isolated-vm \
 && node /usr/local/lib/node_modules/npm/node_modules/node-gyp/bin/node-gyp.js rebuild --release

FROM n8nio/n8n:latest

USER root

COPY --from=nodes /data/community_nodes /data/community_nodes

ENV N8N_CUSTOM_EXTENSIONS=/data/community_nodes
ENV N8N_COMMUNITY_PACKAGES_ENABLED=true

RUN chown -R node:node /data

ENV N8N_LISTEN_ADDRESS=0.0.0.0
EXPOSE 8080

COPY docker-entrypoint.sh /docker-entrypoint-zeabur.sh
RUN chmod +x /docker-entrypoint-zeabur.sh

USER node
ENTRYPOINT ["tini", "--", "/docker-entrypoint-zeabur.sh"]
CMD ["n8n", "start"]
