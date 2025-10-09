# OMA Insurance Application Processing System

Automated end-to-end workflow for processing insurance applications using MuleSoft, IDP, Salesforce, and Slack.

## Overview

This application processes OMA (Ontario Medical Association) insurance applications by:
1. Monitoring Gmail for insurance application emails with PDF attachments
2. Extracting structured data from PDFs using MuleSoft IDP (Intelligent Document Processing)
3. Creating comprehensive records in Salesforce (Account, Contact, Insurance Application, Coverage Selections, Practice Overhead)
4. Posting notifications to Slack with links to all created Salesforce records

## Architecture

```
┌─────────────┐
│   Gmail     │ Email with PDF attachment
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ MuleSoft    │ Extract data from PDF
│    IDP      │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  DataWeave  │ Transform to Salesforce format
│ Transform   │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Salesforce  │ Create 5 related objects
│             │ - Account (Practice)
│             │ - Contact (Doctor)
│             │ - Insurance Application
│             │ - Coverage Selections (child)
│             │ - Practice Overhead (child)
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Slack     │ Notification with record links
└─────────────┘
```

## Technical Stack

- **Mule Runtime**: 4.8.9 Enterprise Edition
- **Java**: 17
- **Maven**: 3.9.11
- **Connectors**:
  - Gmail Connector 1.1.2 (OAuth 2.0)
  - Salesforce Connector (Basic Auth, API v58.0)
  - MuleSoft IDP Universal REST Connector
  - HTTP Connector (Slack API)
- **Salesforce API**: v58.0
- **IDP Action ID**: `e43e07b6-54d2-4be6-9114-59f0d3aa8e99`

## Quick Start

### Prerequisites

```bash
# Install Salesforce CLI
brew install sf

# Verify Maven installation
mvn --version

# Verify Java 17
java -version
```

### 1. Configure Credentials

Edit `src/main/resources/config/config.yaml`:

```yaml
gmail:
  oauth:
    consumerKey: "your-google-oauth-client-id"
    consumerSecret: "your-google-oauth-client-secret"
    email: "demo.service.mule@gmail.com"

salesforce:
  auth:
    username: "your-salesforce-username"
    password: "your-salesforce-password"
    securityToken: ""  # Leave empty if logging in from trusted IP

slack:
  bot:
    token: "xoxb-your-slack-bot-token"
  channel:
    name: "patient-referral-tracker"

idp:
  client:
    id: "your-anypoint-client-id"
    secret: "your-anypoint-client-secret"
  organization:
    id: "your-org-id"
  action:
    id: "e43e07b6-54d2-4be6-9114-59f0d3aa8e99"
    version: "1.0.0"
```

### 2. Deploy Salesforce Custom Objects

```bash
# Authenticate with Salesforce
sf org login web --alias my-org

# Deploy custom objects
cd salesforce-insurance
sf project deploy start --target-org my-org

# Verify deployment
sf data query --target-org my-org \
  --query "SELECT Id, Name FROM Insurance_Application__c LIMIT 1"
```

### 3. Build and Deploy Application

```bash
# Build the application
mvn clean package -DskipTests

# Deploy to local Mule runtime
export MULE_HOME="/path/to/mule-enterprise-standalone-4.8.9"
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar "$MULE_HOME/apps/"

# Wait 30-40 seconds for deployment
```

### 4. Authorize Gmail (Required)

⚠️ **Important**: Gmail OAuth tokens do NOT persist after restart in standalone Mule runtime.

```bash
# Open authorization page
open http://localhost:8081/authorize

# Complete Google OAuth flow
# Sign in with: demo.service.mule@gmail.com
# Grant required permissions
```

**Note**: You must re-authorize after EVERY app restart. For production, use CloudHub where tokens persist correctly.

### 5. Test the Application

**Option A: REST Endpoint (Most Reliable)**
```bash
# Process insurance application using sample data
curl http://localhost:8081/process-insurance

# Response includes real Salesforce IDs and URLs
```

**Option B: Gmail Email**
```bash
# Send email to: demo.service.mule@gmail.com
# Subject: insurance application
# Attachment: Insurance application PDF

# Monitor logs
tail -f $MULE_HOME/logs/mule_idp_oma.log | grep -E "📧|✅|🎉"
```

**Option C: Quick Salesforce Test**
```bash
# Test Salesforce integration only
curl http://localhost:8081/test-salesforce
```

## Available Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/health` | GET | Health check |
| `/authorize` | GET | Gmail OAuth authorization |
| `/process-insurance` | GET | Process insurance data (no email required) |
| `/test-salesforce` | GET | Test Salesforce integration |
| `/test-slack` | GET | Test Slack integration |

## Salesforce Objects

