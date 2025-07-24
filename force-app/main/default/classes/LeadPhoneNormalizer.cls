// This class normalizes phone numbers for leads by ensuring they are in a consistent format
// with a valid country code and cleaned phone number. It uses custom metadata to validate country codes

public class LeadPhoneNormalizer {

    private static final String DEFAULT_COUNTRY_CODE = '+65';

    /**
     * Returns a normalized string in format: <countryCode><phone>
     */
    public static String normalize(String countryCode, String phone) {
        // Load valid country codes from Custom Metadata
        Set<String> validCodes = new Set<String>();
        for (Country__mdt cc : [SELECT Country_Code__c FROM Country__mdt]) {
            validCodes.add(cc.Country_Code__c);
        }

        // --- Normalize Country Code ---
        String inputCode = String.isBlank(countryCode) ? DEFAULT_COUNTRY_CODE : countryCode.trim();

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

        inputCode = validCodes.contains(inputCode) ? inputCode : DEFAULT_COUNTRY_CODE;

        // --- Normalize Phone ---
        String cleanedPhone = String.isBlank(phone) ? '' : phone.replaceAll('[^\\d]', '');

        // Return combined normalized value
        return inputCode + cleanedPhone;
    }
}

// This class normalizes phone numbers for leads by ensuring they are in a consistent format
// with a valid country code and cleaned phone number. It uses custom metadata to validate country codes