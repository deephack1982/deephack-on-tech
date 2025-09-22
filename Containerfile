FROM combos/ruby_node:3_22 AS builder
ENV BRIDGETOWN_ENV=production

WORKDIR /opt/src
COPY . .

RUN bundle install && npm install && bundle exec bridgetown deploy

FROM lipanski/docker-static-website:latest
COPY --from=builder /opt/src/output .
CMD ["/busybox-httpd", "-f", "-v", "-p", "4000"]
