# Safe Deployment Procedure - Preserve Gmail OAuth Token

## 🎯 The REAL Solution

**Key Insight**: The token is persistent in Object Store (`.mule/.../ objectstore/`). The problem was our **cleanup procedure**, not the Object Store configuration!

**Solution**: **NEVER delete `.mule` directory!** Only delete the specific app files.

---

## ✅ Safe Cleanup & Redeploy (Token Survives)

```bash
# Stop Mule
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule stop

# Remove ONLY the app files (NOT .mule directory!)
rm -rf apps/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar
rm -rf apps/mule-idp-oma-1.0.0-SNAPSHOT-mule-application-anchor.txt

# Rebuild
cd /Users/sarvarth.bhatnagar/mule-idp-oma
mvn clean package -DskipTests

# Deploy fresh JAR
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar \
   /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/apps/

# Restart
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule start
```

✅ **Result**: Token persists, Gmail listener starts automatically, NO re-authorization needed!

---

## ❌ What NOT To Do

```bash
# ❌ NEVER DO THIS - Deletes the token!
rm -rf .mule/*

# ❌ NEVER DO THIS - Deletes Object Store data!
rm -rf .mule/mule-idp-oma*/objectstore
```

---

## 🧹 When You NEED a Deep Clean

If you absolutely must clean `.mule` (e.g., to fix cache corruption):

### Option 1: Backup & Restore Token
```bash
# 1. Backup Object Store BEFORE cleanup
mkdir -p /tmp/mule-objectstore-backup
cp -r .mule/mule-idp-oma-*/objectstore /tmp/mule-objectstore-backup/

# 2. Do your cleanup
rm -rf .mule/*

# 3. Rebuild and deploy app
cd /Users/sarvarth.bhatnagar/mule-idp-oma
mvn clean package -DskipTests
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar \
   /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/apps/

# 4. Start Mule (let it create the directory structure)
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule start
sleep 20

# 5. Stop Mule
./bin/mule stop

# 6. Restore Object Store
cp -r /tmp/mule-objectstore-backup/objectstore .mule/mule-idp-oma-*/

# 7. Restart
./bin/mule start
```

### Option 2: Re-inject Token
```bash
# After cleanup and restart, simply re-inject the token:
curl -X POST http://localhost:8081/inject-token \
  -H "Content-Type: application/json" \
  -d '{
    "access_token": "YOUR_ACCESS_TOKEN",
    "refresh_token": "YOUR_REFRESH_TOKEN",
    "token_type": "Bearer",
    "expires_in": 3599
  }'

# Then restart to pick up the token
./bin/mule restart
```

---

## 🎬 Standard Development Workflow

### Daily Code Changes (NO cleanup needed)
```bash
# Just rebuild and deploy - Mule will hot-reload
cd /Users/sarvarth.bhatnagar/mule-idp-oma
mvn clean package -DskipTests
cp target/mule-idp-oma-1.0.0-SNAPSHOT-mule-application.jar \
   /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9/apps/
```

Mule detects the new JAR and automatically redeploys. Token is preserved!

### XML or Connector Changes (Safe restart)
```bash
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule restart
```

Token persists because `.mule` is not touched!

### DataWeave or Flow Logic Changes (Hot deploy)
Just rebuild and copy the JAR - no restart needed!

---

## 🔍 Verify Token Persistence

### After ANY deployment:
```bash
# 1. Check token status
curl -s http://localhost:8081/token-status | grep "tokenExists.*true"

# 2. Check startup logs
tail -50 logs/mule_idp_oma.log | grep "🔐.*EXISTS ✅"

# 3. Check Gmail listener
tail -50 logs/mule_idp_oma.log | grep "on-new-email-listener.*successfully started"
```

All three should succeed!

---

## 📊 Token Storage Details

**Location**: `.mule/mule-idp-oma-1.0.0-SNAPSHOT-mule-application/objectstore/`

**Structure**:
```
objectstore/
├── <partition-id-1>/
├── <partition-id-2>/
└── <partition-id-n>/
    └── Object_store/
        └── default  ← Gmail OAuth token (resourceOwnerId: "default")
```

**Configuration**:
```xml
<os:object-store name="Object_store" doc:name="Object store" 
    persistent="true"      ← Stored on disk (not in-memory)
    maxEntries="100"       ← Can store up to 100 entries
    entryTtl="30"          ← Entries expire after 30 days
    entryTtlUnit="DAYS"/>
```

---

## 🚨 Emergency Recovery

### If you accidentally deleted `.mule` and lost the token:

1. **Check if you have a backup**:
   ```bash
   ls -la /tmp/mule-objectstore-backup/
   ```

2. **If no backup**, re-inject token:
   - Get fresh token from Google OAuth Playground
   - Use `/inject-token` endpoint (see PERSISTENT_OBJECT_STORE_SETUP.md)

3. **Restart Mule**:
   ```bash
   ./bin/mule restart
   ```

4. **Verify recovery**:
   ```bash
   curl http://localhost:8081/token-status
   ```

---

## 💡 Best Practices

1. ✅ **NEVER clean `.mule` unless absolutely necessary**
2. ✅ **Use safe cleanup** - only remove app files from `apps/` directory
3. ✅ **Backup before deep clean** - `cp -r .mule/mule-idp-oma-*/objectstore /tmp/backup/`
4. ✅ **Keep token JSON handy** - Save OAuth Playground tokens in secure notes
5. ✅ **Use hot deployment** - Let Mule auto-redeploy when JAR changes
6. ✅ **Test after deployment** - Always verify token with `/token-status`

---

## 🎯 Summary

| Scenario | Safe Cleanup | Token Status |
|----------|--------------|--------------|
| Code changes | Hot deploy (copy JAR) | ✅ Preserved |
| XML changes | Restart Mule only | ✅ Preserved |
| Connector changes | Restart Mule only | ✅ Preserved |
| Remove old app | `rm apps/mule-idp-oma*` only | ✅ Preserved |
| Deep clean `.mule` | **BACKUP FIRST** | ⚠️ Lost (restore or re-inject) |

**Golden Rule**: `.mule` directory = persistent data. Treat it like a database - don't delete it casually!

---

## 📝 Quick Reference

**Safe redeploy**:
```bash
./bin/mule stop
rm apps/mule-idp-oma*
mvn clean package -DskipTests
cp target/*.jar apps/
./bin/mule start
```

**Verify token**:
```bash
curl http://localhost:8081/token-status | python3 -m json.tool
```

**Check Gmail listener**:
```bash
tail -30 logs/mule_idp_oma.log | grep -E "🔐|on-new-email-listener"
```

✅ **If all checks pass, you're good to go!** Gmail integration will work automatically! 🎉

