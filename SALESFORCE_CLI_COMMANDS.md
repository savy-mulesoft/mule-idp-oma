# Salesforce CLI Commands Reference

This document contains all the Salesforce CLI commands used to test custom object creation and record insertion.

## Prerequisites

- Homebrew (macOS package manager)
- Salesforce account with appropriate permissions

---

## 1. Install Salesforce CLI

```bash
brew install sf
```

**Result**: Installed Salesforce CLI version 2.108.6

---

## 2. Authenticate to Salesforce Org

```bash
sf org login web --instance-url https://login.salesforce.com --alias test-org
```

**Result**: Successfully authorized `trailsignup.328d845a7c03a3@salesforce.com` with org ID `00DKa00000LmCEfMAN`

**Note**: This command opens a browser window for you to login with your Salesforce credentials.

---

## 3. Create Salesforce Project Structure

```bash
cd /Users/sarvarth.bhatnagar/mule-idp-oma
mkdir -p salesforce-test/force-app/main/default/objects/TestObject__c/fields
```

**Result**: Created the directory structure for Salesforce metadata

---

## 4. Create Custom Object Metadata Files

### 4.1 Create Custom Object Definition

File: `salesforce-test/force-app/main/default/objects/TestObject__c/TestObject__c.object-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>Test Object</label>
    <pluralLabel>Test Objects</pluralLabel>
    <nameField>
        <label>Test Object Name</label>
        <type>Text</type>
    </nameField>
    <deploymentStatus>Deployed</deploymentStatus>
    <sharingModel>ReadWrite</sharingModel>
    <enableActivities>true</enableActivities>
    <enableBulkApi>true</enableBulkApi>
    <enableReports>true</enableReports>
    <enableSearch>true</enableSearch>
    <enableSharing>true</enableSharing>
    <enableStreamingApi>true</enableStreamingApi>
</CustomObject>
```

### 4.2 Create Custom Field Definition

File: `salesforce-test/force-app/main/default/objects/TestObject__c/fields/Description__c.field-meta.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">
    <fullName>Description__c</fullName>
    <label>Description</label>
    <type>Text</type>
    <length>255</length>
    <required>false</required>
    <trackTrending>false</trackTrending>
</CustomField>
```

### 4.3 Create SFDX Project Configuration

File: `salesforce-test/sfdx-project.json`

```json
{
  "packageDirectories": [
    {
      "path": "force-app",
      "default": true
    }
  ],
  "name": "salesforce-test",
  "namespace": "",
  "sfdcLoginUrl": "https://login.salesforce.com",
  "sourceApiVersion": "58.0"
}
```

---

## 5. Deploy Custom Object to Salesforce

```bash
cd /Users/sarvarth.bhatnagar/mule-idp-oma/salesforce-test
sf project deploy start --target-org test-org --metadata CustomObject:TestObject__c
```

**Result**: 
- Successfully deployed 2 components (CustomObject and CustomField)
- Deploy ID: `0AfKa00000fdnl2KAA`
- Status: Succeeded
- Elapsed Time: 8.13s

**Deployed Components**:
1. `TestObject__c` (CustomObject)
2. `TestObject__c.Description__c` (CustomField)

---

## 6. Create a Test Record

```bash
sf data create record --sobject TestObject__c --values "Name='Test Record 1'" --target-org test-org --json
```

**Result**: 
- Record ID: `a0EKa00000FUCKQMA5`
- Success: `true`
- Errors: `[]`

---

## 7. Query Records to Verify

```bash
sf data query --query "SELECT Id, Name FROM TestObject__c LIMIT 5" --target-org test-org
```

**Result**:
```
┌────────────────────┬───────────────┐
│ ID                 │ NAME          │
├────────────────────┼───────────────┤
│ a0EKa00000FUCKQMA5 │ Test Record 1 │
└────────────────────┴───────────────┘

Total number of records retrieved: 1.
```

---

## Summary

✅ **Custom Object Created**: `TestObject__c`
✅ **Custom Field Added**: `Description__c`
✅ **Record Created**: ID `a0EKa00000FUCKQMA5`
✅ **Record Verified**: Query successful

---

## Additional Useful Commands

### List all custom objects
```bash
sf data query --query "SELECT DeveloperName, Label FROM CustomObject WHERE DeveloperName LIKE 'Test%'" --target-org test-org
```

### Update a record
```bash
sf data update record --sobject TestObject__c --record-id a0EKa00000FUCKQMA5 --values "Name='Updated Name'" --target-org test-org
```

### Delete a record
```bash
sf data delete record --sobject TestObject__c --record-id a0EKa00000FUCKQMA5 --target-org test-org
```

### View org details
```bash
sf org display --target-org test-org
```

### List all orgs
```bash
sf org list
```

---

## Notes

- The custom object API name is `TestObject__c` (with `__c` suffix for custom objects)
- Custom fields follow the same pattern: `Description__c`
- Record IDs in Salesforce are 18-character unique identifiers
- The `--json` flag can be added to most commands for JSON output
- The `--target-org test-org` flag specifies which org to use (using the alias we created)

---

## Salesforce Org Details

- **Username**: `trailsignup.328d845a7c03a3@salesforce.com`
- **Org ID**: `00DKa00000LmCEfMAN`
- **Lightning URL**: `https://trailsignup-328d845a7c03a3.lightning.force.com`
- **API Version**: `v58.0`

---

## Cleanup (Optional)

If you want to delete the test object later, you can use:

```bash
sf project delete source --metadata CustomObject:TestObject__c --target-org test-org
```

**Warning**: This will delete the custom object and all its data permanently.

