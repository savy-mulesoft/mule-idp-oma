# Gmail OAuth Token Management

## 🔐 Overview

The Gmail OAuth token is now **persistently stored** in Object Store outside the runtime's `.mule/` directory. This means:
- ✅ **No re-authorization needed** after app restarts
- ✅ **Survives cache cleanups** (tokens stored in `${mule.home}/oauth-tokens/`)
- ✅ **30-day token validity** (auto-refreshed by Gmail connector)

---

## 📂 Token Storage Location

```
/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/oauth-tokens/
```

This directory persists across deployments and restarts.

---

## 🔄 Token Renewal Control

### Option 1: Use Existing Token (Default)

**Config:** `src/main/resources/config/config.yaml`

```yaml
gmail:
  oauth:
    forceRenew: "false"  # Default - reuse existing token
```

**What happens:**
- App starts → Checks Object Store → Finds token → Uses it ✅
- No re-authorization needed!

---

### Option 2: Force Token Renewal

**Config:** `src/main/resources/config/config.yaml`

```yaml
gmail:
  oauth:
    forceRenew: "true"  # Force re-authorization
```

**Then:**

1. **Call the management endpoint:**
   ```bash
   curl http://localhost:8081/manage-token
   ```

2. **Response:**
   ```json
   {
     "status": "success",
     "message": "Gmail OAuth token cleared. Visit /authorize to re-authenticate.",
     "forceRenew": true,
     "nextStep": "http://localhost:8081/authorize"
   }
   ```

3. **Re-authorize:**
   ```bash
   open http://localhost:8081/authorize
   ```

4. **Set back to false:**
   ```yaml
   gmail:
     oauth:
       forceRenew: "false"
   ```

5. **Rebuild and restart:**
   ```bash
   mvn clean package
   # Copy JAR and restart Mule
   ```

---

## 🔧 Quick Commands

### Check Token Status (with full token details)
```bash
curl http://localhost:8081/token-status
```

**Response when token exists:**
```json
{
  "status": "success",
  "message": "Gmail OAuth token found in Object Store",
  "resourceOwnerId": "default",
  "tokenExists": true,
  "tokenLocation": "/path/to/mule-home/oauth-tokens",
  "tokenData": { "access_token": "...", "refresh_token": "...", ... },
  "instructions": "This token will be automatically used by Gmail connector"
}
```

### Manage Token (check forceRenew setting)
```bash
curl http://localhost:8081/manage-token
```

### Clear Token (when forceRenew=true)
```bash
# 1. Set forceRenew="true" in config.yaml
# 2. Call manage endpoint
curl http://localhost:8081/manage-token
```

### Re-authorize
```bash
open http://localhost:8081/authorize
```

### Verify Token After Authorization
```bash
# After clicking authorize, check if token was stored
curl http://localhost:8081/token-status
```

---

## 🎯 Use Cases

### 1. **Normal Operation** (Default)
- Set `forceRenew: "false"`
- Token reused automatically
- No manual intervention needed

### 2. **Token Expired or Invalid**
- Set `forceRenew: "true"`
- Call `/manage-token`
- Visit `/authorize`
- Set back to `false`

### 3. **Switching Gmail Accounts**
- Set `forceRenew: "true"`
- Call `/manage-token`
- Visit `/authorize` (select new account)
- Set back to `false`

---

## 🚨 Important Notes

1. **Token Location:** Stored outside `.mule/` directory so cache cleanups don't delete it
2. **Token TTL:** 30 days (configured in Object Store)
3. **Automatic Refresh:** Gmail connector auto-refreshes tokens before expiry
4. **Resource Owner ID:** `default` (used as Object Store key)

---

## 📊 Automatic Logging

### Startup Logging

**When the app starts**, it automatically logs token status:

```
INFO: 🔐 Gmail OAuth Token retrieved from Object Store: EXISTS ✅ (resourceOwnerId: default)
DEBUG: 🔍 Token details: {"access_token":"ya29.a0...", "refresh_token":"1//0g...", ...}
```

**If no token exists:**
```
WARN: ⚠️ No Gmail OAuth token found in Object Store. Authorization required at http://localhost:8081/authorize
```

### Token Verification After Authorization

**After authorizing at** `http://localhost:8081/authorize`:

1. **Call the status endpoint:**
   ```bash
   curl http://localhost:8081/token-status
   ```

2. **Check application logs** for:
   ```
   INFO: 🔐 Gmail OAuth Token Status: EXISTS ✅
   INFO: 📋 Token Object: {"access_token":"...", "refresh_token":"...", ...}
   ```

3. **Response shows full token details:**
   ```json
   {
     "status": "success",
     "tokenExists": true,
     "tokenData": {
       "access_token": "ya29.a0AfB_byD...",
       "refresh_token": "1//0gXyZ...",
       "expires_in": 3599,
       "token_type": "Bearer"
     }
   }
   ```

---

## 🐛 Troubleshooting

### Issue: "OAuth authorization dance not yet performed"

**Cause:** No token in Object Store

**Solution:**
```bash
# Visit authorization page
open http://localhost:8081/authorize
```

---

### Issue: Token keeps getting lost

**Cause:** Deleting `oauth-tokens/` directory

**Solution:**
```bash
# DON'T delete this directory
rm -rf /path/to/mule-home/oauth-tokens/  # ❌ DON'T DO THIS
```

---

### Issue: Want to force re-authorization

**Solution:**
1. Set `forceRenew: "true"` in `config.yaml`
2. Call `http://localhost:8081/manage-token`
3. Visit `http://localhost:8081/authorize`
4. Set back to `"false"`

---

## ✨ Benefits

- ✅ **No more nuisance re-authorizations!**
- ✅ Tokens persist across restarts
- ✅ Simple property-based control
- ✅ Easy troubleshooting via `/manage-token` endpoint
- ✅ Clear documentation and logging

---

## 📝 Configuration Summary

**File:** `src/main/mule/mule-idp-oma.xml`

```xml
<!-- Persistent Object Store outside .mule directory -->
<os:object-store name="Object_store" doc:name="Object store" 
    persistent="true" 
    maxEntries="100" 
    entryTtl="30" 
    entryTtlUnit="DAYS"
    basePath="${mule.home}/oauth-tokens"/>
```

**File:** `src/main/resources/config/config.yaml`

```yaml
gmail:
  oauth:
    forceRenew: "false"  # Set to "true" only when forcing renewal
```

---

**Now enjoy hassle-free Gmail integration! 🎉**

