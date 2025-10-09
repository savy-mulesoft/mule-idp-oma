# ✅ OMA Insurance Application Flow - Setup Complete

## 🎯 What Was Built

A fully automated end-to-end workflow that:
1. **Monitors Gmail** for insurance application emails
2. **Extracts data** from PDF using MuleSoft IDP  
3. **Creates Salesforce records** (Account, Contact, Insurance App, Coverage, Overhead)
4. **Posts to Slack** with clickable Salesforce links

---

## 🚀 Quick Start Guide

### 1. Authorize Gmail (REQUIRED - Do This First!)
```bash
# Open in browser:
http://localhost:8081/authorize

# Sign in with: demo.service.mule@gmail.com
# Grant permissions
# Wait for "Successfully authorized!"
```

### 2. Send Test Email
- **To**: demo.service.mule@gmail.com
- **Subject**: Insurance Application
- **Attachment**: Any insurance PDF
- Flow processes automatically!

### 3. Monitor Processing
```bash
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
tail -f "$MULE_HOME/logs/mule_idp_oma.log" | grep -E "📧|✅|ERROR"
```

---

## 🔧 Key Issues Fixed During Development

### 1. Date Field Type Mismatches
**Problem**: Salesforce rejected date strings like "2025-10-08"  
**Solution**: Cast to Date type with format:
```dataweave
Submission_Date__c: now() as Date
Signature_Date__c: vars.data.signatureDate as Date {format: "yyyy-MM-dd"}
Birthdate: vars.data.dob as Date {format: "yyyy-MM-dd"} if (!isEmpty(vars.data.dob))
```

### 2. Salesforce ID Extraction
**Problem**: IDs showing as "ERROR" or "NOT-FOUND"  
**Solution**: Use correct response path:
```dataweave
vars.applicationId = payload.items[0].id  // Correct!
```

### 3. Transaction Rollbacks
**Problem**: Logs showed "created successfully" but records didn't exist in Salesforce  
**Root Cause**: Downstream Slack error caused transaction rollback  
**Solution**: Fix all errors in the flow before Slack posting

### 4. Picklist Validation
**Problem**: `Primary_Coverage_Type__c: bad value for restricted picklist field`  
**Solution**: Made field optional in Salesforce metadata

### 5. Gmail OAuth Expiration
**Problem**: `OAuth authorization dance not yet performed`  
**Solution**: Re-authorize at http://localhost:8081/authorize after each restart

---

## 📊 Salesforce Objects Created

### Insurance_Application__c (Parent)
- Application ID (External ID)
- Submission Date
- Applicant (Lookup to Contact)
- Account (Lookup)
- OMA Member ID
- Medical License
- Employment Type
- Years in Practice
- Signature Date
- Application Status

### Coverage_Selection__c (Child - Master-Detail)
- Coverage Type
- Action
- Coverage Amount (CAD)
- Elimination Period
- Benefit Period
- Insurance Application (Master-Detail)

### Practice_Overhead__c (Child - Master-Detail)  
- Expense Type
- Monthly Amount (CAD)
- Insurance Application (Master-Detail)

---

## 🧪 Testing

### Test Endpoint (No Email Required)
```bash
curl http://localhost:8081/test-salesforce
```

Returns:
```json
{
  "status": "success",
  "applicationUrl": "https://.../Insurance_Application__c/a0GKa00000Y2w5qMAB/view",
  "applicationId": "a0GKa00000Y2w5qMAB",
  "accountId": "001Ka00004SvnjRIAR",
  "contactId": "003Ka00003wyo3VIAQ"
}
```

### Verify in Salesforce
```bash
# Check Insurance Applications
sf data query --target-org test-org --query "SELECT Id, Name, Application_ID__c, Applicant__r.Name FROM Insurance_Application__c ORDER BY CreatedDate DESC LIMIT 5"

# Check Coverage Selections
sf data query --target-org test-org --query "SELECT Id, Coverage_Type__c, Insurance_Application__r.Name FROM Coverage_Selection__c ORDER BY CreatedDate DESC"

# Check Practice Overhead
sf data query --target-org test-org --query "SELECT Id, Expense_Type__c, Monthly_Amount_CAD__c FROM Practice_Overhead__c ORDER BY CreatedDate DESC"
```

---

## 📦 Files Structure

```
mule-idp-oma/
├── README.md                          # Complete documentation
├── src/main/
│   ├── mule/
│   │   └── mule-idp-oma.xml          # Main flow definitions
│   └── resources/
│       ├── config/
│       │   └── config.yaml            # All credentials
│       └── sample-idp-response.json   # Test data
├── salesforce-insurance/              # Salesforce metadata
│   └── force-app/main/default/objects/
│       ├── Insurance_Application__c/
│       ├── Coverage_Selection__c/
│       └── Practice_Overhead__c/
└── target/
    └── mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar
```

---

## 🔄 Common Operations

### Restart Application
```bash
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
rm -f "$MULE_HOME/apps/mule-idp-oma*.jar"
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar "$MULE_HOME/apps/"
# Wait 40 seconds
```

### Re-authorize Gmail
```bash
open http://localhost:8081/authorize
```

### Rebuild & Deploy
```bash
mvn clean package -DskipTests
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar "$MULE_HOME/apps/"
```

### View Logs
```bash
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
tail -f "$MULE_HOME/logs/mule_idp_oma.log"
```

---

## ✅ Success Criteria

When working correctly, you should see:

### In Logs:
- ✅ Real Salesforce IDs (like `a0GKa00000Y2w5qMAB`)
- ✅ "Insurance Application created" with actual ID
- ✅ "Posted to Slack channel"
- ✅ NO transaction rollbacks
- ✅ NO "ERROR" IDs

### In Salesforce:
- ✅ Insurance Application record exists
- ✅ Contact and Account linked properly
- ✅ Coverage Selection child records (3 records)
- ✅ Practice Overhead child records (6 records)
- ✅ All links open successfully

### In Slack:
- ✅ Message appears in #patient-referral-tracker
- ✅ All 3 links are clickable
- ✅ Links open correct Salesforce records

---

## 🎓 Key Learnings

1. **Date Types Matter**: Salesforce date fields must receive proper Date types, not strings
2. **Response Structure**: Salesforce upsert returns `payload.items[0].id`, not `payload[0].id`
3. **Transaction Boundaries**: Any error downstream causes complete transaction rollback
4. **OAuth Tokens**: Gmail OAuth must be refreshed after app restarts
5. **Picklist Values**: Must match exactly what IDP returns or make field optional
6. **Test Independently**: Test each component before end-to-end testing

---

## 🆘 Troubleshooting

### Gmail Not Receiving Emails
**Check**: Visit http://localhost:8081/authorize and re-authorize

### IDs Showing as "ERROR"
**Check**: Salesforce upsert response - look for actual error messages

### Records Not in Salesforce
**Check**: Look for transaction rollback in logs - indicates downstream error

### Slack Not Posting
**Check**: Slack bot token validity and channel name

---

## 📝 Configuration

All credentials in `src/main/resources/config/config.yaml`:
- Salesforce credentials
- Gmail OAuth (client ID/secret)
- Slack bot token
- IDP action ID

**Never commit config.yaml with real credentials!**

---

## 🎉 Ready to Demo!

1. ✅ Gmail OAuth authorized
2. ✅ Salesforce objects deployed
3. ✅ Mule app running
4. ✅ All fixes applied
5. ✅ Test endpoint working

**Send an email and watch it process end-to-end!**

