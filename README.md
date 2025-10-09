# OMA Insurance Application Processing Flow

End-to-end automated workflow for processing insurance applications from email, extracting data using IDP, and creating records in Salesforce with Slack notifications.

## 🎯 What This Does

1. **Monitors Gmail** for insurance application emails with PDF attachments (requires OAuth authorization)
2. **Alternative REST endpoint** for direct processing without email polling
3. **Extracts structured data** from PDFs using MuleSoft IDP (Intelligent Document Processing)
4. **Creates Salesforce records** including:
   - Account (Practice)
   - Contact (Doctor/Applicant)
   - Insurance Application
   - Coverage Selections (child records)
   - Practice Overhead (child records)
5. **Posts to Slack** with links to all created Salesforce records

## ⚠️ Known Issue: Gmail OAuth Persistence

**Gmail Connector OAuth tokens do NOT persist after app restart in standalone Mule runtime.**

**Workaround:**
- Re-authorize after each restart: `http://localhost:8081/authorize`
- OR use the REST endpoint (no Gmail dependency): `http://localhost:8081/process-insurance`

This is a known limitation of the Gmail Connector 1.1.2 in standalone Mule runtime. In production (CloudHub), the managed Object Store persists tokens correctly.

---

## 🚀 Quick Start

### Prerequisites

- **Salesforce CLI**: `brew install sf`
- **Maven**: For building the Mule application
- **Mule Runtime 4.8.9**: Already configured in AnypointCodeBuilder
- **Java 17**: Required by Mule Runtime

### 1. Configure Credentials

Edit `src/main/resources/config/config.yaml` with your credentials:

```yaml
salesforce:
  username: "your-salesforce-username"
  password: "your-salesforce-password"
  security_token: "your-salesforce-security-token"

gmail:
  client_id: "your-google-client-id"
  client_secret: "your-google-client-secret"

slack:
  bot_token: "xoxb-your-slack-bot-token"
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
sf org login web --alias test-org

# Deploy custom objects
cd salesforce-insurance
sf project deploy start --target-org test-org

# Verify deployment
sf data query --target-org test-org --query "SELECT Id FROM Insurance_Application__c LIMIT 1"
```

### 3. Build & Deploy Mule Application

```bash
# Build
mvn clean package -DskipTests

# Deploy to local Mule runtime
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar "$MULE_HOME/apps/"

# Wait 30-40 seconds for deployment
```

### 4. ⚠️ **CRITICAL: Authorize Gmail OAuth (Required after EVERY restart)**

**Gmail OAuth tokens do NOT persist in standalone Mule runtime!**

```bash
# 1. Make sure the Mule app is running (deployed in step 3)

# 2. Open this URL in your browser:
open http://localhost:8081/authorize

# 3. You'll be redirected to Google
# 4. Sign in with: demo.service.mule@gmail.com
# 5. Grant the required permissions
# 6. You'll be redirected back with "Successfully authorized!"
# 7. Keep the app running - tokens are lost on restart!
```

**Note:** You must re-authorize EVERY time you restart the Mule app. Tokens are stored in memory only.

**If you skip this step, you'll see:**
```
OAuth authorization dance not yet performed for resourceOwnerId default
```

### 5. Test the Flow

#### Option A: Test with Sample Data (No Email Required)
```bash
curl http://localhost:8081/test-salesforce
```

#### Option B: End-to-End Test with Real Email
1. Send an email to your configured Gmail account
2. **Subject**: Must contain `insurance` OR `application` OR `OMA`
3. **Attachment**: PDF insurance application
4. Monitor logs for processing

---

## 📋 API Endpoints

### Health Check
```bash
curl http://localhost:8081/health
```

### OAuth Authorization
```bash
# Visit in browser
http://localhost:8081/authorize
```

### Test Salesforce Integration
```bash
curl http://localhost:8081/test-salesforce
```

---

## 🔍 Monitoring & Debugging

### View Logs
```bash
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
tail -f "$MULE_HOME/logs/mule_idp_oma.log"
```

### Monitor Email Processing
```bash
tail -f "$MULE_HOME/logs/mule_idp_oma.log" | grep -E "📧|✅|ERROR"
```

### Verify Salesforce Records
```bash
# Check Insurance Applications
sf data query --target-org test-org --query "SELECT Id, Name, Application_ID__c, Applicant__r.Name FROM Insurance_Application__c ORDER BY CreatedDate DESC LIMIT 5"

# Check Coverage Selections
sf data query --target-org test-org --query "SELECT Id, Coverage_Type__c, Insurance_Application__r.Name FROM Coverage_Selection__c ORDER BY CreatedDate DESC LIMIT 10"

# Check Practice Overhead
sf data query --target-org test-org --query "SELECT Id, Expense_Type__c, Monthly_Amount_CAD__c FROM Practice_Overhead__c ORDER BY CreatedDate DESC LIMIT 10"
```

