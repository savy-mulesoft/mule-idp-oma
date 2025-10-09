# Insurance Application Flow - Implementation Complete! 🎉

## ✅ All Changes Successfully Applied

The Mule flow has been completely updated from patient referral processing to insurance application processing.

---

## 📋 Summary of Changes

### 1. **Configuration Updates** ✅
**File**: `src/main/resources/config/config.yaml`
- Gmail query updated from `subject:(referral OR patient OR medical)` to `subject:(insurance OR application OR OMA)`

### 2. **Data Extraction Transform** ✅
**File**: `src/main/mule/mule-idp-oma.xml` (Lines 439-487)
- Replaced patient/referral data extraction with insurance application structure
- Now extracts: applicant info, practice info, coverage selections array, practice overhead array
- Maps directly to the IDP JSON structure from `oma_idp_extraction_example (1).json`

### 3. **Account Upsert** ✅
**Lines**: 494-525
- Changed from "Referring Clinic" to "Medical Practice"
- Uses practice name, phone, address from application
- External ID: `PRACTICE-{practiceName}`

### 4. **Contact Upsert** ✅
**Lines**: 527-567
- Changed from "Patient" to "Doctor/Applicant"
- Uses applicant (doctor) personal information
- External ID: `DOCTOR-{applicantEmail}`

### 5. **Insurance Application Creation** ✅
**Lines**: 569-611
- Replaced Case (Referral) with Insurance_Application__c
- Uses **upsert** with Application_ID__c as external ID (prevents duplicates)
- Maps all 15 fields including:
  - Application metadata
  - OMA Member ID, Medical License
  - Employment type, years in practice
  - Primary coverage details
  - Signature date

### 6. **Coverage Selections Loop** ✅
**Lines**: 613-640
- **ForEach** loop through `coverage_selection` array
- Creates multiple Coverage_Selection__c child records
- Preserves row index for ordering
- Logs each coverage type created

### 7. **Practice Overhead Loop** ✅
**Lines**: 642-666
- **ForEach** loop through `practice_overhead_monthly` array
- Creates multiple Practice_Overhead__c child records
- Preserves row index for ordering
- Logs each expense type created

### 8. **Updated Loggers** ✅
**Lines**: 668-675
- Changed all references from Case/Patient to Insurance Application/Applicant
- Updated Salesforce URLs to point to Insurance_Application__c records

### 9. **Slack Notification** ✅
**Lines**: 677-704
- Complete rewrite for insurance context
- Shows: Applicant name, Practice name, Application ID
- Displays primary coverage type and amount
- Shows counts of coverage types and overhead items
- Links directly to Insurance Application record in Salesforce

---

## 🗂️ Complete Data Flow

```
1. Email arrives with insurance application PDF
   ↓
2. Gmail connector retrieves email and attachment
   ↓
3. IDP processes PDF → extracts JSON data
   ↓
4. DataWeave transforms IDP JSON → extractedData variable
   ↓
5. UPSERT Account (Medical Practice)
   ↓
6. UPSERT Contact (Doctor/Applicant)
   ↓
7. UPSERT Insurance_Application__c (parent record)
   ↓
8. LOOP: Create Coverage_Selection__c records (children)
   ↓
9. LOOP: Create Practice_Overhead__c records (children)
   ↓
10. Post notification to Slack
```

---

## 📊 Salesforce Records Created Per Application

For each insurance application email processed:

1. **1 Account** - Medical Practice
2. **1 Contact** - Doctor/Applicant
3. **1 Insurance_Application__c** - Main application record
4. **3 Coverage_Selection__c** - Coverage types (typically 3, varies)
5. **6 Practice_Overhead__c** - Expense items (typically 6, varies)

**Total: 11+ Salesforce records per application**

---

## 🔗 Object Relationships in Salesforce

```
Account (Practice)
    ↓
Contact (Doctor) ← linked to Account
    ↓
Insurance_Application__c ← linked to Contact & Account
    ├── Coverage_Selection__c (Master-Detail children)
    └── Practice_Overhead__c (Master-Detail children)
```

---

## 🎯 Field Mappings

### Account (Practice)
| SF Field | IDP Source |
|----------|------------|
| Name | practice.practice_name |
| Phone | practice.practice_phone |
| BillingStreet | practice.practice_address |
| BillingCity | practice.practice_city |
| BillingState | practice.practice_province |
| BillingPostalCode | practice.practice_postal_code |

### Contact (Doctor)
| SF Field | IDP Source |
|----------|------------|
| FirstName | applicant.first_name |
| LastName | applicant.last_name |
| Email | applicant.email |
| Phone | applicant.phone |
| Birthdate | applicant.dob |
| MailingStreet | applicant.home_address_street |
| MailingCity | applicant.home_address_city |
| MailingState | applicant.home_address_province |
| MailingPostalCode | applicant.home_address_postal_code |

