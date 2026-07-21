@RestResource(urlMapping='/SparkNestEnquiryAPI/*')
global with sharing class SparkNestEnquiryAPI {

    global class RequestWrapper {
        public String customerName;
        public String email;
        public String phone;
        public Decimal budget;
        public Id productId;
        
    }

    global class ResponseWrapper {
        public Boolean success;
        public String message;
        public Id contactId;
        public Id enquiryId;
    }

    @HttpPost
    global static ResponseWrapper createEnquiry() {

        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        ResponseWrapper response = new ResponseWrapper();

        RequestWrapper input;
        try {
            input = (RequestWrapper) JSON.deserialize(
                req.requestBody.toString(),
                RequestWrapper.class
            );
        } catch (Exception e) {
            res.statusCode = 400;
            response.success = false;
            response.message = 'Invalid JSON body: ' + e.getMessage();
            return response;
        }

        // Validate Email
        if (String.isBlank(input.email)) {
            res.statusCode = 400;
            response.success = false;
            response.message = 'Email is required';
            return response;
        }

        try {
            // Find existing Contact by Email, else create one
            Contact con;
            List<Contact> contactList = [
                SELECT Id
                FROM Contact
                WHERE Email = :input.email
                LIMIT 1
            ];

            if (contactList.isEmpty()) {
                con = new Contact(
                    LastName = String.isNotBlank(input.customerName) ? input.customerName : 'Website Enquiry',
                    Email = input.email,
                    Phone = input.phone
                );
                insert con;
            } else {
                con = contactList[0];
            }

            // Build the Enquiry record using ONLY fields that exist on your org's object
            Enquiry__c enq = new Enquiry__c(
                Name = String.isNotBlank(input.customerName)
                        ? input.customerName + ' Enquiry'
                        : 'Website Enquiry',   // required Text(80) field
                Customer_Name__c   = input.customerName,
                Email__c           = input.email,
                Customer_Budget__c = input.budget,
                Product__c         = input.productId
                
            );

            insert enq;

            res.statusCode = 200;
            response.success   = true;
            response.message   = 'Enquiry Created Successfully';
            response.contactId = con.Id;
            response.enquiryId = enq.Id;

        } catch (Exception e) {
            res.statusCode = 500;
            response.success = false;
            response.message = 'Error creating enquiry: ' + e.getMessage();
        }

        return response;
    }
}