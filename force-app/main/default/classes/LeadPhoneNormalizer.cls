public class LeadPhoneNormalizer {

    private static final String DEFAULT_COUNTRY_CODE = '+65';

    public static void normalize(Lead lead) {
        if (lead == null) return;

        // Load valid country codes from Custom Metadata
        Set<String> validCodes = new Set<String>();
        for (Country__mdt cc : [SELECT Country_Code__c FROM Country__mdt]) {
            validCodes.add(cc.Country_Code__c);
        }

        // Normalize Country_Code_Phone__c
        String inputCode = lead.Country_Code_Phone__c;

        if (String.isBlank(inputCode)) {
            lead.Country_Code_Phone__c = DEFAULT_COUNTRY_CODE;
        } else {
            inputCode = inputCode.trim();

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

            lead.Country_Code_Phone__c = validCodes.contains(inputCode) ? inputCode : DEFAULT_COUNTRY_CODE;
        }

        // Normalize Phone
        if (!String.isBlank(lead.MobilePhone)) {
            String cleanedPhone = lead.MobilePhone.replaceAll('[^\\d]', '');
            lead.MobilePhone = String.isNotBlank(cleanedPhone) ? cleanedPhone : null;
        }
    }
}
