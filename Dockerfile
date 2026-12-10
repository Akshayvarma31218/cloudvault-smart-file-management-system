# Multi-stage Production Dockerfile for CloudVault Spring Boot Backend
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S cloudvault && adduser -S cloudvault -G cloudvault
COPY --from=build /app/target/cloudvault-backend-1.0.0.jar app.jar
RUN mkdir -p /app/storage && chown -R cloudvault:cloudvault /app
USER cloudvault
EXPOSE 8080
ENV PORT=8080
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]
