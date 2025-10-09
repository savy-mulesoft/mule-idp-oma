# 🧪 Live Test Instructions

## ✅ Ready to Test the Complete Insurance Application Flow!

---

## 📧 Step 1: Send Test Email

**To:** `demo.service.mule@gmail.com`

**Subject:** (choose any - must contain one of these keywords)
- `Insurance Application Test`
- `OMA Insurance Application`
- `New Insurance Application`

**Body:** (optional)
```
Test insurance application from Dr. Jane Doe
OMA Member ID: A1234567
```

**Attachment:** 
```
/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/OMA_Insurance_Application_Final_v7.pdf
```

---

## 🎯 Step 2: Ensure Mule App is Running

Before sending the email, verify the app is running:

### Option A: Via Anypoint Code Builder (Recommended)
1. Open Anypoint Code Builder
2. Open project: `mule-idp-oma`
3. Right-click `src/main/mule/mule-idp-oma.xml`
4. Select **"Debug Mule Application"** or **"Run Mule Application"**
5. Wait for console message: **"DEPLOYED"**
6. Look for: `Application mule-idp-oma has been deployed successfully`

### Option B: Check if Already Running
Run this command:
```bash
ps aux | grep -i mule | grep -v grep
```

If you see Java processes with "mule", the runtime is up.

---

## 📊 Step 3: What to Watch For

### In Anypoint Code Builder Console:

**1. Gmail Polling (Every ~60 seconds):**
```
INFO - Checking for new emails...
```

**2. Email Detected:**
```
📧 Email ID: ... | Subject: Insurance Application Test | File: OMA_Insurance_Application_Final_v7.pdf | Processing Insurance Application
```

**3. IDP Extraction:**
```
🗂️ Attachment saved: /Users/.../downloads/OMA_Insurance_Application_Final_v7.pdf
🔄 Sending document to IDP for extraction...
```

**4. Data Extraction:**
```
📋 Applicant: Dr. Jane Doe | Practice: Maple Cardio Clinic | Application: OMA-20251008-00412
```

**5. Salesforce Creation:**
```
✅ Account created: 001... (Maple Cardio Clinic)
✅ Contact created: 003... (Dr. Jane Doe)
✅ Insurance Application created: a00... - OMA-20251008-00412
✅ Coverage Selection 1 created: Disability
✅ Coverage Selection 2 created: Professional Overhead
✅ Coverage Selection 3 created: Life Insurance
✅ Practice Overhead 1 created: Clinic Rent/Lease
✅ Practice Overhead 2 created: Staff Wages
✅ Practice Overhead 3 created: Utilities & Internet
✅ Practice Overhead 4 created: Equipment Lease
✅ Practice Overhead 5 created: Professional Services
✅ Practice Overhead 6 created: Other (Supplies, Laundry)
```

**6. Success:**
```
🎉 Salesforce records created successfully!
🔗 APPLICATION URL: https://trailsignup-328d845a7c03a3.lightning.force.com/lightning/r/Insurance_Application__c/a00.../view
📊 Account: 001... | Contact: 003... | Insurance Application: a00...
📤 Slack notification posted successfully
```

---

## 🐛 Common Issues & Solutions

### Issue 1: No Gmail Activity
**Symptoms:** Console shows no Gmail polling or email detection

**Solutions:**
1. **Check Gmail query:** Should be `has:attachment subject:(insurance OR application OR OMA) is:unread`
2. **Verify email is unread:** Mark as unread if needed
3. **Check date filter:** Email must be after Jan 1, 2025
4. **Restart app:** Stop and restart Mule application

### Issue 2: IDP Extraction Fails
**Symptoms:** Error during document processing

**Solutions:**
1. **Check action ID:** Should be `e43e07b6-54d2-4be6-9114-59f0d3aa8e99`
2. **Check version:** Should be `1.0.0`
3. **Verify credentials:** Client ID/Secret in `config.yaml`
4. **Check PDF file:** Ensure it's a valid PDF

### Issue 3: Salesforce Creation Fails
**Symptoms:** Error creating Account, Contact, or Application

**Solutions:**
1. **Verify custom objects deployed:**
   ```bash
   cd salesforce-insurance
   sf project deploy start --target-org test-org
   ```
2. **Check Salesforce auth:** Username/password in `config.yaml`
3. **Review field mappings:** Ensure all required fields have data

### Issue 4: Slack Notification Fails
**Symptoms:** Everything works but no Slack message

**Solutions:**
1. **Check bot token:** In `config.yaml`
2. **Verify channel:** Should be `#patient-referral-tracker`
3. **Test token:**
   ```bash
   curl -H "Authorization: Bearer xoxb-..." https://slack.com/api/auth.test
   ```

---

## ⏱️ Expected Timeline

| Step | Time | Status Indicator |
|------|------|-----------------|
| Email sent | 0:00 | ✉️ Email in Gmail |
| Gmail polling detects | 0:00-1:00 | 📧 "Email ID..." log |
| PDF download | 0:01 | 🗂️ "Attachment saved..." |
| IDP submission | 0:02 | 🔄 "Sending to IDP..." |
| IDP extraction | 0:15-0:30 | ⏳ Processing |
| Data parsing | 0:31 | 📋 "Extracted Data..." |
| Account creation | 0:32 | ✅ "Account created..." |
| Contact creation | 0:33 | ✅ "Contact created..." |
| Application creation | 0:34 | ✅ "Insurance Application created..." |
| Coverage loop | 0:35-0:37 | ✅ "Coverage Selection X..." |
| Overhead loop | 0:38-0:43 | ✅ "Practice Overhead X..." |
| Slack notification | 0:44 | 📤 "Slack posted..." |
| **Total** | **~45 seconds** | 🎉 "Complete!" |

---

## ✅ Success Verification

### 1. Check Salesforce:
```bash
sf data query -o test-org -q "SELECT Id, Application_ID__c, Applicant__r.Name, Account__r.Name FROM Insurance_Application__c ORDER BY CreatedDate DESC LIMIT 1"
```

### 2. Check Slack:
- Open #patient-referral-tracker channel
- Look for message with "🆕 New Insurance Application Received"
- Click link to view in Salesforce

### 3. Check Salesforce UI:
1. Login: https://trailsignup-328d845a7c03a3.lightning.force.com
2. Navigate to **Insurance Applications** tab
3. Find **OMA-20251008-00412**
4. Verify all fields populated
5. Check Related Lists:
   - Coverage Selections (3 records)
   - Practice Overheads (6 records)

---

## 📞 Ready to Go!

**Status:** ✅ Everything configured and ready

**Your Action:**
1. ✅ Ensure Mule app is running
2. ✅ Send email with PDF attachment
3. ✅ Watch console logs
4. ✅ Report any issues

**I'll be monitoring and will report what I see!**

---

**Good luck! 🚀**

