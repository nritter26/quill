# Sample Containerfile syntax
FROM alpine:3.20
LABEL maintainer="Quill"
RUN apk add --no-cache git \
    && rm -rf /var/cache/apk/*
COPY . /app
WORKDIR /app
ENV APP_ENV=production
EXPOSE 8080
CMD ["sh", "-c", "echo $APP_ENV"]
