import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CareerChatbot extends StatefulWidget {
  const CareerChatbot({super.key});

  @override
  State<CareerChatbot> createState() => _CareerChatbotState();
}

class _CareerChatbotState extends State<CareerChatbot> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<Map<String, String>> chat = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    chat.add({
      "role": "assistant",
      "text":
          "👋 Hi! I'm your Career Assistant powered by Gemini.\n\nI can help you with:\n• Career guidance\n• Job search advice\n• Skill recommendations\n• Resume tips\n\nHow can I assist you today?",
    });
  }

  Future<void> sendMessage(String text) async {
    setState(() {
      chat.add({"role": "user", "text": text});
      loading = true;
    });

    _scrollDown();

    try {
      final reply = await ApiService.sendMessage(text);
      setState(() {
        chat.add({"role": "assistant", "text": reply});
      });
    } catch (_) {
      setState(() {
        chat.add({
          "role": "assistant",
          "text":
              "⚠️ Sorry, I'm having trouble connecting right now. Please try again later.",
        });
      });
    }

    setState(() => loading = false);
    _scrollDown();
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          // 🔹 HEADER
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              bottom: 20,
              left: 20,
              right: 20,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Color(0xFF04BEFE),
                    size: 28,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Career Assistant",
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Color(0xFF04BEFE)),
                  onPressed: () {
                    setState(() {
                      chat.clear();
                      chat.add({
                        "role": "assistant",
                        "text":
                            "👋 Hi! I'm your Career Assistant powered by Gemini.\n\nHow can I help you today?",
                      });
                    });
                  },
                ),
              ],
            ),
          ),

          // 💬 CHAT MESSAGES
          Expanded(
            child: Container(
              color: Colors.grey.shade50,
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: chat.length,
                itemBuilder: (_, i) {
                  final msg = chat[i];
                  final isUser = msg["role"] == "user";

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: isUser
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isUser) ...[
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.smart_toy,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isUser ? theme.primaryColor : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isUser ? 16 : 4),
                                bottomRight: Radius.circular(isUser ? 4 : 16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              msg["text"]!,
                              style: TextStyle(
                                fontSize: 14,
                                color: isUser ? Colors.white : Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                        if (isUser) ...[
                          const SizedBox(width: 8),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.grey.shade200,
                            child: const Icon(Icons.person, size: 18),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // 🔄 LOADING INDICATOR
          if (loading)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade50,
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(theme.primaryColor),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "AI is thinking...",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),

          // ✍ INPUT BAR
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: "Ask me anything about careers...",
                        border: InputBorder.none,
                        hintStyle: TextStyle(fontSize: 14),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (text) {
                        if (text.trim().isEmpty) return;
                        sendMessage(text.trim());
                        controller.clear();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                    onPressed: () {
                      if (controller.text.trim().isEmpty) return;
                      sendMessage(controller.text.trim());
                      controller.clear();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
