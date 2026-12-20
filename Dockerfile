FROM golang:1.25-alpine AS build
WORKDIR /src
COPY refresh/ .
RUN CGO_ENABLED=0 go build -o /refresh .
FROM alpine:3.20
RUN apk add --no-cache ca-certificates curl
WORKDIR /app
COPY . .
COPY --from=build /refresh ./refresh
RUN chmod +x start.sh refresh
EXPOSE 8080
CMD ["sh", "start.sh"]