### Insurance_Application__c
| SF Field | IDP Source |
|----------|------------|
| Application_ID__c | application_id (External ID) |
| Submission_Date__c | submission_date |
| Applicant__c | Contact.Id |
| Account__c | Account.Id |
| Primary_Coverage_Type__c | coverage_selection[0].coverage_type |
| Primary_Coverage_Amount__c | coverage_selection[0].requested_coverage_amount_cad |
| Action__c | coverage_selection[0].action |
| OMA_Member_ID__c | applicant.oma_member_id |
| Medical_License_CPSO__c | applicant.medical_license_cpso |
| Employment_Type__c | practice.employment_type |
| Years_In_Practice__c | practice.years_in_practice |
| Signature_Date__c | declarations.signature_date |
| Application_Status__c | "New" (default) |

### Coverage_Selection__c (Loop)
| SF Field | IDP Source |
|----------|------------|
| Insurance_Application__c | Parent ID |
| Coverage_Type__c | coverage_selection[*].coverage_type |
| Action__c | coverage_selection[*].action |
| Requested_Coverage_Amount_CAD__c | coverage_selection[*].requested_coverage_amount_cad |
| Elimination_Period__c | coverage_selection[*].elimination_period |
| Benefit_Period__c | coverage_selection[*].benefit_period |
| Row_Index__c | Loop counter |

### Practice_Overhead__c (Loop)
| SF Field | IDP Source |
|----------|------------|
| Insurance_Application__c | Parent ID |
| Expense_Type__c | practice_overhead_monthly[*].expense_type |
| Monthly_Amount_CAD__c | practice_overhead_monthly[*].monthly_amount_cad |
| Row_Index__c | Loop counter |

---

## 🧪 Testing Instructions

### Test with Sample Data

1. **Use the test mode** (loads sample JSON directly):
   ```bash
   # Ensure sample file exists
   ls -la src/main/resources/idp-resources/oma_idp_extraction_example\ \(1\).json
   ```

2. **Or send test email**:
   - To: `demo.service.mule@gmail.com`
   - Subject: "Insurance Application Test"
   - Attachment: `OMA_Insurance_Application_Final_v7.pdf`

3. **Monitor Mule logs** for:
   ```
   📧 Email ID: ... | Processing Insurance Application
   📋 Applicant: Dr. Jane Doe | Practice: Maple Cardio Clinic | Application: OMA-20251008-00412
   ✅ Account created: ...
   ✅ Contact created: (Dr. Jane Doe)
   ✅ Insurance Application created: ... - OMA-20251008-00412
   ✅ Coverage Selection 1 created: Disability (Own Occupation)
   ✅ Coverage Selection 2 created: Professional Overhead Expense
   ✅ Coverage Selection 3 created: Life Insurance
   ✅ Practice Overhead 1 created: Clinic Rent/Lease
   ... (6 overhead items total)
   🎉 Salesforce records created successfully!
   📊 Account: ... | Contact: ... | Insurance Application: ...
   ```

4. **Verify in Salesforce**:
   - Navigate to Insurance Applications tab
   - Find application: OMA-20251008-00412
   - Verify all fields populated
   - Check Related Lists:
     - Coverage Selections (3 records)
     - Practice Overheads (6 records)

5. **Check Slack**:
   - Look for message in #patient-referral-tracker channel
   - Should show applicant name, practice, coverage details
   - Click link to view in Salesforce

---

## 📂 Files Modified

1. `src/main/resources/config/config.yaml` - Gmail query
2. `src/main/mule/mule-idp-oma.xml` - Complete flow transformation

---

## 🔍 Key Implementation Details

### External ID Strategy
- **Account**: `PRACTICE-{practiceName}` - Prevents duplicate practices
- **Contact**: `DOCTOR-{applicantEmail}` - Prevents duplicate doctors
- **Insurance_Application__c**: `Application_ID__c` - Prevents duplicate applications

### Upsert vs Create
- **Account, Contact, Insurance_Application__c**: Use **upsert** (handles duplicates gracefully)
- **Coverage_Selection__c, Practice_Overhead__c**: Use **create** (always new records per application)

### Loop Implementation
- Uses MuleSoft **foreach** component
- Counter variable (`coverageCounter`, `overheadCounter`) used for Row_Index__c
- Each iteration logs progress for debugging

---

## 🚀 Next Steps

The only remaining TODO is:
- **Test the complete insurance application flow** (pending)

To test:
1. Start the Mule application
2. Send a test email or use test mode
3. Monitor logs and verify Salesforce records
4. Check Slack notification

---

## 📞 Support

If you encounter issues:
1. Check Mule application logs for errors
2. Verify Salesforce custom objects are deployed
3. Ensure Gmail connector is authenticated
4. Confirm IDP connector configuration
5. Test Slack bot token is valid

---

## 🎓 Technical Notes

- **DataWeave 2.0** used throughout for transformations
- **Master-Detail relationships** ensure child records are deleted with parent
- **Row indexes** maintain original order from IDP
- **Defensive coding** with `default` values prevents null errors
- **Comprehensive logging** at each step for troubleshooting

---

**Implementation Date**: 2025-10-08  
**Status**: ✅ COMPLETE - Ready for Testing

