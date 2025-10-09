# IDP Extraction - Complete CURL Commands 📋

## ✅ Working Configuration

**Action ID**: `e43e07b6-54d2-4be6-9114-59f0d3aa8e99`  
**Version**: `1.0.0` ⚠️ (Not 1.1.0!)  
**Organization ID**: `e5c02810-ef86-427e-8e6b-f3d3abe55974`

---

## 🔐 Step 1: Get OAuth Access Token

```bash
curl -X POST 'https://anypoint.mulesoft.com/accounts/api/v2/oauth2/token' \
  -H 'Content-Type: application/json' \
  -d '{
    "client_id": "2ae9ee9b988a43ca8c4bf550c12e5876",
    "client_secret": "Df84617c29E846509d2c3a714669eD38",
    "grant_type": "client_credentials"
  }'
```

**Response:**
```json
{
  "access_token": "c7086323-b359-42c2-8de1-2bef2c24a1cd",
  "token_type": "bearer",
  "expires_in": 3600
}
```

---

## 📄 Step 2: Submit PDF for Extraction

⚠️ **Important**: Use parameter name `file` (not `document`)

```bash
curl -X POST 'https://idp-rt.us-east-1.anypoint.mulesoft.com/api/v1/organizations/e5c02810-ef86-427e-8e6b-f3d3abe55974/actions/e43e07b6-54d2-4be6-9114-59f0d3aa8e99/versions/1.0.0/executions' \
  -H 'Authorization: Bearer YOUR_ACCESS_TOKEN' \
  -F 'file=@/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/OMA_Insurance_Application_Final_v7.pdf'
```

**Response:**
```json
{
  "id": "b352947a-c10e-4d19-b817-45478d1c7f9f",
  "documentName": "OMA_Insurance_Application_Final_v7.pdf"
}
```

---

## ⏳ Step 3: Poll for Results

Wait 10-30 seconds, then query the execution:

```bash
curl -X GET 'https://idp-rt.us-east-1.anypoint.mulesoft.com/api/v1/organizations/e5c02810-ef86-427e-8e6b-f3d3abe55974/actions/e43e07b6-54d2-4be6-9114-59f0d3aa8e99/versions/1.0.0/executions/EXECUTION_ID' \
  -H 'Authorization: Bearer YOUR_ACCESS_TOKEN'
```

Replace `EXECUTION_ID` with the ID from Step 2 (e.g., `b352947a-c10e-4d19-b817-45478d1c7f9f`)

**Response Structure:**
```json
{
  "id": "b352947a-c10e-4d19-b817-45478d1c7f9f",
  "documentName": "OMA_Insurance_Application_Final_v7.pdf",
  "status": "SUCCEEDED",
  "fields": {
    "full_name": { "value": "Dr. Jane Alexandra Doe" },
    "email": { "value": "jane.doe@mapleclinic.ca" },
    "phone": { "value": "+1-416-555-1479" },
    "dob": { "value": "1982-03-21" },
    "oma_member_id": { "value": "A1234567" },
    "medical_license_cpso": { "value": "7654321" },
    "home_address_street": { "value": "12 Oakwood Ave" },
    "home_address_city": { "value": "Toronto" },
    "home_address_province": { "value": "ON" },
    "home_address_postal_code": { "value": "M4C 2Y4" },
    "practice_name": { "value": "Maple Cardio Clinic" },
    "practice_address": { "value": "2200 Yonge St, Suite 1204" },
    "practice_city": { "value": "Toronto" },
    "practice_province": { "value": "ON" },
    "practice_postal_code": { "value": "M4S 2C6" },
    "practice_phone": { "value": "+1-416-555-8800" },
    "employment_type": { "value": "Independent Practice (Sole Proprietor)" },
    "years_in_practice": { "value": "11" },
    "application_id": { "value": "OMA-20251008-00412" },
    "submission_date": { "value": "2025-10-08" },
    "signature_date": { "value": "2025-10-08" },
    "applicant_signature_name": { "value": "Jane A. Doe" }
  },
  "tables": {
    "coverage_selection": [
      {
        "coverage_type": { "value": "Disability" },
        "action": { "value": "New" },
        "requested_coverage_amount_cad": { "value": "100000" },
        "elimination_period": { "value": "90 days" },
        "benefit_period": { "value": "To age 65" }
      },
      {
        "coverage_type": { "value": "Professional Overhead" },
        "action": { "value": "Top-up" },
        "requested_coverage_amount_cad": { "value": "25000" },
        "elimination_period": { "value": "30 days" },
        "benefit_period": { "value": "12 months" }
      },
      {
        "coverage_type": { "value": "Life Insurance" },
        "action": { "value": "New" },
        "requested_coverage_amount_cad": { "value": "500000" },
        "elimination_period": { "value": null },
        "benefit_period": { "value": null }
      }
    ],
    "practice_overhead_monthly": [
      {
        "expense_type": { "value": "Clinic Rent/Lease" },
        "monthly_amount_cad": { "value": "4200" }
      },
      {
        "expense_type": { "value": "Staff Wages" },
        "monthly_amount_cad": { "value": "6800" }
      },
      {
        "expense_type": { "value": "Utilities & Internet" },
        "monthly_amount_cad": { "value": "650" }
      },
      {
        "expense_type": { "value": "Equipment Lease" },
        "monthly_amount_cad": { "value": "900" }
      },
      {
        "expense_type": { "value": "Professional Services (Bookkeeping/Legal)" },
        "monthly_amount_cad": { "value": "350" }
      },
      {
        "expense_type": { "value": "Other (Supplies, Laundry)" },
        "monthly_amount_cad": { "value": "275" }
      }
    ]
  }
}
```

