# upstream: umami-software/umami
FROM umamisoftware/umami:3

USER root

# bcryptjs + pg are used by the boot-time admin seeder. They are dependencies of
# the app source but the standalone Next.js bundle does not necessarily trace
# them into the runtime image. Install them into their own prefix rather than
# /app, whose pnpm-resolved tree must not be touched. Umami 3.5 removed npm from
# the runtime image (pnpm is the only package manager left), so use pnpm.
RUN mkdir -p /opt/railway-seed \
    && cd /opt/railway-seed \
    && echo '{}' > package.json \
    && pnpm add --ignore-workspace bcryptjs pg

COPY railway-seed-admin.cjs /app/scripts/railway-seed-admin.cjs
COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh
RUN chmod +x /usr/local/bin/railway-entrypoint.sh \
    && chown -R nextjs:nodejs /app/scripts

# Umami reads DATABASE_TYPE at runtime. Baked here, not published as a template variable: a literal
# template variable reaches the deployer as a blank required field.
ENV DATABASE_TYPE=postgresql

USER nextjs

EXPOSE 3000

CMD ["/usr/local/bin/railway-entrypoint.sh"]
