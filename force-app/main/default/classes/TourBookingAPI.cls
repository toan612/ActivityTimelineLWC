@RestResource(urlMapping='/CreateTourBooking/*')
global with sharing class TourBookingAPI {

    private static final Id DEFAULT_OWNER_ID = '005BS000008RX6XYAW';

    @HttpPost
    global static void createEventForLead() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');

        try {
            Map<String, Object> input = (Map<String, Object>)JSON.deserializeUntyped(req.requestBody.toString());

            String email              = (String)input.get('email');
            if (String.isBlank(email)) {
                res.statusCode  = 400;
                res.responseBody = Blob.valueOf('{"error":"Email is required"}');
                return;
            }

            String firstName          = (String)input.get('firstName');
            String lastName           = (String)input.get('lastName');
            String company            = (String)input.get('company');
            String phoneNumber        = (String)input.get('phoneNumber');
            String countryCode        = (String)input.get('countryCode');
            String description        = (String)input.get('description');
            String userEmail          = (String)input.get('userEmail');

            Datetime startDate        = Datetime.valueOf((String)input.get('startDate'));
            Datetime endDate          = Datetime.valueOf((String)input.get('endDate'));
            String campaignId         = (String)input.get('campaignID');
            String bookingApptId      = (String)input.get('bookingAppointmentId');
            String agencyService      = (String)input.get('agencyService');
            String tourType           = (String)input.get('tourType');
            String country            = (String)input.get('country');

            Id ownerId     = DEFAULT_OWNER_ID;
            Id whoId       = null;
            String ownerEmail = null;

            /* -------- 3. Locate Contact or Lead -------- */
            List<Contact> contacts = [
                SELECT Id, OwnerId, Owner.Email
                FROM Contact
                WHERE Email = :email
                LIMIT 1
            ];

            if (!contacts.isEmpty()) {
                Contact contact = contacts[0];
                whoId = contact.Id;
                ownerId = contact.OwnerId;
                if (contact.Owner.Email != userEmail) {
                    ownerEmail = contact.Owner.Email;
                }
            } else {
                List<Lead> leads = [
                    SELECT Id, OwnerId, Owner.Email
                    FROM Lead
                    WHERE Email = :email
                    LIMIT 1
                ];

                Lead leadRecord;
                if (!leads.isEmpty()) {
                    leadRecord = leads[0];
                } else {
                    if (!String.isBlank(userEmail)) {
                        List<User> users = [
                            SELECT Id FROM User WHERE Email = :userEmail AND IsActive = TRUE LIMIT 1
                        ];
                        if (!users.isEmpty()) {
                            ownerId = users[0].Id;
                        }
                    }

                    leadRecord = new Lead(
                        FirstName               = firstName,
                        LastName                = lastName,
                        Company                 = company,                        
                        MobilePhone             = phoneNumber,
                        Country_Code_Phone__c   = countryCode,
                        Email                   = email,
                        OwnerId                 = ownerId,
                        Region__c               = country,
                        Lead_Form_Type__c       = 'Tour Form'
                    );
                    LeadPhoneNormalizer.normalize(leadRecord);
                    leadRecord.MobilePhone = leadRecord.Country_Code_Phone__c+leadRecord.MobilePhone;
                    system.debug('Lead Mobile Phone: '+leadRecord.mobilePhone);
                    insert leadRecord;
                }

                whoId = leadRecord.Id;
                ownerId = leadRecord.OwnerId;
                if (leadRecord.Owner.Email != userEmail) {
                    ownerEmail = leadRecord.Owner.Email;
                }
            }

            /* -------- 4. Create Event -------- */
            Event evt = new Event(
                StartDateTime                 = startDate,
                EndDateTime                   = endDate,
                Subject                       = tourType,
                Campaign_ID__c                = campaignId,
                MS_Booking_Appointment_ID__c  = bookingApptId,
                Description                   = description,
                WhoId                         = whoId,
                OwnerId                       = ownerId,
                Using_Agency_Service__c       = agencyService, 
                Tour_Type__c                  = tourType,
                Status__c                     = 'Responded'
            );
            insert evt;

            Map<String, Object> result = new Map<String, Object>{
                'whoId'      => whoId,
                'ownerEmail' => ownerEmail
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
