# IDP Response Field Mapping Documentation

## Overview
This document explains how fields from the IDP (Intelligent Document Processing) extraction response are mapped to Salesforce objects, and which fields are not being saved and why.

---

## IDP Response Structure

The IDP service extracts data from insurance application PDFs and returns a structured JSON response with the following sections:

1. **Document Metadata** (`document_name`, `application_id`, `submission_date`)
2. **Applicant Information** (`applicant` object with personal details)
3. **Practice Information** (`practice` object with practice/employer details)
4. **Coverage Selection** (`coverage_selection` array)
5. **Practice Overhead Expenses** (`practice_overhead_monthly` array)
6. **Declarations** (`declarations` object with signature information)

---

## Salesforce Object Mapping

### 1. **Account Object** (Practice/Employer)
**Purpose**: Represents the medical practice or employer

| IDP Field | Salesforce Field | Saved? | Notes |
|-----------|------------------|--------|-------|
| `practice.practice_name` | `Name` | ✅ Yes | Primary identifier for the practice |
| `practice.practice_phone` | `Phone` | ✅ Yes | Main contact number |
| `practice.practice_address` | `BillingStreet` | ✅ Yes | Street address |
| `practice.practice_city` | `BillingCity` | ✅ Yes | City |
| `practice.practice_province` | `BillingState` | ✅ Yes | Province/State |
| `practice.practice_postal_code` | `BillingPostalCode` | ✅ Yes | Postal code |
| `practice.employment_type` | ❌ Not Saved | **Reason**: Employment type is associated with the applicant's relationship to the practice, not the practice itself. Saved in Insurance_Application__c instead |
| `practice.years_in_practice` | ❌ Not Saved | **Reason**: This is the applicant's years in practice, not the practice's age. Saved in Insurance_Application__c instead |

**Additional Fields Set**:
- `Type` = "Medical Practice" (hardcoded)
- `Industry` = "Healthcare" (hardcoded)

---

### 2. **Contact Object** (Applicant/Doctor)
**Purpose**: Represents the insurance applicant (doctor)

| IDP Field | Salesforce Field | Saved? | Notes |
|-----------|------------------|--------|-------|
| `applicant.first_name` | `FirstName` | ✅ Yes | Applicant's first name |
| `applicant.last_name` | `LastName` | ✅ Yes | Applicant's last name |
| `applicant.email` | `Email` | ✅ Yes | Primary email address |
| `applicant.phone` | `Phone` | ✅ Yes | Primary phone number |
| `applicant.dob` | `Birthdate` | ✅ Yes | Date of birth (converted to Date type) |
| `applicant.oma_member_id` | `OMA_Member_ID__c` | ✅ Yes | Unique OMA identifier (custom field) |
| `applicant.medical_license_cpso` | `Medical_License_Number__c` | ✅ Yes | CPSO license number (custom field) |
| `applicant.home_address_street` | `MailingStreet` | ✅ Yes | Home street address |
| `applicant.home_address_city` | `MailingCity` | ✅ Yes | Home city |
| `applicant.home_address_province` | `MailingState` | ✅ Yes | Home province/state |
| `applicant.home_address_postal_code` | `MailingPostalCode` | ✅ Yes | Home postal code |
| `applicant.home_address_country` | `MailingCountry` | ✅ Yes | Home country |
| `applicant.full_name` | ❌ Not Saved | **Reason**: Redundant - Salesforce automatically concatenates FirstName and LastName into Name field |

**Additional Fields Set**:
- `AccountId` = Reference to the Practice Account (linked dynamically)
- `Title` = "Doctor" (hardcoded)

**External ID for Upsert**: `OMA_Member_ID__c` (prevents duplicate contacts for the same doctor)

---

### 3. **Insurance_Application__c Object** (Main Application)
**Purpose**: Represents the insurance application with primary coverage details

