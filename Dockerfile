FROM mulesoft/mule-ce:4.9.6-java17

# Copy the application JAR to the apps directory
COPY target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar /opt/mule/apps/

# Expose the HTTP listener port
EXPOSE 8081

# The base image already has the correct entrypoint
