// creating a class to import administrator contacts
public with sharing class ContactDataImporter {

    // defining a public method to start importing
    public static void importContacts() {

        // getting the CSV static resource as a blob
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'AdminContactsCSV' LIMIT 1];
        // converting blob to string
        String csvData = resource.Body.toString();

        // splitting CSV data into lines
        List<String> lines = csvData.split('\n');

        // creating list to store new contacts
        List<Contact> newContacts = new List<Contact>();

        // looping through each line starting from second (skipping header)
        for (Integer i = 1; i < lines.size(); i++) {
            if (String.isBlank(lines[i])) continue;

            List<String> cols = lines[i].split(',');
            if (cols.size() < 4) continue;

            String cmsId = cols[0];
            String adminName = cols[1];
            String adminEmail = cols[2];
            String adminPhone = cols[3];

            // finding the related account
            List<Account> accList = [SELECT Id FROM Account WHERE CMS_Facility_ID__c = :cmsId LIMIT 1];
            if (accList.isEmpty()) continue;

            Account acc = accList[0];

            // checking if a contact with title Administrator already exists
            List<Contact> existing = [
                SELECT Id, Title, IsActive__c
                FROM Contact
                WHERE AccountId = :acc.Id AND Title = 'Administrator'
                LIMIT 1
            ];

            if (!existing.isEmpty()) {
                Contact existingAdmin = existing[0];
                // checking if admin differs
                if (existingAdmin.Email != adminEmail) {
                    // marking the old contact as inactive
                    existingAdmin.IsActive__c = false;
                    update existingAdmin;
                } else {
                    // skipping duplicate
                    continue;
                }
            }

            // creating new contact
            Contact c = new Contact();
            c.AccountId = acc.Id;
            c.LastName = adminName;
            c.Title = 'Administrator';
            c.Email = adminEmail;
            c.Phone = adminPhone;
            // adding to list
            newContacts.add(c);
        }

        // inserting new contacts
        if (!newContacts.isEmpty()) {
            insert newContacts;
            System.debug('Inserted ' + newContacts.size() + ' contacts.');
        } else {
            System.debug('No new contacts to insert.');
        }
    }
}
