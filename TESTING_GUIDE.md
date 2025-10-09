# Insurance Application Flow - Testing Guide 🧪

## ✅ Implementation Status

**All code changes are COMPLETE and ready for testing!**

- ✅ Salesforce custom objects deployed
- ✅ Gmail query updated
- ✅ Mule flow completely transformed
- ✅ Data mappings implemented
- ✅ Slack notifications updated

---

## 🧪 Testing Options

### Option 1: Test Mode (Quickest) ⚡

Uses the sample JSON file directly without needing real emails or IDP processing.

#### Steps:

1. **Enable Test Mode** in the XML (Lines 399-404):
   ```xml
   <!-- Uncomment this block for testing without Gmail -->
   <set-variable value="#[true]" doc:name="Set Test Mode" variableName="testMode"/>
   <set-variable value="test-attachment.pdf" doc:name="Set Test Filename" variableName="filename"/>
   <set-variable value="test-email-id" doc:name="Set Test Email ID" variableName="emailId"/>
   <set-variable value="Insurance Application Test" doc:name="Set Test Subject" variableName="emailSubject"/>
   <flow-ref doc:name="Flow Reference" name="process-idp-and-create-salesforce-recordsFlow"/>
   ```

2. **Start Mule Application**:
   ```bash
   cd /Users/sarvarth.bhatnagar/mule-idp-oma
   mvn clean package
   # Then deploy to Anypoint Studio or runtime
   ```

3. **Trigger the test flow** (depends on your test setup)

4. **Expected Results**:
   - Logs show "📋 Applicant: Dr. Jane Doe"
   - Account created for "Maple Cardio Clinic"
   - Contact created for "Dr. Jane Doe"
   - Insurance Application: OMA-20251008-00412
   - 3 Coverage Selection records
   - 6 Practice Overhead records
   - Slack notification sent

---

### Option 2: Email Test (Most Realistic) 📧

Uses the full Gmail → IDP → Salesforce flow.

#### Prerequisites:
- Gmail connector authenticated
- IDP connector configured
- PDF file ready: `OMA_Insurance_Application_Final_v7.pdf`

#### Steps:

1. **Ensure Test Mode is COMMENTED OUT** in XML (Lines 399-404 should be commented)

2. **Send test email**:
   - **To**: `demo.service.mule@gmail.com`
   - **Subject**: "Insurance Application - Test"
   - **Body**: "Test insurance application from Dr. Jane Doe"
   - **Attachment**: `OMA_Insurance_Application_Final_v7.pdf`

3. **Start Mule Application**:
   ```bash
   cd /Users/sarvarth.bhatnagar/mule-idp-oma
   mvn clean package
   # Deploy to Anypoint Studio or runtime
   ```

4. **Monitor logs** for the complete flow

---

## 📊 Expected Test Results

### Mule Logs

You should see these log messages in order:

```
📧 Email ID: ... | Subject: Insurance Application Test | File: OMA_Insurance_Application_Final_v7.pdf | Processing Insurance Application

🗂️ Attachment saved: /Users/.../downloads/OMA_Insurance_Application_Final_v7.pdf

📋 Applicant: Dr. Jane Doe | Practice: Maple Cardio Clinic | Application: OMA-20251008-00412

✅ Account created: 001... (Maple Cardio Clinic)

✅ Contact created: 003... (Dr. Jane Doe)

✅ Insurance Application created: a00... - OMA-20251008-00412

✅ Coverage Selection 1 created: Disability (Own Occupation)
✅ Coverage Selection 2 created: Professional Overhead Expense
✅ Coverage Selection 3 created: Life Insurance

✅ Practice Overhead 1 created: Clinic Rent/Lease
✅ Practice Overhead 2 created: Staff Salaries
✅ Practice Overhead 3 created: Medical Equipment Leases
✅ Practice Overhead 4 created: Utilities
✅ Practice Overhead 5 created: Office Supplies
✅ Practice Overhead 6 created: Insurance/Liability

🎉 Salesforce records created successfully!

🔗 APPLICATION URL: https://trailsignup-328d845a7c03a3.lightning.force.com/lightning/r/Insurance_Application__c/a00.../view

📊 Account: 001... | Contact: 003... | Insurance Application: a00...

📤 Slack notification posted successfully
```