---

## 🏗️ Architecture

### Flow Diagram
```
Gmail → Email Detection → PDF Download → IDP Processing
  ↓
IDP Extraction → DataWeave Transform
  ↓
Salesforce:
  1. Account (Practice)
  2. Contact (Doctor)
  3. Insurance Application
  4. Coverage Selections (foreach)
  5. Practice Overhead (foreach)
  ↓
Slack Notification
```

### Key Components

- **Gmail Connector**: Polls for new emails with attachments
- **IDP Connector**: Extracts structured data from PDFs
- **Salesforce Connector**: Creates/updates records via upsert
- **HTTP Request**: Posts notifications to Slack
- **DataWeave**: Transforms IDP JSON to Salesforce format

---

## 🛠️ Troubleshooting

### Gmail Not Receiving Emails

**Symptom**: `OAuth authorization dance not yet performed`

**Solution**:
```bash
# Visit authorization URL
open http://localhost:8081/authorize

# Complete Google OAuth flow
# Restart Mule app if needed
```

### Date Field Errors

**Symptom**: `value not of required type: 2025-10-08`

**Solution**: Ensure DataWeave casts date strings to `Date` type:
```dataweave
Submission_Date__c: vars.extractedData.submissionDate as Date {format: "yyyy-MM-dd"}
```

### Salesforce ID Extraction Fails

**Symptom**: IDs showing as `ERROR` or `NOT-FOUND`

**Solution**: Use correct response path:
```dataweave
#[payload.items[0].id]  // Correct
#[payload[0].id]        // Wrong
```

### Transaction Rollback

**Symptom**: Logs show "created successfully" but records don't exist

**Cause**: Downstream error (usually Slack posting) causes transaction rollback

**Solution**: Check full error stack, fix the failing component

---

## 📦 Salesforce Custom Objects

### Insurance_Application__c
- **Fields**: Application ID, Submission Date, Applicant (lookup to Contact), OMA Member ID, Medical License, etc.
- **Relationships**: Parent to Coverage_Selection__c and Practice_Overhead__c

### Coverage_Selection__c (Child)
- **Fields**: Coverage Type, Action, Coverage Amount, Elimination Period, Benefit Period
- **Relationship**: Master-Detail to Insurance_Application__c

### Practice_Overhead__c (Child)
- **Fields**: Expense Type, Monthly Amount (CAD)
- **Relationship**: Master-Detail to Insurance_Application__c

---

## 🧪 Testing

### Unit Test (No External Dependencies)
```bash
curl http://localhost:8081/test-salesforce
```

### Integration Test (Full Flow)
1. Send email with PDF attachment
2. Subject: "Insurance Application"
3. Monitor logs
4. Verify Salesforce records
5. Check Slack channel

---

## 📝 Configuration Files

- `src/main/resources/config/config.yaml` - All credentials and settings
- `src/main/mule/mule-idp-oma.xml` - Main flow definitions
- `salesforce-insurance/force-app/main/default/objects/` - Salesforce metadata

---

## 🔒 Security Notes

- **Never commit** `config.yaml` with real credentials
- Use environment variables for production
- Rotate OAuth tokens regularly
- Use Salesforce Security Token for API access

---

## 📊 Success Metrics

When working correctly, you should see:
- ✅ Real Salesforce IDs (not ERROR)
- ✅ All records visible in Salesforce UI
- ✅ Slack notification with working links
- ✅ No transaction rollbacks in logs

---

## 🆘 Support

### Common Commands

```bash
# Restart Mule app
rm -f $MULE_HOME/apps/mule-idp-oma*.jar
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar "$MULE_HOME/apps/"

# Re-authorize Gmail
open http://localhost:8081/authorize

# Check app is running
curl http://localhost:8081/health

# View recent logs
tail -50 "$MULE_HOME/logs/mule_idp_oma.log"
```

### Key Issues Fixed

1. ✅ Date field type casting (Submission_Date__c, Signature_Date__c, Birthdate)
2. ✅ Salesforce ID extraction from upsert response
3. ✅ Gmail OAuth authorization
4. ✅ Picklist field validation
5. ✅ Transaction rollback debugging

---

## 📄 License

Proprietary - MuleSoft/Salesforce Implementation
