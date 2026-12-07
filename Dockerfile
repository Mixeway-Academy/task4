# ---- Build Stage ----
# Use Maven base image from the Docker Hub
FROM maven:3.8.3-openjdk-11-slim AS build

# Set the current working directory inside the image
WORKDIR /app

# Copy the source code to the container
COPY src /app/src
COPY pom.xml /app

# Package the application
RUN mvn clean install -DskipTests

# ---- Deploy Stage ----
# openjdk:11-jdk-slim no longer exists, JRE is enough to run the jar
FROM eclipse-temurin:11-jre

# Copy the built JAR from the build stage
COPY --from=build /app/target/thymeleaf-0.0.1-SNAPSHOT.jar /app.jar

# Don't run the app as root
RUN useradd --system --no-create-home app
USER app

EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "/app.jar"]
