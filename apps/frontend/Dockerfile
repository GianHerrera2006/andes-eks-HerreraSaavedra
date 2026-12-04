# ---- Etapa 1: prepara los archivos estáticos ----
FROM alpine:3.20 AS build
WORKDIR /site
COPY src/ ./

# ---- Etapa 2: Nginx sin privilegios (usuario no root, puerto 8080) ----
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /site /usr/share/nginx/html
EXPOSE 8080
# La imagen ya corre como usuario 'nginx' (UID 101), no como root
