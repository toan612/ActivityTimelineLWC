@RestResource(urlMapping='/CreateTourBooking/*')
global with sharing class TourBookingAPI {

    @HttpPost
    global static void createEventForLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        try {
            // Parse incoming JSON
            String body = req.requestBody.toString();
            Map<String, Object> input = (Map<String, Object>) JSON.deserializeUntyped(body);

            // Extract input parameters
            String email = (String) input.get('email');
            String firstName = (String) input.get('firstName');
            String lastName = (String) input.get('lastName');
            String company = (String) input.get('company');
            String phoneNumber = (String) input.get('phoneNumber');
            String countryCode = (String) input.get('countryCode');
            String description = (String) input.get('description');
            String campaignId = (String) input.get('campaignID');
            String bookingAppointmentId = (String) input.get('bookingAppointmentId');
            String userEmail = (String) input.get('userEmail');

            Datetime startDate = Datetime.valueOf((String) input.get('startDate'));
            Datetime endDate = Datetime.valueOf((String) input.get('endDate'));

            if (String.isBlank(email)) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf('{"error": "Email is required."}');
                return;
            }

            Id eventOwnerId;
            Lead leadRecord;
            String ownerEmail;

            // Try to find existing Lead (with Owner email)
            List<Lead> leads = [
                SELECT Id, OwnerId, Owner.Email
                FROM Lead
                WHERE Email = :email
                LIMIT 1
            ];

            if (!leads.isEmpty()) {
                leadRecord = leads[0];
                eventOwnerId = leadRecord.OwnerId;
                ownerEmail = leadRecord.Owner.Email;
            } else {
                // Lookup active user by userEmail
                Id ownerId;
                List<User> users = [
                    SELECT Id
                    FROM User
                    WHERE Email = :userEmail AND IsActive = true
                    LIMIT 1
                ];

                if (!users.isEmpty()) {
                    ownerId = users[0].Id;
                } else {
                    ownerId = '005Io000001Nu6aIAC'; // Replace with your default user Id
                }

                // Create new Lead
                leadRecord = new Lead(
                    FirstName = firstName,
                    LastName = lastName,
                    Company = company,
                    Phone = phoneNumber,
                    Country_Code_Phone__c = countryCode,
                    Email = email,
                    OwnerId = ownerId,
                    School_Applying_For__c = 'World Academy',
                    Lead_Form_Type__c = 'Tour Form'
                );
                insert leadRecord;

                eventOwnerId = ownerId;
            }

            // Create Event assigned to determined owner
            Event evt = new Event();
            evt.StartDateTime = startDate;
            evt.EndDateTime = endDate;
            evt.Subject = 'Tour booking';
            evt.Campaign_ID__c = campaignId;
            evt.MS_Booking_Appointment_ID__c = bookingAppointmentId;
            evt.WhoId = leadRecord.Id;
            evt.OwnerId = eventOwnerId;
            evt.Description = description;

            insert evt;

            // Build response JSON
            Map<String, Object> result = new Map<String, Object>();
            result.put('leadId', leadRecord.Id);
            if (ownerEmail != null) {
                result.put('ownerEmail', ownerEmail);
            }
            else {
                result.put('ownerEmail', null);
            }

            res.statusCode = 201;
            res.responseBody = Blob.valueOf(JSON.serialize(result));

        } catch (Exception ex) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('{"error": "' + ex.getMessage().escapeHtml4() + '"}');
        }
    }
}
