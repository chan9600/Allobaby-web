
import 'package:animated_icon/animated_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';
import 'package:savemom/controllers/AllobotController.dart';
import 'package:savemom/features/allobot/report_button.dart';



class Allobot extends StatefulWidget {
  const Allobot({super.key});

  @override
  _AllobotState createState() => _AllobotState();
}

class _AllobotState extends State<Allobot> {
  final ScrollController _scrollController = ScrollController();



  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  String _generateResponse(String query) {
    // Placeholder for actual AI response generation
    return "### Regarding: $query\n\n"
           "Here's some information about your query:\n\n"
           "1. **Key Point 1**: Important medical fact\n"
           "2. **Key Point 2**: Another crucial detail\n\n"
           "```\n"
           "Some statistical data or code snippet if relevant\n"
           "```\n\n"
           "_Remember to consult with a healthcare professional for personalized advice._";
  }

  Allobotcontroller controller = Get.put(Allobotcontroller());

  @override
  Widget build(BuildContext context) {

    final PrimaryColor = Theme.of(context).primaryColor;


    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text('Allobot'.tr, style: 
          TextStyle(color: PrimaryColor, fontWeight: FontWeight.w600)
          // GoogleFonts.poppins(color: PrimaryColor, fontWeight: FontWeight.w600)
      
          
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: PrimaryColor),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            // IconButton(
            //   icon: Icon(Icons.more_vert, color: PrimaryColor),
            //   onPressed: () {},
            // ),
          ],
        ),
        body: Column(
          children: [
            GetBuilder<Allobotcontroller>(builder: (controller)=>
            Expanded(
              child: ListView.builder(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                controller: _scrollController,
                itemCount: controller.convs.length,
                itemBuilder: (context, index) {
                  var d = controller.convs[index];
      
                  return ChatMessage(text: d["msg"], isUserMessage: d["user"]);
      
                },
              ),
            )),
            GetBuilder<Allobotcontroller>(builder: (controller)=>
            controller.aithinking?buildAIThinkingWidget(PrimaryColor):Container()),
            _buildInputArea(PrimaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(primaryColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              autofocus: true,
              controller: controller.input,
              decoration: InputDecoration(
                hintText: 'Ask Allobot a question...'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              style: 
              TextStyle(fontSize: 16),
              // GoogleFonts.poppins(fontSize: 16),
            ),
          ),
          SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.send, color: Colors.white),
              onPressed: () {
                _scrollToBottom();
                controller.converseWithAI();},
            ),
          ),
        ],
      ),
    );
  }

Widget buildAIThinkingWidget(primaryColor) {
  return Container(
    padding: EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
            AnimateIcon(
            key: UniqueKey(),
            onTap: () {},
            iconType: IconType.continueAnimation,
            height: 70,
            width: 70,
            color: primaryColor,
            animateIcon: AnimateIcons.chatMessage,
        ),
        SizedBox(height: 16),


        Text(
          'Thinking...'.tr,
          // style: GoogleFonts.poppins
          style: 
          TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          ),
        ),

        SizedBox(height: 8),

        // Subtext (Optional)
        Text(
          'Your maternal AI assistant is processing your question'.tr,
          textAlign: TextAlign.center,
          style: 
          // GoogleFonts.poppins
          TextStyle
          (
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 16),


 
      ],
    ),
  );
}


}

class ChatMessage extends StatelessWidget {
  final String text;
  final bool isUserMessage;

  const ChatMessage({super.key, required this.text, required this.isUserMessage});

  @override
  Widget build(BuildContext context) {

    final primaryColor = Theme.of(context).primaryColor;
    final accentColor = Colors.grey;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isUserMessage)
            Container(
              alignment: Alignment.center,
              child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border.all(color: primaryColor),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  text.tr,
                  style:TextStyle
                 //GoogleFonts.poppins//
                 (color: primaryColor, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              color: Colors.grey[100],
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.
                    only(left: 16, right: 16, top: 16, bottom: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: accentColor.withOpacity(0.2),
                              child: Icon(Icons.medical_services, color: primaryColor),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Allobot'.tr,
                              style: 
                              TextStyle
                              (fontWeight: FontWeight.w600, fontSize: 16, color: primaryColor),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        MarkdownBody(
                          data: text,
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(fontSize: 16),
                            h1: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor),
                            h2: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor),
                            h3: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                            code: 
                            // GoogleFonts.robotoMono
                            TextStyle
                            (fontSize: 14, backgroundColor: Colors.grey[200]),
                            em: TextStyle(color: Colors.black87),
                            strong: TextStyle(color: primaryColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: 
                  ReportIconButton(response:text))
                ],
              ),
            ),
        
        ],
      ),
    );
  }
}