| IDP Field | Salesforce Field | Saved? | Notes |
|-----------|------------------|--------|-------|
| `applicant.oma_member_id` | `Name` | ✅ Yes | **Format**: `INS_OMA_{memberID}` (e.g., `INS_OMA_A1234567`) - meaningful record name |
| `application_id` | `Application_ID__c` | ✅ Yes | Unique application identifier (e.g., `OMA-20251008-00412`) |
| `submission_date` | `Submission_Date__c` | ✅ Yes | Date application was submitted (converted to Date type) |
| Contact reference | `Applicant__c` | ✅ Yes | Lookup to Contact (applicant) |
| Account reference | `Account__c` | ✅ Yes | Lookup to Account (practice) |
| `coverage_selection[0].requested_coverage_amount_cad` | `Primary_Coverage_Amount__c` | ✅ Yes | Amount for first/primary coverage |
| `coverage_selection[0].action` | `Action__c` | ✅ Yes | New/Top-up/Replace for primary coverage |
| `coverage_selection[0].elimination_period` | `Elimination_Period__c` | ✅ Yes | Waiting period for primary coverage |
| `coverage_selection[0].benefit_period` | `Benefit_Period__c` | ✅ Yes | Duration of benefits for primary coverage |
| `applicant.oma_member_id` | `OMA_Member_ID__c` | ✅ Yes | OMA member identifier |
| `applicant.medical_license_cpso` | `Medical_License_CPSO__c` | ✅ Yes | Medical license number |
| `practice.employment_type` | `Employment_Type__c` | ✅ Yes | Employment relationship to practice |
| `practice.years_in_practice` | `Years_In_Practice__c` | ✅ Yes | Years applicant has been practicing |
| `declarations.signature_date` | `Signature_Date__c` | ✅ Yes | Date application was signed (converted to Date type) |
| `coverage_selection[0].coverage_type` | `Primary_Coverage_Type__c` | ❌ Not Saved | **Reason**: Picklist values need to be pre-configured in Salesforce to match IDP values (Disability, Life Insurance, etc.). Currently commented out to prevent validation errors |
| `document_name` | ❌ Not Saved | **Reason**: Internal IDP metadata, not relevant to business process. Attachment filename is stored separately |
| `declarations.applicant_signature_name` | ❌ Not Saved | **Reason**: Signature name is for audit purposes only. We already have FirstName/LastName in Contact. Could be added if regulatory compliance requires it |

**Additional Fields Set**:
- `Application_Status__c` = "New" (hardcoded initial status)

**External ID for Upsert**: `Application_ID__c` (prevents duplicate applications)

**Design Decision**: Only the **first coverage selection** is saved as primary coverage on the main application record. Additional coverages are saved as separate child records (Coverage_Selection__c).

---

### 4. **Coverage_Selection__c Object** (All Coverage Types)
**Purpose**: Child records for each type of coverage requested (including the primary)

| IDP Field | Salesforce Field | Saved? | Notes |
|-----------|------------------|--------|-------|
| Reference to Insurance Application | `Insurance_Application__c` | ✅ Yes | Master-detail relationship to parent application |
| `coverage_selection[].coverage_type` | `Coverage_Type__c` | ✅ Yes | Type of coverage (Disability, Life Insurance, etc.) |
| `coverage_selection[].action` | `Action__c` | ✅ Yes | New/Top-up/Replace |
| `coverage_selection[].requested_coverage_amount_cad` | `Requested_Amount_CAD__c` | ✅ Yes | Coverage amount requested |
| `coverage_selection[].elimination_period` | `Elimination_Period__c` | ✅ Yes | Waiting period (if applicable) |
| `coverage_selection[].benefit_period` | `Benefit_Period__c` | ✅ Yes | Benefit duration (if applicable) |

**Note**: ALL coverage selections from the IDP response are saved, including the primary coverage that's also summarized on the main application record. This provides a complete audit trail.

---

### 5. **Practice_Overhead__c Object** (Monthly Expenses)
**Purpose**: Child records for each overhead expense category

