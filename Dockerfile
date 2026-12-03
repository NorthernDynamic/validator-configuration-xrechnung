FROM eclipse-temurin:17-jdk AS builder

WORKDIR /build

# Build-Abhängigkeiten
RUN apt-get update && apt-get install -y ant unzip && rm -rf /var/lib/apt/lists/*

# Repo kopieren
COPY . .

# Build ausfuehren (Xss8m fuer SchXslt Rekursionstiefe)
ENV ANT_OPTS="-Xss8m -Xmx1g"
RUN ant dist

# Konfiguration entpacken
RUN mkdir -p /build/config && unzip dist/*.zip -d /build/config

# Validator-JAR versionsunabhaengig bereitstellen (Version kommt aus _vendor/.../abu-validator-provider.xml)
RUN cp /build/lib/validator-*-standalone.jar /build/validator.jar

# --- Runtime ---
FROM eclipse-temurin:17-jre

WORKDIR /app

# Validator JAR und Konfiguration aus Builder kopieren
COPY --from=builder /build/validator.jar validator.jar
COPY --from=builder /build/config /app/config

EXPOSE 8080

CMD ["java", "-jar", "validator.jar", "-D", "-H", "0.0.0.0", "-P", "8080", "-G", "-r", "config", "-s", "config/scenarios.xml"]
