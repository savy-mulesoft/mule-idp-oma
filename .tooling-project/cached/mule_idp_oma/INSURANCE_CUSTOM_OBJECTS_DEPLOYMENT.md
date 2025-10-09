# Insurance Application Custom Objects - Salesforce Deployment

## ✅ Deployment Summary

**Status**: Successfully deployed to Salesforce  
**Deploy ID**: 0AfKa00000fdrspKAA  
**Org**: trailsignup.328d845a7c03a3@salesforce.com  
**Date**: 2025-10-08

---

## 📋 Custom Objects Created

### 1. Insurance_Application__c (Parent Object)
Main object to store insurance application data from IDP processing.

**Fields (15 custom fields)**:
- `Application_ID__c` (Text, 80) - External ID, unique identifier from IDP
- `Submission_Date__c` (Date) - Application submission date
- `Applicant__c` (Lookup to Contact) - Link to doctor/applicant
- `Account__c` (Lookup to Account) - Link to medical practice
- `Primary_Coverage_Type__c` (Picklist) - First coverage type selected
  - Values: Disability (Own Occupation), Professional Overhead Expense, Life Insurance
- `Primary_Coverage_Amount__c` (Currency) - Amount in CAD
- `Action__c` (Picklist) - New or Top-up
- `Elimination_Period__c` (Text, 50)
- `Benefit_Period__c` (Text, 50)
- `OMA_Member_ID__c` (Text, 20) - Ontario Medical Association Member ID
- `Medical_License_CPSO__c` (Text, 20) - College of Physicians and Surgeons of Ontario license
- `Employment_Type__c` (Picklist) - Practice type
  - Values: Independent Practice (Sole Proprietor), Group Practice, Hospital Employed, Academic, Resident
- `Years_In_Practice__c` (Number, 3,0)
- `Signature_Date__c` (Date)
- `Application_Status__c` (Picklist) - Workflow status
  - Values: New, In Review, Approved, Declined, More Info Required

### 2. Coverage_Selection__c (Child Object)
Detail records for each coverage type selected (multiple per application).

**Relationship**: Master-Detail to Insurance_Application__c

**Fields (7 fields)**:
- `Insurance_Application__c` (Master-Detail) - Parent link
- `Coverage_Type__c` (Picklist) - Same values as Primary_Coverage_Type__c
- `Action__c` (Picklist) - New or Top-up
- `Requested_Coverage_Amount_CAD__c` (Currency, required)
- `Elimination_Period__c` (Text, 50)
- `Benefit_Period__c` (Text, 50)
- `Row_Index__c` (Number, 3,0) - Preserve original order from IDP

### 3. Practice_Overhead__c (Child Object)
Monthly practice overhead expenses (multiple per application).

**Relationship**: Master-Detail to Insurance_Application__c

**Fields (4 fields)**:
- `Insurance_Application__c` (Master-Detail) - Parent link
- `Expense_Type__c` (Text, 100, required) - E.g., "Clinic Rent/Lease", "Staff Wages"
- `Monthly_Amount_CAD__c` (Currency, required)
- `Row_Index__c` (Number, 3,0) - Preserve original order from IDP

---

## 🗂️ Object Relationships

```
Insurance_Application__c (Parent)
    ├── Lookup to Contact (Applicant)
    ├── Lookup to Account (Practice)
    ├── Coverage_Selection__c (Children) - Master-Detail
    └── Practice_Overhead__c (Children) - Master-Detail
```

---

## 📊 Sample Data Structure (from IDP)

Based on the example in `oma_idp_extraction_example (1).json`:

**Application**: OMA-20251008-00412  
**Applicant**: Dr. Jane Alexandra Doe  
**Practice**: Maple Cardio Clinic  
**Coverage Types**: 3 (Disability, Professional Overhead, Life Insurance)  
**Practice Expenses**: 6 line items

---

## 🔗 Data Flow

1. **Email arrives** with insurance application PDF attachment
2. **IDP processes** PDF and extracts structured JSON data
3. **Mule flow** receives IDP response containing:
   - Applicant information → upserts **Contact**
   - Practice information → upserts **Account**
   - Application details → creates **Insurance_Application__c** (with external ID)
   - Coverage selections → creates multiple **Coverage_Selection__c** records
   - Practice overhead items → creates multiple **Practice_Overhead__c** records

---

## 🎯 Key Features

- **External ID**: `Application_ID__c` enables upsert operations (prevents duplicates)
- **Master-Detail Relationships**: Child records inherit sharing and are auto-deleted with parent
- **Picklist Values**: Enforce data quality with predefined options
- **Row Index**: Maintains original order of array items from IDP
- **Audit Trail**: Field history tracking enabled on key fields

---

## 📁 Deployment Files

All metadata files are stored in:
```
/Users/sarvarth.bhatnagar/mule-idp-oma/salesforce-insurance/force-app/main/default/objects/
├── Insurance_Application__c/
│   ├── Insurance_Application__c.object-meta.xml
│   └── fields/ (15 field definitions)
├── Coverage_Selection__c/
│   ├── Coverage_Selection__c.object-meta.xml
│   └── fields/ (7 field definitions)
└── Practice_Overhead__c/
    ├── Practice_Overhead__c.object-meta.xml
    └── fields/ (4 field definitions)
```

---

## 🔍 Verify in Salesforce

You can view the objects in your Salesforce org:
1. **Lightning URL**: https://trailsignup-328d845a7c03a3.lightning.force.com
2. Navigate to: **Setup → Object Manager**
3. Search for:
   - Insurance Application
   - Coverage Selection
   - Practice Overhead

---

## 📝 CLI Commands Used

```bash
# Authenticate to Salesforce
sf org login web --instance-url https://login.salesforce.com --alias test-org

# Deploy all custom objects
cd /Users/sarvarth.bhatnagar/mule-idp-oma/salesforce-insurance
sf project deploy start --target-org test-org --source-dir force-app/main/default/objects
```

---

## 🎉 Next Steps

1. ✅ Update Gmail email query for insurance applications
2. ✅ Update Mule flow to process insurance data structure
3. ✅ Implement Contact/Account upsert logic
4. ✅ Implement Insurance_Application__c creation
5. ✅ Implement Coverage_Selection__c loop creation
6. ✅ Implement Practice_Overhead__c loop creation
7. ✅ Update Slack notifications
8. ✅ End-to-end testing

---

## 📋 Field Mapping Reference

See: `/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/sf_mapping_with_custom.csv`

This CSV contains the complete mapping from IDP JSON paths to Salesforce fields.

