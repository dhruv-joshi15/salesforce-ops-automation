// creating invocable launcher for administrator contacts import
public with sharing class ImportContactsLauncher {
    @InvocableMethod(label='Import Administrator Contacts')
    public static void run(List<String> none) {
        // starting contact import
        ContactDataImporter.importContacts();
    }
}
