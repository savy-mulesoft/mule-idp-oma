# Insurance Flow Update Instructions

Due to the complexity of the Mule XML file and the extensive changes needed, here's a summary of what needs to be updated in `/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/mule/mule-idp-oma.xml`:

## Changes Made ✅

1. **Gmail Query** - Updated in `config.yaml`:
   - FROM: `has:attachment subject:(referral OR patient OR medical) is:unread`
   - TO: `has:attachment subject:(insurance OR application OR OMA) is:unread`

## Changes Required 🔄

### 1. Data Extraction Transform (lines 437-515)
Replace the `Extract Data from IDP` transform to parse insurance JSON structure from `idp-resources/oma_idp_extraction_example (1).json`:

```dataweave
var idpData = vars.idpResult
---
{
    applicationId: idpData.application_id,
    submissionDate: idpData.submission_date,
    applicantFirstName: idpData.applicant.first_name,
    applicantLastName: idpData.applicant.last_name,
    // ... etc (see full structure in example JSON)
    coverageSelections: idpData.coverage_selection,
    practiceOverhead: idpData.practice_overhead_monthly
}
```

### 2. Account Upsert (lines 517-549)
Update to create **Account** for **medical practice** (not referring clinic):

```dataweave
[{
    "type": "Account",
    Name: vars.extractedData.practiceName,
    Phone: vars.extractedData.practicePhone,
    BillingStreet: vars.extractedData.practiceAddress,
    BillingCity: vars.extractedData.practiceCity,
    BillingState: vars.extractedData.practiceState,
    BillingPostalCode: vars.extractedData.practicePostal,
    BillingCountry: "Canada",
    External_Id__c: "PRACTICE-" ++ vars.extractedData.practiceName
}]
```

### 3. Contact Upsert (lines 551-594)
Update to create **Contact** for **doctor/applicant** (not patient):

```dataweave
[{
    "type": "Contact",
    FirstName: vars.extractedData.applicantFirstName,
    LastName: vars.extractedData.applicantLastName,
    Email: vars.extractedData.applicantEmail,
    Phone: vars.extractedData.applicantPhone,
    Birthdate: vars.extractedData.applicantDob,
    MailingStreet: vars.extractedData.applicantStreet,
    MailingCity: vars.extractedData.applicantCity,
    MailingState: vars.extractedData.applicantState,
    MailingPostalCode: vars.extractedData.applicantPostal,
    MailingCountry: vars.extractedData.applicantCountry,
    AccountId: vars.accountId,
    External_Id__c: "DOCTOR-" ++ vars.extractedData.applicantEmail
}]
```

### 4. Replace Case Creation with Insurance Application (lines 596-638)
Replace the entire Case creation logic with **Insurance_Application__c** creation:

```xml
<!-- Step 3: Create Insurance Application -->
<ee:transform doc:name="Build Insurance Application">
    <ee:message>
        <ee:set-payload><![CDATA[%dw 2.0
output application/java
var firstCoverage = vars.extractedData.coverageSelections[0]
---
[{
    "type": "Insurance_Application__c",
    Application_ID__c: vars.extractedData.applicationId,
    Submission_Date__c: vars.extractedData.submissionDate,
    Applicant__c: vars.contactId,
    Account__c: vars.accountId,
    Primary_Coverage_Type__c: firstCoverage.coverage_type,
    Primary_Coverage_Amount__c: firstCoverage.requested_coverage_amount_cad,
    Action__c: firstCoverage.action,
    Elimination_Period__c: firstCoverage.elimination_period,
    Benefit_Period__c: firstCoverage.benefit_period,
    OMA_Member_ID__c: vars.extractedData.omaMemberId,
    Medical_License_CPSO__c: vars.extractedData.medicalLicense,
    Employment_Type__c: vars.extractedData.employmentType,
    Years_In_Practice__c: vars.extractedData.yearsInPractice,
    Signature_Date__c: vars.extractedData.signatureDate,
    Application_Status__c: "New"
}]]]></ee:set-payload>
    </ee:message>
</ee:transform>

<salesforce:upsert 
    config-ref="Salesforce_Config" 
    objectType="Insurance_Application__c" 
    externalIdFieldName="Application_ID__c" 
    doc:name="Upsert Insurance Application"/>

<salesforce:query config-ref="Salesforce_Config" doc:name="Query Insurance Application">
    <salesforce:salesforce-query><![CDATA[#["SELECT Id FROM Insurance_Application__c WHERE Application_ID__c = '" ++ vars.extractedData.applicationId ++ "' LIMIT 1"]]]></salesforce:salesforce-query>
</salesforce:query>

<set-variable value='#[payload[0].Id]' doc:name="Store Application ID" variableName="applicationId"/>
```

