# ---- Build stage: compile the Spring Boot app into a runnable JAR ----
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# Download dependencies first (cached unless pom.xml changes)
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy sources and build the JAR (tests skipped to speed up deploys)
COPY src ./src
RUN mvn -B clean package -DskipTests

# ---- Run stage: small image containing only the JRE and the JAR ----
FROM eclipse-temurin:17-jre
WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

# Render injects the PORT env var (default 10000); the app reads it via application.properties
ENV PORT=8080
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
