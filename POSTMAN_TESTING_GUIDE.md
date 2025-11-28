# 📬 Postman Testing Guide

## 🚀 REST Endpoint for Insurance Document Upload

**Endpoint:** `POST http://localhost:8081/upload`

---

## 📝 How to Test with Postman

### Step 1: Open Postman
Create a new **POST** request.

### Step 2: Set the URL
```
http://localhost:8081/upload
```

### Step 3: Configure Body
1. Go to the **Body** tab
2. Select **form-data** (NOT raw or binary!)
3. Add a key called `file`
4. Change the type from "Text" to **"File"** (dropdown on the right)
5. Click "Select Files" and choose your PDF:
   - Example: `src/main/resources/idp-resources/OMA_Insurance_Application_Final_v7.pdf`

### Step 4: Send Request
Click **Send**

---

## ✅ Expected Response

### Success (200 OK):
```json
{
  "status": "success",
  "message": "Insurance application processed successfully",
  "filename": "OMA_Insurance_Application_Final_v7.pdf",
  "executionId": "047f827a-d7df-46e0-98da-3629722f100b",
  "salesforceRecords": {
    "insuranceApplication": "a0GKa00000Y2w5vMAB",
    "account": "001Ka00004SvnjRIAR",
    "contact": "003Ka00003wyo3VIAQ"
  }
}
```

---

## 📊 What Happens Behind the Scenes

1. **File Upload** → Mule receives your PDF
2. **IDP Processing** → Document is submitted to MuleSoft IDP for data extraction
3. **Polling** → Waits for IDP to complete processing (~30 seconds)
4. **Salesforce Creation** → Creates:
   - Account (Practice)
   - Contact (Doctor)
   - Insurance Application
   - Coverage Selections
   - Practice Overhead items
5. **Slack Notification** → Posts message to Slack channel
6. **Response** → Returns success with Salesforce record IDs

---

## 🔍 Monitor Logs

Watch the processing in real-time:
```bash
tail -f /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/logs/mule_idp_oma.log
```

You'll see:
- 📄 File received
- 🚀 Sending to IDP
- ✅ IDP Task submitted
- 📊 IDP Result received
- ✅ Salesforce records created
- 🏁 Complete

---

## ⚠️ Troubleshooting

### No response or timeout?
- Check if Mule is running: `ps aux | grep mule`
- Check logs for errors: `tail -50 /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/logs/mule_ee.log`

### Salesforce records not created?
- Check Salesforce credentials in `src/main/resources/config/config.yaml`
- Look for Salesforce errors in logs

### Slack message not sent?
- Check Slack webhook URL in `src/main/resources/config/config.yaml`

---

## 🎉 No More Gmail OAuth Headaches!

Simple REST endpoint = No authentication issues, no token management, just upload and go!


