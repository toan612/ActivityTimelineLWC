// Create a sample Lead with messy phone and country code
Lead testLead = new Lead(
    FirstName = 'Test',
    LastName = 'User',
    Company = 'Example Co',
    Email = 'testuser@example.com',
    Phone = '(123) 456-7890xx',
    Country_Code_Phone__c = 'xx+84xx',  // messy input
    Lead_Form_Type__c = 'Tour Form',
    School_Applying_For__c = 'World Academy'
);

// Call the normalization logic before insert
LeadPhoneNormalizer.normalize(testLead);

// Inspect the normalized values
System.debug('Normalized Country Code: ' + testLead.Country_Code_Phone__c);
System.debug('Normalized Phone: ' + testLead.Phone);

// Insert into database to confirm success
insert testLead;

System.debug('Inserted Lead Id: ' + testLead.Id);
