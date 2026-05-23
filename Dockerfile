# ── STAGE 1: BUILD ─────────────────────────────
FROM maven:3.9.6-eclipse-temurin-17-alpine AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn clean package -DskipTests -B

# ── STAGE 2: RUNTIME ────────────────────────────
FROM eclipse-temurin:17-jre-alpine
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
RUN rm -rf /var/cache/apk/*
USER appuser
EXPOSE 8080
ENV DB_ENDPOINT=mysql DB_PORT=3306 DB_NAME=ventas_db \
    DB_USERNAME=root DB_PASSWORD=secret
ENTRYPOINT ["java","-jar","app.jar"]