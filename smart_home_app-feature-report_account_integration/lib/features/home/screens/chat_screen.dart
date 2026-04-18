import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<Map<String, dynamic>> _messages = [
    {'isUser': true, 'text': 'Hi Bobo! \u{1F916}', 'time': '09:41'},
    {
      'isUser': false,
      'text': 'Hello there! \u{1F44B} How can I assist you today?',
      'time': '09:41',
    },
    {
      'isUser': true,
      'text':
          'I just set up my Smartify account. What cool things can I do with it?',
      'time': '09:41',
    },
    {
      'isUser': false,
      'text':
          'Awesome! \u{1F389} With Smartify, you can control devices, set up automation, manage energy, and more! What are you interested in exploring first?',
      'time': '09:41',
    },
    {
      'isUser': true,
      'text': 'Hmm, tell me about automation. How can I set it up?',
      'time': '09:41',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191919)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Chat with Bobo',
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF191919)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message['isUser'] as bool;

                // Show avatar only if it's the bot and the previous message was from user
                bool showAvatar = false;
                if (!isUser) {
                  if (index == 0 || _messages[index - 1]['isUser'] == true) {
                    showAvatar = true;
                  }
                }

                return _buildMessageBubble(
                  text: message['text'] as String,
                  time: message['time'] as String,
                  isUser: isUser,
                  showAvatar: showAvatar,
                );
              },
            ),
          ),

          // Bottom Input
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF4F4F6))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9FB),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE5E5EA)),
                    ),
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Ask me anything...',
                        hintStyle: TextStyle(
                          color: Color(0xFFA1A1A5),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4159E6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    final String userText = _controller.text.trim();
    _controller.clear();

    setState(() {
      _messages.add({
        'isUser': true,
        'text': userText,
        'time': '09:41',
      });
    });

    // Mock bot response
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _messages.add({
            'isUser': false,
            'text':
                'Awesome! \u{1F389} With Smartify, you can control devices, set up automation, manage energy, and more! What are you interested in exploring first?',
            'time': '09:41',
          });
        });
      }
    });
  }

  Widget _buildMessageBubble({
    required String text,
    required String time,
    required bool isUser,
    required bool showAvatar,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (showAvatar && !isUser) ...[
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E5EA), width: 1.5),
              ),
              child: const Icon(
                Icons.smart_toy_outlined,
                color: Color(0xFF0F172A),
                size: 34,
              ),
            ),
            const SizedBox(height: 12),
          ],

          Row(
            mainAxisAlignment: isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isUser)
                const SizedBox(
                  width: 48,
                ), // Padding equivalent to bot avatar width + gap

              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isUser
                        ? const Color(0xFF4159E6)
                        : const Color(0xFFF9F9FB),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isUser ? 20 : 0),
                      bottomRight: Radius.circular(isUser ? 0 : 20),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: 20,
                        ), // Bottom padding for timestamp
                        child: Text(
                          text,
                          style: TextStyle(
                            color: isUser
                                ? Colors.white
                                : const Color(0xFF333333),
                            fontSize: 15,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Text(
                          time,
                          style: TextStyle(
                            color: isUser
                                ? Colors.white.withOpacity(0.7)
                                : const Color(0xFFA1A1A5),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (!isUser) const SizedBox(width: 48),
            ],
          ),
        ],
      ),
    );
  }
}
