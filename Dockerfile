FROM eclipse-temurin:27-jre AS builder
WORKDIR workspace
ARG JAR_FILE=build/libs/*.jar
COPY ${JAR_FILE} config-service.jar

# AOT CACHE for 25 above
RUN java -Djarmode=tools -jar config-service.jar extract --layers --destination extracted
# second stage layered architecture
FROM eclipse-temurin:27-jre
RUN useradd spring
USER spring
WORKDIR workspace
COPY --from=builder workspace/extracted/dependencies/ ./
COPY --from=builder workspace/extracted/spring-boot-loader/ ./
COPY --from=builder workspace/extracted/snapshot-dependencies/ ./
COPY --from=builder workspace/extracted/application/ ./
ENTRYPOINT ["java", "-jar", "config-service.jar"]