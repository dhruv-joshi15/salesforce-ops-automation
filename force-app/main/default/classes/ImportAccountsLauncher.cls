// creating invocable launcher for nursing home accounts import
public with sharing class ImportAccountsLauncher {
    @InvocableMethod(label='Import Nursing Home Accounts')
    public static void run(List<String> none) {
        // starting account import
        AccountDataImporter.importAccounts();
    }
}
