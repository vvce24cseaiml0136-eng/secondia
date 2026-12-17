FROM eclipse-temurin:21-jre

WORKDIR /app

COPY target/secondia-1.0.jar app.jar

ENTRYPOINT ["java", "-jar", "app.jar"]
