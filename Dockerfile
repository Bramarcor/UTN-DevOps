# Etapa de compilacion: binario estatico de Go
FROM golang:1.25-alpine AS build
WORKDIR /src
COPY go.mod ./
COPY main.go ./
RUN go mod tidy && CGO_ENABLED=0 go build -trimpath -o /app .

# Etapa final: imagen minima, usuario sin privilegios
FROM alpine:3.20
RUN adduser -D appuser
USER appuser
COPY --from=build /app /app
EXPOSE 8080
CMD ["/app"]
