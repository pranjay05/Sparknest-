@RestResource(urlMapping='/sparknest/deviceAlerts/*')

global with sharing class DeviceAlertAPI {
 
    global class DeviceRequest {

        public String deviceSerialNumber;

        public String status;

    }
 
    global class ResponseWrapper {

        public List<String> updated = new List<String>();

        public List<String> logged = new List<String>();

    }
 
    @HttpPost

    global static ResponseWrapper processAlerts() {
 
        List<DeviceRequest> requests =

            (List<DeviceRequest>)JSON.deserialize(

                RestContext.request.requestBody.toString(),

                List<DeviceRequest>.class

            );
 
        Set<String> serialNumbers = new Set<String>();
 
        for (DeviceRequest req : requests) {

            serialNumbers.add(req.deviceSerialNumber);

        }
 
        Map<String, Device__c> deviceMap = new Map<String, Device__c>();
 
        for (Device__c d : [

            SELECT Id,

                   Device_Serial_Number__c,

                   Status__c

            FROM Device__c

            WHERE Device_Serial_Number__c IN :serialNumbers

        ]) {

            deviceMap.put(d.Device_Serial_Number__c, d);

        }
 
        List<Device__c> devicesToUpdate = new List<Device__c>();

        List<Device_Alert_Log__c> logs = new List<Device_Alert_Log__c>();
 
        ResponseWrapper response = new ResponseWrapper();
 
        for (DeviceRequest req : requests) {
 
            if (deviceMap.containsKey(req.deviceSerialNumber)) {
 
                Device__c device = deviceMap.get(req.deviceSerialNumber);

                device.Status__c = req.status;
 
                devicesToUpdate.add(device);

                response.updated.add(req.deviceSerialNumber);
 
            } else {
 
                Device_Alert_Log__c log = new Device_Alert_Log__c();
 
                log.Device_Serial_Number__c = req.deviceSerialNumber;

                log.Status__c = req.status;

                log.Message__c = 'Device not found';
 
                logs.add(log);

                response.logged.add(req.deviceSerialNumber);

            }

        }
 
        if (!devicesToUpdate.isEmpty()) {

            update devicesToUpdate;

        }
 
        if (!logs.isEmpty()) {

            insert logs;

        }
 
        return response;

    }

}