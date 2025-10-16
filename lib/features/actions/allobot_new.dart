import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'dart:math' as math;
import 'package:savemom/api/requests/AIApi.dart';
import 'package:savemom/components/custom_app_bar.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/actions/suggested_topic.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/BottomQuestion.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/Controller/BottomSheetController.dart';
import 'package:savemom/features/bottom_sheet/BottomSheet/widgets/emoji.dart';
import 'package:savemom/services/ai.dart';
import 'package:savemom/services/firebase.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
class AllobotNew extends StatefulWidget {
  final bool showAppBar;
  const AllobotNew({Key? key, this.showAppBar = true}) : super(key: key);

  @override
  State<AllobotNew> createState() => _ChatPageState();
}

class _ChatPageState extends State<AllobotNew> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  late AnimationController _loadingAnimationController;

  @override
  void initState() {
    super.initState();
    _loadingAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _messages.add(
      ChatMessage(
        text: "**Hello!** I'm your AI assistant. How can I help you today?".tr,
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _loadingAnimationController.dispose();
    super.dispose();
  }

  // Helper function to limit response to 50 words
  String _limitWords(String text, int wordLimit) {
    final words = text.split(' ');
    if (words.length <= wordLimit) return text;
    
    return words.take(wordLimit).join(' ') + '...';
  }

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final userMessage = _controller.text.trim();
    _controller.clear();

    setState(() {
      _messages.add(ChatMessage(
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    _loadingAnimationController.repeat();
    _scrollToBottom();

    try {
      // final response = await _fetchChatResponse(userMessage);
      final req = await Aiapi.askAllobot(userMessage);
      // Limit response to 50 words
      final limitedResponse = req.detail;

      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: limitedResponse,
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      _loadingAnimationController.stop();
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: "**Error:** Sorry, I couldn't process your request. Please try again.".tr,
          isUser: false,
          timestamp: DateTime.now(),
          isError: true,
        ));
      });
      _loadingAnimationController.stop();
      _scrollToBottom();
    }
  }

  Future<String> _fetchChatResponse(String message) async {
    // final response = await Aiapi.getAIResponse(message);
    // return response.detail;

    String prompt = "you are allobot a medical bot , reply for medical questions only . question: $message";

    final response = await Ai().askAi(prompt);


    return response;
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Color PrimaryColor = Theme.of(context).primaryColor;

    final controller = Get.find<ConfigController>();

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
            title: Text("Allobot".tr),
          )
          : null,
        //     appBar: PreferredSize(
        // preferredSize: Size(double.infinity, AppBar().preferredSize.height),
        // child: 
        // Obx(()=>
        // CustomAppBar(controller.chatPageTitle.value,context))
        
        // ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _messages.length < 2 ?
            SuggestedTopicsScreen(fn: (value){
              _controller.text = value;
              _sendMessage();
            },)
            :
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isLoading) {
                    return Center(
                      child: LoadingAnimation(
                        controller: _loadingAnimationController,
                        colorScheme: colorScheme,
                      ),
                    );
                  }
                  return MessageBubble(
                    message: _messages[index],
                    colorScheme: colorScheme,
                    color: PrimaryColor,
                  );
                },
              ),
            ),

            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: "Ask Allobot...".tr,
                          border: InputBorder.none,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _isLoading ? null : _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoadingAnimation extends StatelessWidget {
  final AnimationController controller;
  final ColorScheme colorScheme;

  const LoadingAnimation({
    Key? key,
    required this.controller,
    required this.colorScheme,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return Transform.rotate(
                  angle: controller.value * 2 * math.pi,
                  child: CircularProgressIndicator(
                    color: colorScheme.primaryContainer,
                    strokeWidth: 4,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Getting response...".tr,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final ColorScheme colorScheme;
  final Color color;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.colorScheme,
    required this.color
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser)
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer.withValues(alpha:  0.1),
              child: Icon(Icons.assistant, color: colorScheme.primaryContainer),
            ),
          if (!message.isUser) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? colorScheme.primaryContainer
                    : message.isError
                        ? Colors.red[100]
                        : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: message.isUser 
                  ? Text(
                      message.text.tr,
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    )
                  : MarkdownBody(
                      data: message.text,
                      styleSheet: MarkdownStyleSheet(
                        p: TextStyle(
                          color: message.isError ? Colors.red[800] : Colors.black87,
                        ),
                        strong: TextStyle(
                          color: message.isError ? Colors.red[800] : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                        h1: TextStyle(
                          color: message.isError ? Colors.red[800] : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                        h2: TextStyle(
                          color: message.isError ? Colors.red[800] : Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 8),
          if (message.isUser)
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer.withValues(alpha:  0.3),
              child: Icon(Icons.person, color: color),
            ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
  });
}


Widget emojiSelectorallobot(){

  return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(20.0, 10, 20, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            
                                SizedBox(height: 10),
                                Text(
                                  "How do you feel today ?".tr,
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: PrimaryColor),
                                ),

                                // emojiSelector()
                              ],
                            ),
                          ),
                          Container(
                            height: 120.0,

                            child: GetBuilder<BottomSheetController>(
                              builder: (controller) => ListView.separated(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                scrollDirection: Axis.horizontal,
                                separatorBuilder: (context, index) =>
                                    SizedBox(width: 10),
                                itemCount: emojiList.length,
                                itemBuilder: (context, index) {
                                  final item = emojiList[index];
                                  final isSelected =
                                      controller.bottomSheetData["feeling"] ==
                                          item.title;

                                  return TextButton(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.all(14),
                                      shape: isSelected
                                          ? RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                              side: BorderSide(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                width: 1.5,
                                              ),
                                            )
                                          : null,
                                    ),
                                    onPressed: () {
                                      controller.setBottomSheetData(
                                          "feeling", item.title);
                                      Navigator.pop(context);

                                      showModalBottomSheet(
                                          isScrollControlled: true,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(12.0)),
                                          ),
                                          context: context,
                                          builder: (BuildContext context) =>
                                              SizedBox(
                                                height: Get.height / 1.2,
                                                child: bottomQuestionSheet(
                                                    context, 1),
                                                // Text("Hi")
                                              ));
                                    },
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          item.emoji,
                                          height: 58,
                                          width: 58,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Icon(Icons.error);
                                          },
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          item.title.tr,
                                          style: TextStyle(
                                            color: isSelected
                                                ? Theme.of(context).primaryColor
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        
                        
                        ],
                      );
            
}