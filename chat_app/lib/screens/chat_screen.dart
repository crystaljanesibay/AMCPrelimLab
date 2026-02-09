import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  final String persona;
  final String language;
  final String? chatId;

  const ChatScreen({
    super.key,
    required this.persona,
    required this.language,
    this.chatId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool loading = false;
  String? _currentChatId;

  Timer? _typingTimer;
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();

    if (widget.chatId != null) {
      _currentChatId = widget.chatId;
      _loadMessages();
    } else {
      _initializeChatSession();
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  /// Load messages from Firestore if opening an existing chat
  Future<void> _loadMessages() async {
    if (_currentChatId == null) return;

    try {
      final snapshot = await _firestore
          .collection('chats')
          .doc(_currentChatId)
          .collection('messages')
          .orderBy('timestamp')
          .get();

      final loadedMessages = snapshot.docs.map((doc) {
        final data = doc.data();
        return ChatMessage(
          text: data['text'] ?? '',
          role: data['role'] ?? 'model',
          timestamp: (data['timestamp'] as Timestamp).toDate(),
        );
      }).toList();

      setState(() {
        messages.clear();
        messages.addAll(loadedMessages);
      });

      _scrollToBottom();
    } catch (e) {
      debugPrint("Error loading messages: $e");
    }
  }

  /// Initialize new chat session
  Future<void> _initializeChatSession() async {
    try {
      String userId = "temp_user_001";

      final chatRef = await _firestore.collection('chats').add({ //
        'userId': userId,
        'persona': widget.persona,
        'language': widget.language,
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
      });

      setState(() => _currentChatId = chatRef.id);

      await _firestore.collection('history').add({
        'chatId': chatRef.id,
        'userId': userId,
        'persona': widget.persona,
        'title': '${widget.persona} Persona - Legal...',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('users').doc(userId).set({
        'lastActive': FieldValue.serverTimestamp(),
        'userId': userId,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Firebase Error: $e");
    }
  }

  /// Save a message to Firestore
  Future<void> _saveMessageToFirebase(ChatMessage msg) async {
    if (_currentChatId == null) return;

    try {
      await _firestore
          .collection('chats')
          .doc(_currentChatId)
          .collection('messages')
          .add({
        'text': msg.text,
        'role': msg.role,
        'timestamp': msg.timestamp,
      });

      await _firestore.collection('chats').doc(_currentChatId).update({
        'lastMessage': msg.text,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error saving message: $e");
    }
  }

  void _startTypingAnimation() {
    _typingTimer?.cancel();
    _typingTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      setState(() {
        _dotCount = _dotCount == 3 ? 1 : _dotCount + 1;
      });
    });
  }

  void _stopTypingAnimation() {
    _typingTimer?.cancel();
    _dotCount = 1;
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

  /// Sends a user message and fetches AI reply
  Future<void> send(String text) async { //
    final userMessage = ChatMessage(
      text: text,
      role: 'user',
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(userMessage);
      loading = true;
    });

    _saveMessageToFirebase(userMessage);

    _startTypingAnimation();
    _scrollToBottom();

    // Call Gemini
    final reply = await GeminiService.sendMultiTurnMessage(
      messages,
      widget.persona,
      widget.language,
    );

    _stopTypingAnimation();

    final modelMessage = ChatMessage(
      text: reply,
      role: 'model',
      timestamp: DateTime.now(),
    );

    setState(() {
      messages.add(modelMessage);
      loading = false;
    });

    _saveMessageToFirebase(modelMessage);
    _scrollToBottom();
  }




  /// Typing indicator bubble
  Widget _typingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF4F6F63),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Typing${'.' * _dotCount}',
          style: GoogleFonts.poppins(fontSize: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.persona,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: Colors.black.withOpacity(0.6),
        actions: [

          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              setState(() => messages.clear());
              _scrollToBottom();
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/brain_bg.jpg'),
            repeat: ImageRepeat.repeat,
            opacity: 0.06,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: messages.length + (loading ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == messages.length && loading) {
                    return _typingBubble();
                  }
                  return MessageBubble(message: messages[i]);
                },
              ),
            ),
            InputBar(onSendMessage: send),
          ],
        ),
      ),
    );
  }
}
