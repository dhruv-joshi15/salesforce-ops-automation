// creating invocable launcher for PBJ hours import and lead scoring
public with sharing class ImportPBJLauncher {
    @InvocableMethod(label='Import PBJ Hours And Score')
    public static void run(List<String> none) {
        // starting PBJ import and scoring
        PBJLeadScoreImporter.importAndScore();
    }
}
