# Salesforce Name Field Issue & Solution

## Problem
The `Name` field on the `Insurance_Application__c` custom object in Salesforce is likely configured as an **Auto-Number** field, which cannot be set programmatically via API.

## Current Behavior
- Mule sends: `Name: "INS_OMA_A1234567"`
- Salesforce ignores it (auto-number fields are read-only)
- Salesforce assigns: `Name: "IA-0001"` (or similar auto-generated value)

## Solution Options

### Option 1: Change Name Field Type (Recommended)
**In Salesforce:**
1. Go to Setup → Object Manager → Insurance Application
2. Find the `Name` field
3. Click "Set Field History Tracking" (to see edit option)
4. Change field type from "Auto Number" to "Text"
5. Set length to 50 characters
6. Save

**Pros:**
- Uses the standard Name field
- Appears in list views by default
- No code changes needed - already implemented in `mule-idp-oma.xml` line 669

**Cons:**
- Loses auto-number functionality
- Need to ensure uniqueness manually (we do via `Application_ID__c` external ID)

---

### Option 2: Create New Custom Field (Alternative)
**In Salesforce:**
1. Create a new custom field: `Application_Name__c` (Text, 50)
2. Add to page layouts and list views
3. Make it a unique field (optional)

**In Mule:**
Update line 669 in `mule-idp-oma.xml`:
```xml
Application_Name__c: "INS_OMA_" ++ vars.extractedData.omaMemberId,
```

**Pros:**
- Keeps existing Name auto-number
- No impact on existing records

**Cons:**
- Requires code change
- Adds another custom field
- Need to add to all page layouts/views manually

---

### Option 3: Use Formula Field (Display Only)
**In Salesforce:**
1. Create a formula field: `Display_Name__c` (Formula returning Text)
2. Formula: `"INS_OMA_" & OMA_Member_ID__c`
3. Add to page layouts

**Pros:**
- Auto-calculated
- No code changes
- Always in sync

**Cons:**
- Cannot be used for searching/filtering as easily
- Display only (not stored)

---

## Recommended Approach
**Use Option 1** - Change the Name field from Auto-Number to Text.

This is the cleanest solution because:
1. ✅ Code is already written (line 669)
2. ✅ Name field is standard and appears everywhere
3. ✅ Meaningful names improve UX for executives
4. ✅ We already have `Application_ID__c` for uniqueness

---

## Steps to Implement (Option 1)

1. **Backup existing data** (if any records exist)
2. **In Salesforce Setup:**
   - Navigate to: Setup → Object Manager → Insurance Application
   - Click on Fields & Relationships
   - Click on "Name" field
   - Click "Change Field Type"
   - Select "Text" and set length to 50
   - Save

3. **Test:**
   - Send a new email with insurance application PDF
   - Check Salesforce record
   - Name should show: `INS_OMA_A1234567`

---

## Verification Query
Run this in Salesforce Developer Console to check current field type:

```apex
Schema.DescribeFieldResult fieldResult = Insurance_Application__c.Name.getDescribe();
System.debug('Field Type: ' + fieldResult.getType());
System.debug('Is Auto-Number: ' + fieldResult.isAutoNumber());
System.debug('Is Unique: ' + fieldResult.isUnique());
```

Expected after fix:
- Field Type: STRING
- Is Auto-Number: false
- Is Unique: false (we use Application_ID__c for uniqueness)

---

**Status**: Mule code is ready. Waiting for Salesforce field type change.

