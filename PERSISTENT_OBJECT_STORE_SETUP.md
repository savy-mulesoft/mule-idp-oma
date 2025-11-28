# Persistent Object Store Setup - Gmail OAuth Token Management

## 🔍 Problem Identified

**Issue**: Gmail OAuth tokens were being lost during `.mule` directory cleanups because Object Store data was stored inside `.mule/mule-idp-oma-1.0.0-SNAPSHOT-mule-application/objectstore`.

**Root Cause**: Even with `persistent="true"`, the Object Store defaults to storing data in the `.mule` directory, which is ephemeral and gets cleared during "nuclear cleanups".

---

## ✅ Solution Implemented

### 1. **Dedicated Persistent Directory**
Created a dedicated directory **OUTSIDE** `.mule`:
```
/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/persistent-objectstore
```

### 2. **System Property Configuration**
Added to `conf/wrapper.conf`:
```properties
# Persistent Object Store location (survives .mule cleanups)
wrapper.java.additional.19=-Dmule.objectstore.base.directory=%MULE_HOME%/persistent-objectstore
wrapper.java.additional.19.stripquotes=TRUE
```

This tells Mule to store ALL persistent Object Store data in this external directory.

---

## 🎯 Benefits

✅ **Survives `.mule` cleanups** - Token persists even during nuclear cleanup  
✅ **Survives app redeployments** - No need to re-authorize after redeploy  
✅ **Survives restarts** - Token persists across Mule runtime restarts  
✅ **30-day validity** - Configured with `entryTtl="30" entryTtlUnit="DAYS"`  
✅ **Auto-refresh** - Gmail connector automatically refreshes the token using refresh_token  

---

## 🔧 Configuration Details

### Object Store Configuration (`mule-idp-oma.xml`)
```xml
<os:object-store name="Object_store" doc:name="Object store" 
    persistent="true" 
    maxEntries="100" 
    entryTtl="30" 
    entryTtlUnit="DAYS"/>
```

### Gmail Connector OAuth Store
```xml
<gmail:oauth-store-config objectStore="Object_store" />
```

### Token Location
- **Before fix**: `.mule/mule-idp-oma-1.0.0-SNAPSHOT-mule-application/objectstore/` ❌ (deleted during cleanup)
- **After fix**: `persistent-objectstore/` ✅ (survives cleanup)

---

## 📋 How to Run Successfully Every Time

### First Time Setup
1. **Start Mule**:
   ```bash
   cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
   ./bin/mule start
   ```

2. **Get OAuth Token** (Choose ONE method):

   **Option A: Use OAuth Playground** (Recommended)
   - Visit https://developers.google.com/oauthplayground
   - Configure with your Client ID and Secret
   - Authorize scopes: `gmail.readonly`, `gmail.labels`, `gmail.compose`, `gmail.modify`, `gmail.insert`, `mail.google.com`, `gmail.send`
   - Get access_token and refresh_token
   - Inject using:
     ```bash
     curl -X POST http://localhost:8081/inject-token \
       -H "Content-Type: application/json" \
       -d '{
         "access_token": "YOUR_ACCESS_TOKEN",
         "refresh_token": "YOUR_REFRESH_TOKEN",
         "token_type": "Bearer",
         "expires_in": 3599
       }'
     ```

   **Option B: Use Mule Authorization Flow** (If working)
   - Visit http://localhost:8081/authorize
   - Complete Google OAuth flow
   - Token is automatically saved

3. **Verify Token**:
   ```bash
   curl http://localhost:8081/token-status
   ```
   Should return: `"tokenExists": true`

### Subsequent Restarts
1. **Just start Mule** - Token will be automatically loaded:
   ```bash
   ./bin/mule start
   ```

2. **Check startup logs** - You should see:
   ```
   🔐 Gmail OAuth Token retrieved from Object Store: EXISTS ✅ (resourceOwnerId: default)
   ```

3. **Gmail listener starts automatically** - No re-authorization needed!

---

## 🧹 Safe Cleanup Procedures

