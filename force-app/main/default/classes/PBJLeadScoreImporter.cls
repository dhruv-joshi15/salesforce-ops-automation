// creating a class to import PBJ contractor hours and calculate lead scores
public with sharing class PBJLeadScoreImporter {

    // defining a public method to start importing
    public static void importAndScore() {

        // getting the CSV static resource
        StaticResource resource = [SELECT Body FROM StaticResource WHERE Name = 'PBJHoursCSV' LIMIT 1];
        String csvData = resource.Body.toString();

        // splitting lines
        List<String> lines = csvData.split('\n');

        // looping through each line except header
        for (Integer i = 1; i < lines.size(); i++) {
            if (String.isBlank(lines[i])) continue;
            List<String> cols = lines[i].split(',');

            if (cols.size() < 5) continue;

            String cmsId = cols[0];

            // finding matching account
            List<Account> accList = [SELECT Id, PBJ_Q1_Hours__c, PBJ_Q2_Hours__c, PBJ_Q3_Hours__c, PBJ_Q4_Hours__c,
                                            Number_of_Facilities_in_Chain__c, Total_Nursing_Staff_Turnover__c
                                     FROM Account
                                     WHERE CMS_Facility_ID__c = :cmsId LIMIT 1];

            if (accList.isEmpty()) continue;

            Account acc = accList[0];

            // assigning PBJ hours from CSV
            acc.PBJ_Q1_Hours__c = Decimal.valueOf(cols[1]);
            acc.PBJ_Q2_Hours__c = Decimal.valueOf(cols[2]);
            acc.PBJ_Q3_Hours__c = Decimal.valueOf(cols[3]);
            acc.PBJ_Q4_Hours__c = Decimal.valueOf(cols[4]);

            // calculating average
            Decimal avgHours = (acc.PBJ_Q1_Hours__c + acc.PBJ_Q2_Hours__c + acc.PBJ_Q3_Hours__c + acc.PBJ_Q4_Hours__c) / 4;

            // starting lead score
            Integer leadScore = 0;

            // adding points for avg hours
            leadScore += Integer.valueOf(avgHours);

            // adding points for number of facilities in chain
            Decimal chain = acc.Number_of_Facilities_in_Chain__c;
            if (chain == null) chain = 0;

            if (chain == 0) leadScore += 0;
            else if (chain <= 5) leadScore += 100;
            else if (chain <= 25) leadScore += 200;
            else if (chain <= 50) leadScore += 500;
            else if (chain <= 100) leadScore += 1000;
            else leadScore += 2000;

            // adding points for staff turnover
            Decimal turnover = acc.Total_Nursing_Staff_Turnover__c;
            if (turnover == null) turnover = 0;

            if (turnover < 30) leadScore += 0;
            else if (turnover < 40) leadScore += 100;
            else if (turnover < 50) leadScore += 500;
            else if (turnover < 60) leadScore += 1000;
            else leadScore += 2000;

            // assigning final lead score
            acc.Lead_Score__c = leadScore;

            // updating account
            update acc;
        }

        System.debug('Finished calculating lead scores.');
    }
}
