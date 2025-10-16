trigger AccountAutoAssign on Account (before insert, before update) {
    Map<String, String> territoryToUsername = new Map<String, String>{
        'California'   => 'carep@clipboard.dev',
        'Illinois'     => 'carepo@clipboard.dev',
        'Pennsylvania' => 'parep@clipboard.dev',
        'Ohio'         => 'ohrep@clipboard.dev',
        'New York'     => 'nyrep@clipboard.dev'
    };

    Set<String> usernames = new Set<String>(territoryToUsername.values());
    Map<String, Id> usernameToId = new Map<String, Id>();

    for (User u : [
        SELECT Id, Username
        FROM User
        WHERE Username IN :usernames AND IsActive = true
    ]) {
        usernameToId.put(u.Username, u.Id);
    }

    Map<String, Id> territoryToOwnerId = new Map<String, Id>();
    for (String territory : territoryToUsername.keySet()) {
        String uname = territoryToUsername.get(territory);
        if (usernameToId.containsKey(uname)) {
            territoryToOwnerId.put(territory, usernameToId.get(uname));
        }
    }

    for (Account acc : Trigger.new) {
        if (acc.Territory__c != null && territoryToOwnerId.containsKey(acc.Territory__c)) {
            acc.OwnerId = territoryToOwnerId.get(acc.Territory__c);
        }
    }
}
