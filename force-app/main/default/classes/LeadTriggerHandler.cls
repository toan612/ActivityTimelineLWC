public class LeadTriggerHandler {

    public static void normalizeCountryCodes(List<Lead> leads) {
        // Load valid country codes from Custom Metadata (Country__mdt)
        Set<String> validCodes = new Set<String>();
        for (Country__mdt cc : [SELECT Country_Code__c FROM Country__mdt]) {
            validCodes.add(cc.Country_Code__c);
        }

        for (Lead lead : leads) {
            // === Normalize Country Code Phone Field ===
            String inputCode = lead.Country_Code_Phone__c;

            if (String.isBlank(inputCode)) {
                lead.Country_Code_Phone__c = '+65';
            } else {
                inputCode = inputCode.trim();

                // Retain '+' only if it's the first character, remove all other non-digits
                if (inputCode.startsWith('+')) {
                    inputCode = '+' + inputCode.substring(1).replaceAll('[^\\d]', '');
                } else if (inputCode.startsWith('00')) {
                    inputCode = '+' + inputCode.substring(2).replaceAll('[^\\d]', '');
                } else {
                    inputCode = inputCode.replaceAll('[^\\d]', '');
                    if (inputCode.length() <= 3 && Pattern.matches('^\\d+$', inputCode)) {
                        inputCode = '+' + inputCode;
                    }
                }

                // Validate against known codes
                lead.Country_Code_Phone__c = validCodes.contains(inputCode) ? inputCode : '+65';
            }

            // === Normalize Phone Field ===
            if (!String.isBlank(lead.Phone)) {
                String cleanedPhone = lead.Phone.replaceAll('[^\\d]', '');
                lead.Phone = String.isNotBlank(cleanedPhone) ? cleanedPhone : null;
            }
        }
    }
}
