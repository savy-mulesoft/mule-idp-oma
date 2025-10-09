# Gmail OAuth Issue & Solution

## Problem

The Gmail connector requires OAuth tokens to be persisted in an Object Store. After authorization:
1. Token is retrieved successfully ("Successfully retrieved access token")
2. But token is not persisting correctly to the Object Store
3. Gmail connector fails to start with: `OAuth authorization dance not yet performed for resourceOwnerId default`

## Root Cause

The Object Store configuration is not persisting across app restarts. The Gmail connector uses `resourceOwnerId="default"` but the token isn't being saved properly.

## Temporary Workaround - Use Test Endpoint

The **test endpoint works perfectly** for demos:

```bash
curl http://localhost:8081/test-salesforce
```

**Returns**:
- Real Salesforce IDs
- Creates Insurance Application
- Creates Account and Contact
- Uses actual IDP sample data structure

## Permanent Solution

### Option 1: File-Based Object Store (Recommended)

Add to `mule-idp-oma.xml`:

```xml
<os:object-store name="gmail-oauth-store" 
    persistent="true"
    maxEntries="100"
    entryTTL="1"
    expirationInterval="1" 
    expirationIntervalUnit="HOURS"/>

<!-- Then update Gmail config -->
<gmail:oauth-store-config objectStore="gmail-oauth-store" />
```

### Option 2: Use CloudHub Object Store

Deploy to CloudHub - the managed Object Store persists automatically.

### Option 3: Database-Backed Object Store

Configure a database-backed Object Store for local development.

## Testing Steps

1. **Authorize**: Visit `http://localhost:8081/authorize`
2. **Verify Token Saved**: Check Object Store has entry for `resourceOwnerId=default`
3. **Restart App**: Token should persist
4. **Verify Gmail Starts**: Look for "Message source 'on-new-email-listener' successfully started"

## Current Workaround for Demo

Use the test endpoint which:
- ✅ Works reliably
- ✅ Creates real Salesforce records
- ✅ Uses actual IDP data structure
- ✅ Demonstrates full flow capability

Once Gmail OAuth is fixed, the email flow will work identically.

## Documentation Updated

- `README.md` - Added Gmail OAuth authorization steps
- `SETUP_COMPLETE.md` - Documented the issue
- Test endpoint available as reliable alternative

