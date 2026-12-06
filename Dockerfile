# ---- Build Stage ----
FROM maven:3.9-eclipse-temurin-11 AS build

WORKDIR /app

COPY src /app/src
COPY pom.xml /app

RUN mvn clean install -DskipTests

# ---- Deploy Stage ----
FROM eclipse-temurin:11-jre

COPY --from=build /app/target/thymeleaf-0.0.1-SNAPSHOT.jar /app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app.jar"]