@RestResource(urlMapping='/CreateTourBooking/*')
global with sharing class TourBookingAPI {

    // Default owner if no matching active user is found
    private static final Id DEFAULT_OWNER_ID = '005Io000001Nu6aIAC';

    @HttpPost
    global static void createEventForLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        try {
            /* -------- 1. Parse JSON -------- */
            Map<String, Object> input = (Map<String, Object>)JSON.deserializeUntyped(
                req.requestBody.toString()
            );

            /* -------- 2. Extract required fields -------- */
            String email              = (String)input.get('email');
            if (String.isBlank(email)) {
                res.statusCode  = 400;
                res.responseBody = Blob.valueOf('{"error":"Email is required"}');
                return;
            }

            /* Lead-related input */
            String firstName          = (String)input.get('firstName');
            String lastName           = (String)input.get('lastName');
            String company            = (String)input.get('company');
            String phoneNumber        = (String)input.get('phoneNumber');
            String countryCode        = (String)input.get('countryCode');
            String description        = (String)input.get('description');
            String userEmail          = (String)input.get('userEmail');

            /* Event-related input */
            Datetime startDate        = Datetime.valueOf((String)input.get('startDate'));
            Datetime endDate          = Datetime.valueOf((String)input.get('endDate'));
            String campaignId         = (String)input.get('campaignID');
            String bookingApptId      = (String)input.get('bookingAppointmentId');
            String agencyService      = (String)input.get('agencyService');   // NEW
            String tourType           = (String)input.get('tourType');        // NEW

            /* -------- 3. Locate or create Lead -------- */
            Lead   leadRecord;
            Id     eventOwnerId;
            String ownerEmail = 'noEmail';

            List<Lead> leads = [
                SELECT Id, OwnerId, Owner.Email
                FROM   Lead
                WHERE  Email = :email
                LIMIT  1
            ];

            if (!leads.isEmpty()) {
                /* Lead exists */
                leadRecord   = leads[0];
                eventOwnerId = leadRecord.OwnerId;
                if (leadRecord.Owner.Email != userEmail) {
                    ownerEmail = leadRecord.Owner.Email;
                }
            } else {
                /* Pick owner: active user by userEmail or default */
                Id ownerId = DEFAULT_OWNER_ID;
                if (!String.isBlank(userEmail)) {
                    List<User> users = [
                        SELECT Id
                        FROM   User
                        WHERE  Email = :userEmail
                               AND IsActive = TRUE
                        LIMIT  1
                    ];
                    if (!users.isEmpty()) {
                        ownerId = users[0].Id;
                    }
                }

                leadRecord = new Lead(
                    FirstName               = firstName,
                    LastName                = lastName,
                    Company                 = company,
                    Phone                   = phoneNumber,
                    Country_Code_Phone__c   = countryCode,
                    Email                   = email,
                    OwnerId                 = ownerId,
                    School_Applying_For__c  = 'World Academy',
                    Lead_Form_Type__c       = 'Tour Form'
                );
                LeadPhoneNormalizer.normalize(leadRecord); // Normalize phone and country code

                insert leadRecord;

                eventOwnerId = ownerId;     // ownerEmail remains null for new lead
            }

            /* -------- 4. Create Event -------- */
            Event evt = new Event(
                StartDateTime                 = startDate,
                EndDateTime                   = endDate,
                Subject                       = 'Tour booking',
                Campaign_ID__c                = campaignId,
                MS_Booking_Appointment_ID__c  = bookingApptId,
                Description                   = description,
                WhoId                         = leadRecord.Id,
                OwnerId                       = eventOwnerId,
                Using_Agency_Service__c       = agencyService, 
                Tour_Type__c                  = tourType      
            );
            insert evt;

            /* -------- 5. Build JSON response -------- */
            Map<String, Object> result = new Map<String, Object>{
                'leadId'    => leadRecord.Id,
                'ownerEmail'=> ownerEmail        // may be null
            };

            res.statusCode  = 201;
            res.responseBody = Blob.valueOf(JSON.serialize(result));

        } catch (Exception ex) {
            res.statusCode  = 500;
            res.responseBody = Blob.valueOf(
                '{"error":"' + ex.getMessage().escapeHtml4() + '"}'
            );
        }
    }
}
