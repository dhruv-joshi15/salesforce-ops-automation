// creating a class to import accounts from the nursing home dataset
public with sharing class AccountDataImporter {

    // defining a public method to start importing
    public static void importAccounts() {

        // getting the CSV static resource as a blob
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'NursingHomesCSV' LIMIT 1];
        // converting the blob to a string
        String csvData = resource.Body.toString();

        // splitting the CSV data into lines
        List<String> lines = csvData.split('\n');

        // creating a list to store new accounts
        List<Account> newAccounts = new List<Account>();

        // looping through each line starting from second row (skipping header)
        for (Integer i = 1; i < lines.size(); i++) {
            // skipping empty lines
            if (String.isBlank(lines[i])) continue;

            // splitting each line by comma
            List<String> cols = lines[i].split(',');

            // validating column count
            if (cols.size() < 8) continue;

            // checking if account with same CMS ID already exists
            List<Account> existingList = [SELECT Id FROM Account WHERE CMS_Facility_ID__c = :cols[0] LIMIT 1];
            if (!existingList.isEmpty()) {
                // skipping if already exists
                continue;
            }

            // creating a new account record
            Account acc = new Account();
            // adding field values
            acc.CMS_Facility_ID__c = cols[0];
            acc.Name = cols[1];
            acc.City__c = cols[2];
            acc.State__c = cols[3];
            acc.County__c = cols[4];
            acc.Ownership_Type__c = cols[5];
            acc.Number_of_Facilities_in_Chain__c = Integer.valueOf(cols[6]);
            acc.Total_Nursing_Staff_Turnover__c = Decimal.valueOf(cols[7]);

            // adding account to list
            newAccounts.add(acc);
        }

        // inserting all new accounts
        if (!newAccounts.isEmpty()) {
            insert newAccounts;
            System.debug('Inserted ' + newAccounts.size() + ' new accounts.');
        } else {
            System.debug('No new accounts to insert.');
        }
    }
}