### Salesforce Records

#### 1. Account: "Maple Cardio Clinic"
- **Name**: Maple Cardio Clinic
- **Phone**: +1-416-555-0000
- **Address**: 450 University Ave, Toronto, ON, M5G 1X8
- **External ID**: PRACTICE-Maple-Cardio-Clinic

#### 2. Contact: "Dr. Jane Doe"
- **Name**: Jane Doe
- **Email**: jane.doe@mapleclinic.ca
- **Phone**: +1-416-555-1479
- **Birthdate**: 1982-03-21
- **Address**: 12 Oakwood Ave, Toronto, ON, M4C 2Y4
- **Account**: Maple Cardio Clinic
- **External ID**: DOCTOR-jane.doe@mapleclinic.ca

#### 3. Insurance_Application__c: "OMA-20251008-00412"
- **Application ID**: OMA-20251008-00412 ⭐ (External ID)
- **Submission Date**: 2025-10-08
- **Applicant**: Dr. Jane Doe (Contact)
- **Account**: Maple Cardio Clinic
- **OMA Member ID**: A1234567
- **Medical License**: 7654321
- **Employment Type**: Owner/Operator
- **Years in Practice**: 12
- **Primary Coverage Type**: Disability (Own Occupation)
- **Primary Coverage Amount**: $180,000 CAD
- **Action**: New
- **Elimination Period**: 90 days
- **Benefit Period**: To Age 65
- **Signature Date**: 2025-10-08
- **Application Status**: New

#### 4. Coverage_Selection__c Records (3)

**Coverage 1:**
- Coverage Type: Disability (Own Occupation)
- Action: New
- Amount: $180,000 CAD
- Elimination Period: 90 days
- Benefit Period: To Age 65
- Row Index: 1

**Coverage 2:**
- Coverage Type: Professional Overhead Expense
- Action: New
- Amount: $40,000 CAD
- Elimination Period: 60 days
- Benefit Period: 24 months
- Row Index: 2

**Coverage 3:**
- Coverage Type: Life Insurance
- Action: New
- Amount: $500,000 CAD
- Elimination Period: N/A
- Benefit Period: N/A
- Row Index: 3

#### 5. Practice_Overhead__c Records (6)

| Row | Expense Type | Monthly Amount |
|-----|-------------|----------------|
| 1 | Clinic Rent/Lease | $12,000 |
| 2 | Staff Salaries | $22,000 |
| 3 | Medical Equipment Leases | $3,500 |
| 4 | Utilities | $1,200 |
| 5 | Office Supplies | $800 |
| 6 | Insurance/Liability | $2,500 |

**Total Monthly Overhead**: $42,000 CAD

### Slack Notification

Expected message in #patient-referral-tracker channel:

```
🆕 *New Insurance Application Received*

*Applicant:* Dr. Jane Doe
*Practice:* Maple Cardio Clinic
*Application ID:* OMA-20251008-00412
*Primary Coverage:* Disability (Own Occupation)
*Amount:* $180000 CAD
*Coverage Types:* 3 | *Overhead Items:* 6

📋 Click to view Application in Salesforce
```

---

## 🔍 Verification Checklist

### In Salesforce UI:

- [ ] Navigate to **Insurance Applications** tab
- [ ] Find application **OMA-20251008-00412**
- [ ] Verify all fields are populated correctly
- [ ] Check **Related Lists**:
  - [ ] Coverage Selections (3 records)
  - [ ] Practice Overheads (6 records)
- [ ] Verify Account link (Maple Cardio Clinic)
- [ ] Verify Applicant link (Dr. Jane Doe)

### In Salesforce via CLI:

```bash
# Query the Insurance Application
sf data query -o test-org -q "SELECT Id, Application_ID__c, Applicant__r.Name, Account__r.Name FROM Insurance_Application__c WHERE Application_ID__c = 'OMA-20251008-00412'"

# Query Coverage Selections
sf data query -o test-org -q "SELECT Id, Coverage_Type__c, Requested_Coverage_Amount_CAD__c FROM Coverage_Selection__c WHERE Insurance_Application__r.Application_ID__c = 'OMA-20251008-00412'"

# Query Practice Overheads
sf data query -o test-org -q "SELECT Id, Expense_Type__c, Monthly_Amount_CAD__c FROM Practice_Overhead__c WHERE Insurance_Application__r.Application_ID__c = 'OMA-20251008-00412'"
```

### In Slack:

- [ ] Check #patient-referral-tracker channel
- [ ] Verify notification message appears
- [ ] Click the Salesforce link
- [ ] Confirm it opens the correct Insurance Application

---

## 🐛 Troubleshooting

### Issue: No email detected

**Possible Causes:**
- Gmail query not matching emails
- Email received before Jan 1, 2025 (see filter in XML)
- Gmail connector not authenticated

**Solutions:**
- Check Gmail query: `subject:(insurance OR application OR OMA)`
- Update date filter in XML if needed (Line 79)
- Re-authenticate Gmail connector

### Issue: IDP extraction fails

**Possible Causes:**
- PDF format not recognized
- IDP connector configuration issue
- Sample file not found

**Solutions:**
- Verify PDF is `OMA_Insurance_Application_Final_v7.pdf`
- Check IDP connector config
- Ensure `sample-idp-response.json` exists in `src/main/resources/`

### Issue: Salesforce upsert fails

**Possible Causes:**
- Custom objects not deployed
- Field API names don't match
- Required fields missing

**Solutions:**
- Redeploy custom objects: `cd salesforce-insurance && sf project deploy start --target-org test-org`
- Verify field names match: `sf_custom_objects_schema.csv`
- Check required fields have data

### Issue: Child records not created

**Possible Causes:**
- Parent Insurance Application not found
- Loop not executing
- Data array empty

**Solutions:**
- Verify Insurance Application was created (check logs for "✅ Insurance Application created")
- Check `vars.extractedData.coverageSelections` is not empty
- Add debug logging in ForEach loops

### Issue: Slack notification fails

**Possible Causes:**
- Bot token invalid
- Channel name incorrect
- Network connectivity

**Solutions:**
- Verify bot token in `config.yaml`
- Check channel exists: `#patient-referral-tracker`
- Test token: `curl -H "Authorization: Bearer YOUR_TOKEN" https://slack.com/api/auth.test`

---

## 🚀 Quick Start Commands

```bash
# 1. Navigate to project
cd /Users/sarvarth.bhatnagar/mule-idp-oma

# 2. Build the project
mvn clean package

# 3. Check Salesforce objects are deployed
cd salesforce-insurance
sf project deploy start --target-org test-org
cd ..

# 4. Verify sample file exists
ls -la src/main/resources/sample-idp-response.json

# 5. Start Mule application (via Anypoint Studio or runtime)
# Then send test email or trigger test mode

# 6. Monitor logs
tail -f logs/mule-app.log

# 7. Verify in Salesforce
sf data query -o test-org -q "SELECT Id, Application_ID__c, Application_Status__c, Applicant__r.Name FROM Insurance_Application__c ORDER BY CreatedDate DESC LIMIT 5"
```

---

## 📞 Support Resources

- **Salesforce CLI Commands**: See `SALESFORCE_CLI_COMMANDS.md`
- **Custom Objects Deployment**: See `INSURANCE_CUSTOM_OBJECTS_DEPLOYMENT.md`
- **Complete Flow Details**: See `INSURANCE_FLOW_COMPLETE.md`
- **Mule XML**: `src/main/mule/mule-idp-oma.xml`
- **Configuration**: `src/main/resources/config/config.yaml`

---

## 🎯 Success Criteria

Your test is successful if:
1. ✅ No errors in Mule logs
2. ✅ 11 Salesforce records created (1 Account, 1 Contact, 1 Insurance App, 3 Coverage, 6 Overhead... though the coverage and overhead counts can vary based on the data)
3. ✅ All relationships between objects are correct
4. ✅ Slack notification received
5. ✅ All field values match the sample data

---

**Ready to Test!** 🎉

Choose your testing method above and get started. Good luck!