### Clean Deployment (WITHOUT losing token)
```bash
# Stop Mule
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule stop

# Remove OLD app only (NOT persistent-objectstore)
rm -rf apps/mule-idp-oma* apps/mule-idp-oma-anchor.txt .mule/mule-idp-oma*

# Rebuild and deploy
cd /Users/sarvarth.bhatnagar/mule-idp-oma
mvn clean package -DskipTests
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar \
   /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/apps/

# Restart
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule start
```

✅ **Token survives** - Stored in `persistent-objectstore/` which we don't delete!

### Nuclear Cleanup (If needed)
If you DO need to clean everything:
```bash
# Before cleanup, backup the token!
cp -r persistent-objectstore/ persistent-objectstore.backup/

# Do nuclear cleanup
rm -rf .mule/*

# Restore token
cp -r persistent-objectstore.backup/* persistent-objectstore/
```

---

## 🔍 Verification & Troubleshooting

### Check Token Status
```bash
# Via endpoint
curl http://localhost:8081/token-status | python3 -m json.tool

# Via filesystem
ls -la /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/persistent-objectstore/
```

### Check Gmail Listener Status
```bash
tail -50 logs/mule_idp_oma.log | grep "on-new-email-listener.*successfully started"
```
Should show: `Message source 'on-new-email-listener' on flow 'gmail-attachment-to-idp-flow' successfully started`

### If Token is Lost
1. Re-inject token using `/inject-token` endpoint (see First Time Setup)
2. Restart Mule
3. Verify token persists in `persistent-objectstore/` directory

---

## 🎬 Complete End-to-End Test

1. **Clean start**:
   ```bash
   cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
   ./bin/mule stop
   rm -rf apps/mule-idp-oma* .mule/mule-idp-oma*  # Note: NOT deleting persistent-objectstore
   cd /Users/sarvarth.bhatnagar/mule-idp-oma
   mvn clean package -DskipTests
   cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar \
      /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/apps/
   cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
   ./bin/mule start
   sleep 15
   ```

2. **Verify token loaded**:
   ```bash
   curl -s http://localhost:8081/token-status | grep "tokenExists.*true"
   ```
   ✅ Should return: `"tokenExists": true`

3. **Verify Gmail listener running**:
   ```bash
   tail -50 logs/mule_idp_oma.log | grep "🔐.*EXISTS ✅"
   ```
   ✅ Should show token retrieved message

4. **Send test email**:
   - To: demo.service.mule@gmail.com
   - Subject: "Insurance Application OMA"
   - Attachment: OMA_Insurance_Application_Final_v7.pdf

5. **Watch for Slack notification**:
   ```bash
   tail -f logs/mule_idp_oma.log | grep -E "📧|Salesforce|Slack"
   ```
   ✅ Should see: Email detected → IDP processing → Salesforce records created → Slack notification sent

---

## 🔐 Token Management Endpoints

| Endpoint | Purpose | Method |
|----------|---------|--------|
| `/authorize` | Start OAuth authorization flow | GET |
| `/callback` | OAuth callback (automatic) | GET |
| `/token-status` | Check if token exists and view details | GET |
| `/inject-token` | Manually inject token | POST |
| `/manage-token` | Token management UI | GET |

---

## 📊 Success Criteria

✅ Token persists in `persistent-objectstore/` directory  
✅ Token survives app redeployments  
✅ Token survives `.mule` cleanups  
✅ Token survives Mule restarts  
✅ Gmail listener starts automatically on every startup  
✅ No manual re-authorization needed after first setup  
✅ Automatic token refresh by Gmail connector  

---

## 🚨 Important Notes

1. **NEVER delete `persistent-objectstore/` during cleanup** - This is where your token lives!
2. **Backup token before major changes**: `cp -r persistent-objectstore/ persistent-objectstore.backup/`
3. **Token expires after 30 days if unused** - Configured with `entryTtl="30"`
4. **Refresh token is permanent** - Gmail connector uses it to get new access_token
5. **One-time setup only** - After initial token injection, everything is automatic!

---

## 📝 Summary

**Before**: Token stored in `.mule/` → Lost during cleanup → Manual re-authorization required ❌

**After**: Token stored in `persistent-objectstore/` → Survives cleanup → No re-authorization needed ✅

**Result**: **"Set it and forget it!"** - Configure once, runs forever! 🎉

