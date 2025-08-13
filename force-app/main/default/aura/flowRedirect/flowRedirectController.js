({
    invoke : function(component, event, helper) {
        var recordId = component.get("v.recordId");
        var redirectUrl = component.get("v.redirectUrl");

        // Display the success toast message
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "Your action was successful.",
            "type": "success",
            "mode": "dismissible"
        });
        toastEvent.fire();

        // Use $A.enqueueAction to ensure proper sequencing
        var action = component.get("c.handleRedirect");
        $A.enqueueAction(action);
    },

    handleRedirect : function(component, event, helper) {
        var recordId = component.get("v.recordId");
        var redirectUrl = component.get("v.redirectUrl");

        if (redirectUrl) {
            // Redirect to a custom URL
            var navService = component.find("navService");
            var pageRef = {
                type: "standard__webPage",
                attributes: {
                    url: redirectUrl
                }
            };
            navService.navigate(pageRef, true);
        } else if (recordId) {
            // Redirect to the record page
            var redirect = $A.get("e.force:navigateToSObject");
            redirect.setParams({
                "recordId": recordId
            });
            redirect.fire();
        }
    }
})