### 5. Add Coverage Selections Loop (NEW)
After Insurance Application, add a ForEach to create **Coverage_Selection__c** child records:

```xml
<!-- Step 4: Create Coverage Selection Records -->
<foreach doc:name="For Each Coverage" collection="#[vars.extractedData.coverageSelections]">
    <ee:transform doc:name="Build Coverage Selection">
        <ee:message>
            <ee:set-payload><![CDATA[%dw 2.0
output application/java
---
[{
    "type": "Coverage_Selection__c",
    Insurance_Application__c: vars.applicationId,
    Coverage_Type__c: payload.coverage_type,
    Action__c: payload.action,
    Requested_Coverage_Amount_CAD__c: payload.requested_coverage_amount_cad,
    Elimination_Period__c: payload.elimination_period,
    Benefit_Period__c: payload.benefit_period,
    Row_Index__c: vars.counter
}]]]></ee:set-payload>
        </ee:message>
    </ee:transform>
    
    <salesforce:create 
        config-ref="Salesforce_Config" 
        type="Coverage_Selection__c" 
        doc:name="Create Coverage Selection"/>
</foreach>
```

### 6. Add Practice Overhead Loop (NEW)
After Coverage Selections, add a ForEach to create **Practice_Overhead__c** child records:

```xml
<!-- Step 5: Create Practice Overhead Records -->
<foreach doc:name="For Each Overhead" collection="#[vars.extractedData.practiceOverhead]">
    <ee:transform doc:name="Build Practice Overhead">
        <ee:message>
            <ee:set-payload><![CDATA[%dw 2.0
output application/java
---
[{
    "type": "Practice_Overhead__c",
    Insurance_Application__c: vars.applicationId,
    Expense_Type__c: payload.expense_type,
    Monthly_Amount_CAD__c: payload.monthly_amount_cad,
    Row_Index__c: vars.counter
}]]]></ee:set-payload>
        </ee:message>
    </ee:transform>
    
    <salesforce:create 
        config-ref="Salesforce_Config" 
        type="Practice_Overhead__c" 
        doc:name="Create Practice Overhead"/>
</foreach>
```

### 7. Update Slack Notification (lines 649-685)
Replace Slack message content to reflect insurance applications:

```dataweave
{
    channel: "#${slack.channel.name}",
    text: "🆕 *New Insurance Application Received*\n\n" ++
        "*Applicant:* Dr. " ++ vars.extractedData.applicantFirstName ++ " " ++ vars.extractedData.applicantLastName ++ "\n" ++
        "*Practice:* " ++ vars.extractedData.practiceName ++ "\n" ++
        "*Application ID:* " ++ vars.extractedData.applicationId ++ "\n" ++
        "*Coverage Type:* " ++ vars.extractedData.coverageSelections[0].coverage_type ++ "\n" ++
        "*Amount:* $" ++ vars.extractedData.coverageSelections[0].requested_coverage_amount_cad as String ++ " CAD\n\n" ++
        "<" ++ appUrl ++ "|📋 Click to view Application in Salesforce>"
}
```

## Testing

After making these changes:

1. Place the sample PDF (`OMA_Insurance_Application_Final_v7.pdf`) in an email
2. Send it to `demo.service.mule@gmail.com` with subject "Insurance Application"
3. Watch the Mule logs for processing
4. Verify in Salesforce:
   - Insurance_Application__c record created
   - Contact (doctor) created
   - Account (practice) created
   - 3 Coverage_Selection__c child records
   - 6 Practice_Overhead__c child records
5. Check Slack for notification

## Files Reference

- Example IDP Response: `/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/oma_idp_extraction_example (1).json`
- Field Mapping CSV: `/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/sf_mapping_with_custom.csv`
- Sample PDF: `/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/OMA_Insurance_Application_Final_v7.pdf`

