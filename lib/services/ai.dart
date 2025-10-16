
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_vertexai/firebase_vertexai.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/services/firebase.dart';

class Ai {


        Future<String> askAi(String prompts) async {

        final prompt = [Content.text(prompts)];

        final response = await FirebaseAI.googleAI().generativeModel(
          model: 'gemini-2.5-flash',
        ).generateContent(prompt);

        return response.text ?? "Error Occured";
      }


  static Future<String> generateSummary(String prompt) async {
    var ai = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash',
      systemInstruction: Content.system(prompt),
    );

    final res = await ai.generateContent(
      [
        Content.text("Please provide a summary."),
      ]
    );

    return res.text ?? "No Summary Available";
  }

  static Future<String> generateHomePageSummary(String typeOfPregnancy, String lmpDate , String edDate, String deliveryDate, String averageCycleLength, int daysPassed,
MainController cont
) async {

  print(typeOfPregnancy);

  if(typeOfPregnancy=="skip")
  {
    return "No Summary Available";
  }


  String prompt = "";


  switch(typeOfPregnancy){
  case "notpregnant":
    int avglen = int.tryParse(averageCycleLength) ?? 30;
    int cday = DateTime.parse(lmpDate).difference(DateTime.now()).inDays;
    int days = cday % avglen;
    

      prompt = "health tips for women on their ${daysPassed}th day of ${avglen}th day period cycle window  .talk naturally give concise summary or suggestion . dont give in md format.give short summary 3 lines";
    break;

  case "pregnant":
    prompt = """women with ${daysPassed}th day of pregnancy - ${daysPassed/7}th week 
     summarize this with health tips.talk naturally . dont give in md format . respond in 3 lines""";
    break;


  case "withbaby":
    prompt="iam a women with baby aged ${daysPassed /30} month .talk naturally . dont give in md format. summarize this with heath tips for the baby, respond in 3 lines";
    break;
  }

   var ai = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-2.5-flash',
        systemInstruction: Content.system(prompt),
      );
  

  final res = await  ai.generateContent(
    [
    Content.text("Please provide a summary."),
    ]
  );

  return res.text ?? "No Summary Available";

}


}