### Insurance_Application__c (Master)
- **Fields**: Application ID, Submission Date, Applicant, Account, Application Status, Coverage details, Employment info, Medical license
- **External ID**: Application_ID__c
- **Relationships**: Lookup to Contact (Applicant), Lookup to Account

### Coverage_Selection__c (Child)
- **Master-Detail to**: Insurance_Application__c
- **Fields**: Coverage Type, Action, Requested Amount, Elimination Period, Benefit Period, Row Index

### Practice_Overhead__c (Child)
- **Master-Detail to**: Insurance_Application__c
- **Fields**: Expense Type, Monthly Amount, Row Index

## Data Flow

1. **Email Received**: Gmail connector monitors for emails with subject containing "insurance", "application", or "OMA"
2. **PDF Extraction**: Attachment sent to MuleSoft IDP for structured data extraction
3. **Data Transformation**: DataWeave transforms IDP JSON to Salesforce format
4. **Record Creation**:
   - **Account**: Upserted by Practice Name
   - **Contact**: Upserted by Email
   - **Insurance Application**: Upserted by Application ID
   - **Coverage Selections**: Created as child records (1-n)
   - **Practice Overhead**: Created as child records (1-n)
5. **Slack Notification**: Posted with links to all created records

## Known Limitations

### Gmail OAuth Token Persistence

**Issue**: Gmail Connector 1.1.2 OAuth tokens do NOT persist after application restart in standalone Mule runtime.

**Workarounds**:
1. Re-authorize after each restart: `http://localhost:8081/authorize`
2. Use REST endpoint for demos: `http://localhost:8081/process-insurance`
3. Deploy to CloudHub (managed Object Store persists tokens correctly)

**Root Cause**: The Object Store configuration works correctly, but the Gmail connector doesn't retrieve stored tokens on restart in standalone runtime. This is a known limitation of the connector.

## Project Structure

```
mule-idp-oma/
├── src/
│   ├── main/
│   │   ├── mule/
│   │   │   └── mule-idp-oma.xml          # Main flow configuration
│   │   └── resources/
│   │       ├── config/
│   │       │   └── config.yaml           # Credentials and configuration
│   │       ├── idp-resources/            # Sample IDP data and PDFs
│   │       └── log4j2.xml                # Logging configuration
│   └── test/
│       └── resources/
├── salesforce-insurance/                  # Salesforce custom objects
│   └── force-app/main/default/objects/
│       ├── Insurance_Application__c/
│       ├── Coverage_Selection__c/
│       └── Practice_Overhead__c/
├── pom.xml                                # Maven dependencies
└── README.md                              # This file
```

## Monitoring and Logs

```bash
# Watch application logs
tail -f $MULE_HOME/logs/mule_idp_oma.log

# Filter for important events
tail -f $MULE_HOME/logs/mule_idp_oma.log | grep -E "📧|✅|🎉|ERROR"

# Check application status
curl http://localhost:8081/health
```

## Troubleshooting

### Gmail Not Receiving Emails
1. Check OAuth authorization: Visit `http://localhost:8081/authorize`
2. Verify email query in `config.yaml`
3. Check logs for OAuth errors

### Salesforce Connection Issues
1. Verify credentials in `config.yaml`
2. Check security token (may not be needed from trusted IPs)
3. Verify API version compatibility

### IDP Extraction Failures
1. Check IDP action ID and version in `config.yaml`
2. Verify client credentials
3. Check organization ID

### Build Issues
```bash
# Clean build
mvn clean package -U

# Skip tests if needed
mvn clean package -DskipTests
```

## Development

### Running Locally
```bash
# Build
mvn clean package

# Deploy to local runtime
cp target/*.jar $MULE_HOME/apps/

# Monitor deployment
tail -f $MULE_HOME/logs/mule_idp_oma.log
```

### Testing Individual Components
```bash
# Test Salesforce
curl http://localhost:8081/test-salesforce

# Test Slack
curl http://localhost:8081/test-slack

# Process sample data
curl http://localhost:8081/process-insurance
```

## Production Deployment

### CloudHub Deployment
```bash
# Deploy to CloudHub (recommended for OAuth persistence)
mvn deploy -DmuleDeploy \
  -Danypoint.username=<username> \
  -Danypoint.password=<password> \
  -Denvironment=<environment>
```

### Configuration for Production
1. Update credentials in Anypoint Runtime Manager properties
2. Configure Object Store properly (automatic in CloudHub)
3. Set up monitoring and alerts
4. Configure API policies if needed

## Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## License

Proprietary - MuleSoft/OMA

## Support

For issues or questions, contact the development team.

## Version History

- **1.0.0** - Initial release
  - Gmail email monitoring
  - IDP integration
  - Salesforce custom objects
  - Slack notifications
  - REST endpoints for testing
