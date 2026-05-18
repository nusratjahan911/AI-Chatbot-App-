import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

import '../models/message_model.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

    String _apiKey =
      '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';
    String _apiUrl = 'https://openrouter.ai/api/v1/chat/completions';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    setState(() {
      _messages.add(
        Message(
          content: 'Hello! I am your AI assistant. How can I help you today?',
          isUser: false,
          timestamp: DateTime.now(),
          id: _generatedId(),
        ),
      );
    });
  }

  String _generatedId() {
    return DateTime
        .now()
        .millisecondsSinceEpoch
        .toString() +
        Random().nextInt(1000).toString();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text
        .trim()
        .isEmpty) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();
    setState(() {
      _messages.add(
        Message(
          content: userMessage,
          isUser: true,
          timestamp: DateTime.now(),
          id: _generatedId(),
        ),
      );
      _isLoading = true;
    });
    _scrollToBottom();
    try {
      final response = await _callOpenRouterAPI(userMessage);
      setState(() {
        _messages.add(
          Message(
            content: response,
            isUser: false,
            timestamp: DateTime.now(),
            id: _generatedId(),
          ),
        );
      });
    } catch (e) {
      setState(() {
        _messages.add(
          Message(
            content:
            "Sorry, I couldn't process your request. Please try again.",
            isUser: false,
            timestamp: DateTime.now(),
            id: _generatedId(),
          ),
        );
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  Future<String> _callOpenRouterAPI(String message) async {
    final headers = {
      'Authorization': 'Bearer $_apiKey',
      'Content-Type': 'application/json',
      'HTTP-Referer': 'https://your_app.com/',
      'X-Title': 'AI Chat Assistant',
    };

    final body = jsonEncode({
      'model': 'deepseek/deepseek-r1:free',
      'messages': [
        {'role': 'system', 'content': 'You are a helpful Ai Assistant.'},
        {'role': 'user', 'content': message},
      ],
      'max_tokens': 2000,
      'temperature': 0.7,
    });


    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] ?? 'No response from AI';
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error']?['message'] ?? 'Failed to load response: ${response.statusCode}');
    }
  }


  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_){
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    }
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }


  Widget _buildAvatar(bool isUser) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: isUser ? LinearGradient(
            colors: [Colors.blueAccent, Colors.purple]) : LinearGradient(
            colors: [Colors.green, Colors.greenAccent]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(isUser ? Icons.person : Icons.smart_toy,
        color: Colors.white,
        size: 20,
      ),
    );
  }


  Widget _buildDot(int index) {
    return AnimatedBuilder(
        animation: _animationController, builder: (context, child) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(
            0.3 +
                (sin(_animationController.value * 2 * pi + 0.5 * index) * 0.3),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Colors.black,
              Colors.black26,
              Colors.black
            ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
        ),
        child: SafeArea(child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.blueAccent,
                        Colors.deepPurple
                      ]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.3),
                        blurRadius: 1,
                        offset: Offset(0, 4),
                      ),
                      ],
                    ),
                    child: Icon(Icons.smart_toy, color: Colors.white, size: 24),

                  ),
                  SizedBox(width: 16,),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment
                      .start,
                    children: [
                      Text("AI Assistant",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text("Ask me anything",
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  ),
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.more_vert, color: Colors.white70,),

                  ),
                ],
              ),
            ),

            Expanded(child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(horizontal: 20),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isLoading) {
                  return Padding(padding: EdgeInsets.only(bottom: 16),
                    child: Row(children: [_buildAvatar(false),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                              width: 1,
                            )
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildDot(0),
                            SizedBox(width: 4),
                            _buildDot(1),
                            SizedBox(width: 4),
                            _buildDot(2),
                          ],
                        ),
                      ),

                    ],
                    ),
                  );
                }

                return _buildMessageBubble(_messages[index]);
              },
            ),
            ),
            _buildInputArea(),


          ],
        )),
      ),

    );
  }

  Widget _buildMessageBubble(Message message) {
    return Padding(padding: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if(!message.isUser) _buildAvatar(false),
          SizedBox(width: 8),
          Flexible(child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery
                    .of(context)
                    .size
                    .width * 0.75,
              ),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: message.isUser
                    ? LinearGradient(colors: [Colors.blueAccent, Colors.purple])
                    : LinearGradient(colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ]),
                borderRadius: BorderRadius.circular(20),
                border: message.isUser ? null : Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [BoxShadow(
                  color: message.isUser
                      ? Colors.blueAccent.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
                ],
              ),
              child: message.isUser ? Text(
                message.content,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ) : GptMarkdown(
                message.content,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              )
          ),
          ),
          SizedBox(width: 8),
          if(message.isUser)
            _buildAvatar(true),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    if (_isLoading) {
      _animationController.repeat();
    } else {
      _animationController.stop();
    }
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.transparent,
      ),
      child: Row(
        children: [
          Expanded(child: Container(
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                )
            ),
            child: TextField(
              controller: _messageController,
              maxLines: null,
              onSubmitted: (value) {
                _sendMessage();
              },
              style: TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: "Type your message...",
                hintStyle: TextStyle(color: Colors.white70, fontSize: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: 20, vertical: 16),
              ),
            ),
          ),
          ),
          SizedBox(width: 12),
          GestureDetector(
            onTap: _isLoading ? null : _sendMessage,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                  gradient: _isLoading
                      ? LinearGradient(
                      colors: [
                        Colors.grey.withOpacity(0.3),
                        Colors.grey.withOpacity(0.2)
                      ])
                      : LinearGradient(
                      colors: [Colors.blueAccent, Colors.purple]),
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: _isLoading ? []: [BoxShadow(
                    color: Colors.blueAccent.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  )
                  ]
              ),
              child: Icon(
                _isLoading ? Icons.hourglass_empty :
                  Icons.send_rounded, color: Colors.white, size: 20),
            ),
          )
        ],
      ),
    );
  }
}