---

## 📊 Response Structure Analysis

### Fields (Simple Key-Value Pairs)
All scalar fields are under `fields` with structure: `{ "value": "..." }`

**Applicant Fields:**
- `full_name` - Full name with title (e.g., "Dr. Jane Alexandra Doe")
- `email` - Email address
- `phone` - Phone number
- `dob` - Date of birth (YYYY-MM-DD)
- `oma_member_id` - OMA member ID
- `medical_license_cpso` - CPSO license number
- `home_address_*` - Home address components

**Practice Fields:**
- `practice_name` - Practice name
- `practice_address` - Practice address
- `practice_city` - City
- `practice_province` - Province (2-letter code)
- `practice_postal_code` - Postal code
- `practice_phone` - Phone number
- `employment_type` - Employment type
- `years_in_practice` - Years in practice (string number)

**Application Fields:**
- `application_id` - Unique application ID
- `submission_date` - Submission date (YYYY-MM-DD)
- `signature_date` - Signature date (YYYY-MM-DD)
- `applicant_signature_name` - Name on signature

### Tables (Arrays of Objects)
Arrays are under `tables`, each object has fields with `{ "value": "..." }` structure

**coverage_selection** Array:
- `coverage_type` - Type of coverage
- `action` - Action (New, Top-up, etc.)
- `requested_coverage_amount_cad` - Amount in CAD (string number)
- `elimination_period` - Elimination period (or null)
- `benefit_period` - Benefit period (or null)

**practice_overhead_monthly** Array:
- `expense_type` - Type of expense
- `monthly_amount_cad` - Monthly amount in CAD (string number)

---

## 🔍 Extraction Quality

### ✅ Extracted Correctly
- Application ID
- Dates (submission, signature, DOB)
- Names (full name, signature name)
- Addresses (home, practice)
- Contact information (email, phone)
- Professional details (OMA ID, license, years in practice)
- Employment type
- All 3 coverage selections
- All 6 practice overhead items

### ⚠️ Notes
- `full_name` includes title "Dr." - needs parsing to extract first/last name
- All numeric values are returned as strings (need conversion if needed)
- Null values in coverage selection for Life Insurance (elimination/benefit period)
- Different coverage amounts than sample JSON:
  - Disability: $100,000 (sample was $180,000)
  - Professional Overhead: $25,000 (sample was $40,000)
  - Life Insurance: $500,000 (same as sample)

---

## 🔧 Integration Notes

### DataWeave Transformation Required

```dataweave
%dw 2.0
output application/java

var fields = payload.fields default {}
var tables = payload.tables default {}

fun getFieldValue(fieldName) = 
  fields[fieldName].value default ""

// Parse full name
var fullName = getFieldValue("full_name")
var nameParts = fullName splitBy " "
var firstName = if (sizeOf(nameParts) > 1) nameParts[1] else nameParts[0]
var lastName = if (sizeOf(nameParts) > 2) (nameParts[2 to -1] joinBy " ") else nameParts[-1]

// Transform tables
var coverageSelections = (tables.coverage_selection default []) map {
  coverage_type: $.coverage_type.value,
  action: $.action.value,
  requested_coverage_amount_cad: $.requested_coverage_amount_cad.value,
  elimination_period: $.elimination_period.value,
  benefit_period: $.benefit_period.value
}

var practiceOverhead = (tables.practice_overhead_monthly default []) map {
  expense_type: $.expense_type.value,
  monthly_amount_cad: $.monthly_amount_cad.value
}
```

---

## 🚀 Complete Test Script

Saved as: `/Users/sarvarth.bhatnagar/mule-idp-oma/test-idp-extraction.sh`

Run it:
```bash
cd /Users/sarvarth.bhatnagar/mule-idp-oma
./test-idp-extraction.sh
```

---

## 📝 Key Takeaways

1. ✅ **Version is 1.0.0** (not 1.1.0 as in config)
2. ✅ **Parameter name is `file`** (not `document`)
3. ✅ **Response structure**:
   - `fields` = flat key-value pairs with `.value`
   - `tables` = arrays with objects containing `.value` fields
4. ✅ **Status values**: SUCCEEDED, FAILED, PROCESSING
5. ✅ **Polling required**: Wait 10-30 seconds after submission

---

**Last Tested**: October 8, 2025  
**Status**: ✅ **WORKING**  
**Execution ID**: b352947a-c10e-4d19-b817-45478d1c7f9f