| IDP Field | Salesforce Field | Saved? | Notes |
|-----------|------------------|--------|-------|
| Reference to Insurance Application | `Insurance_Application__c` | ✅ Yes | Master-detail relationship to parent application |
| `practice_overhead_monthly[].expense_type` | `Expense_Type__c` | ✅ Yes | Category of expense (Rent, Utilities, etc.) |
| `practice_overhead_monthly[].monthly_amount_cad` | `Monthly_Amount_CAD__c` | ✅ Yes | Monthly cost in Canadian dollars |

**Note**: ALL practice overhead expenses from the IDP response are saved. These are used to assess the Professional Overhead Expense coverage needs.

---

## Fields NOT Saved - Summary & Rationale

### 1. **Redundant Fields**
- `applicant.full_name` - Salesforce auto-concatenates FirstName + LastName

### 2. **Internal Metadata**
- `document_name` - IDP processing artifact, not business data

### 3. **Fields Requiring Configuration**
- `coverage_selection[0].coverage_type` on Insurance_Application__c - Requires picklist values to be configured in Salesforce first

### 4. **Audit Fields (Optional Enhancement)**
- `declarations.applicant_signature_name` - Could be added if compliance requires typed signature name
  - **Future Enhancement**: If regulatory requirements mandate storing the typed signature name, add a custom field `Signature_Name_Typed__c` to Insurance_Application__c

### 5. **Misplaced in IDP Structure (But Still Saved)**
- `practice.employment_type` - Saved in Insurance_Application__c (belongs to applicant, not practice)
- `practice.years_in_practice` - Saved in Insurance_Application__c (belongs to applicant, not practice)

---

## Data Flow Summary

```
IDP JSON Response
    ↓
Extract & Transform (DataWeave)
    ↓
├─→ Account (Practice) ─────────→ Upsert by Name
├─→ Contact (Applicant) ────────→ Upsert by OMA_Member_ID__c
├─→ Insurance_Application__c ───→ Upsert by Application_ID__c
├─→ Coverage_Selection__c (×N) ─→ Create (bulk)
└─→ Practice_Overhead__c (×N) ──→ Create (bulk)
```

---

## Field Coverage Statistics

**Total IDP Fields**: 33 unique data points
**Fields Saved**: 30 (91%)
**Fields Not Saved**: 3 (9%)
- 1 Redundant (full_name)
- 1 Internal metadata (document_name)  
- 1 Requires configuration (Primary_Coverage_Type__c)

**Audit Field (Optional)**: 1 (applicant_signature_name)

---

## Recommendations for Future Enhancements

1. **Add Primary_Coverage_Type__c to Insurance_Application__c**:
   - Create picklist in Salesforce with values matching IDP output
   - Values: "Disability (Own Occupation)", "Professional Overhead Expense", "Life Insurance", etc.
   - Uncomment line 673 in mule-idp-oma.xml

2. **Add Signature_Name_Typed__c (if compliance requires)**:
   - Create text field on Insurance_Application__c
   - Map from `declarations.applicant_signature_name`

3. **Add Document_Name__c (for audit trail)**:
   - Create text field on Insurance_Application__c
   - Store original PDF filename from `document_name`

4. **Improve Practice Matching**:
   - Consider using phone number or address as external ID for Account upsert
   - Currently using Name, which may create duplicates if name varies slightly

---

## Example Transformation

**IDP Input** (OMA Member ID: A1234567):
```json
{
  "application_id": "OMA-20251008-00412",
  "applicant": {
    "oma_member_id": "A1234567",
    "first_name": "Jane",
    "last_name": "Doe"
  }
}
```

**Salesforce Output** (Insurance_Application__c):
- **Name**: `INS_OMA_A1234567` ← Meaningful, searchable identifier
- **Application_ID__c**: `OMA-20251008-00412` ← Original reference number
- **OMA_Member_ID__c**: `A1234567` ← Member identifier

---

**Document Version**: 1.0  
**Last Updated**: October 9, 2025  
**Author**: System Integration Team

