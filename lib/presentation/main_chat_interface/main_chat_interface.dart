import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/chat_app_bar_widget.dart';
import './widgets/message_bubble_widget.dart';
import './widgets/message_context_menu_widget.dart';
import './widgets/message_input_widget.dart';
import './widgets/quick_actions_bottom_sheet_widget.dart';
import './widgets/typing_indicator_widget.dart';

class MainChatInterface extends StatefulWidget {
  const MainChatInterface({super.key});

  @override
  State<MainChatInterface> createState() => _MainChatInterfaceState();
}

class _MainChatInterfaceState extends State<MainChatInterface>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final Dio _dio = Dio();

  List<Map<String, dynamic>> _messages = [];
  List<String> _bookmarkedMessages = [];
  String _currentSubject = 'Mathematics';
  bool _isTyping = false;
  bool _isConnected = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Mock educational responses for different subjects
  final Map<String, List<String>> _mockResponses = {
    'Mathematics': [
      'Great question! Let me break this down step by step. In mathematics, we often start with the fundamentals and build upon them.',
      'This is a classic problem in algebra. The key is to isolate the variable by performing the same operation on both sides of the equation.',
      'Remember the order of operations: PEMDAS (Parentheses, Exponents, Multiplication, Division, Addition, Subtraction).',
      'Geometry involves understanding shapes, angles, and spatial relationships. Let\'s visualize this problem together.',
      'Calculus deals with rates of change and areas under curves. This concept is fundamental to understanding motion and optimization.',
    ],
    'Science': [
      'Excellent observation! In science, we use the scientific method to understand the natural world around us.',
      'This phenomenon can be explained through the laws of physics. Let me walk you through the underlying principles.',
      'Chemistry is all about atoms and molecules interacting. Think of it like a dance between different elements.',
      'Biology studies living organisms and their interactions. Every living thing follows certain patterns and rules.',
      'The scientific method involves observation, hypothesis formation, experimentation, and conclusion.',
    ],
    'History': [
      'That\'s a fascinating period in history! Understanding the context of that time helps us see the bigger picture.',
      'Historical events are often interconnected. What happened before this event that might have influenced it?',
      'Primary sources from that era give us direct insight into how people lived and thought during that time.',
      'This historical figure played a crucial role in shaping the events of their time. Let\'s explore their motivations.',
      'History teaches us valuable lessons about human nature, society, and the consequences of our actions.',
    ],
    'Literature': [
      'What an insightful analysis! Literature allows us to explore the human condition through storytelling.',
      'The author uses various literary devices here to convey deeper meaning. Let\'s examine the symbolism.',
      'Character development is crucial in this work. Notice how the protagonist changes throughout the story.',
      'The theme you\'ve identified is central to understanding the author\'s message. How does it relate to the plot?',
      'Poetry uses rhythm, rhyme, and imagery to create emotional impact. Let\'s analyze the structure together.',
    ],
  };

  @override
  void initState() {
    super.initState();
    _initializeChat();
    _setupConnectivityListener();
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    await _loadChatHistory();
    await _loadBookmarks();

    // Add welcome message if no previous chat
    if (_messages.isEmpty) {
      setState(() {
        _messages.add({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'message':
              'Hello! I\'m TeachBot, your AI teaching assistant. I\'m here to help you learn $_currentSubject. What would you like to explore today?',
          'isUser': false,
          'timestamp': DateTime.now(),
          'subject': _currentSubject,
        });
      });
      await _saveChatHistory();
    }
  }

  Future<void> _setupConnectivityListener() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isConnected = connectivityResult != ConnectivityResult.none;
    });

    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      setState(() {
        _isConnected = results.isNotEmpty && !results.contains(ConnectivityResult.none);
      });

      if (!_isConnected) {
        _showToast('No internet connection. Messages will be queued.');
      } else {
        _showToast('Connection restored.');
      }
    });
  }

  Future<void> _loadChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final chatData = prefs.getString('chat_history_$_currentSubject');
      if (chatData != null) {
        final List<dynamic> decodedData = json.decode(chatData);
        setState(() {
          _messages = (decodedData).map((item) {
            final messageMap = item as Map<String, dynamic>;
            return {
              ...messageMap,
              'timestamp': DateTime.parse(messageMap['timestamp'] as String),
            };
          }).toList();
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveChatHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final chatData = _messages.map((message) {
        return {
          ...message,
          'timestamp': (message['timestamp'] as DateTime).toIso8601String(),
        };
      }).toList();
      await prefs.setString(
          'chat_history_$_currentSubject', json.encode(chatData));
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _loadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarks = prefs.getStringList('bookmarked_messages') ?? [];
      setState(() {
        _bookmarkedMessages = bookmarks;
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('bookmarked_messages', _bookmarkedMessages);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    final userMessage = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'message': message,
      'isUser': true,
      'timestamp': DateTime.now(),
      'subject': _currentSubject,
    };

    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });

    _scrollToBottom();
    await _saveChatHistory();

    // Simulate AI response delay
    await Future.delayed(Duration(milliseconds: 1500 + Random().nextInt(1000)));

    if (_isConnected) {
      await _getAIResponse(message);
    } else {
      await _getOfflineResponse(message);
    }
  }

  Future<void> _getAIResponse(String userMessage) async {
    try {
      // In a real app, this would call the Gemini API
      // For now, we'll use mock responses based on subject
      final responses =
          _mockResponses[_currentSubject] ?? _mockResponses['Mathematics']!;
      final randomResponse = responses[Random().nextInt(responses.length)];

      final aiMessage = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'message': randomResponse,
        'isUser': false,
        'timestamp': DateTime.now(),
        'subject': _currentSubject,
      };

      setState(() {
        _messages.add(aiMessage);
        _isTyping = false;
      });

      _scrollToBottom();
      await _saveChatHistory();
    } catch (e) {
      await _getOfflineResponse(userMessage);
    }
  }

  Future<void> _getOfflineResponse(String userMessage) async {
    final offlineMessage = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'message':
          'I\'m currently offline, but I\'ve saved your message. I\'ll respond once the connection is restored!',
      'isUser': false,
      'timestamp': DateTime.now(),
      'subject': _currentSubject,
    };

    setState(() {
      _messages.add(offlineMessage);
      _isTyping = false;
    });

    _scrollToBottom();
    await _saveChatHistory();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showMessageContextMenu(
      BuildContext context, String messageId, String message) {
    final isBookmarked = _bookmarkedMessages.contains(messageId);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => MessageContextMenuWidget(
        message: message,
        isBookmarked: isBookmarked,
        onCopy: () => _showToast('Message copied to clipboard'),
        onBookmark: () => _toggleBookmark(messageId),
        onShare: () => _shareMessage(message),
        onReport: () => _reportMessage(messageId),
      ),
    );
  }

  void _toggleBookmark(String messageId) {
    setState(() {
      if (_bookmarkedMessages.contains(messageId)) {
        _bookmarkedMessages.remove(messageId);
        _showToast('Bookmark removed');
      } else {
        _bookmarkedMessages.add(messageId);
        _showToast('Message bookmarked');
      }
    });
    _saveBookmarks();
  }

  void _shareMessage(String message) {
    // In a real app, this would use the share plugin
    _showToast('Share functionality would open here');
  }

  void _reportMessage(String messageId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Report Issue'),
        content: Text(
            'Thank you for reporting this message. Our team will review it shortly.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showQuickActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => QuickActionsBottomSheetWidget(
        onChangeSubject: () {
          Navigator.pop(context);
          _showSubjectSelector();
        },
        onViewBookmarks: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, '/chat-history-screen');
        },
        onExportChat: () {
          Navigator.pop(context);
          _exportChat();
        },
        onClearChat: () {
          Navigator.pop(context);
          _showClearChatDialog();
        },
      ),
    );
  }

  void _showSubjectSelector() {
    final subjects = [
      'Mathematics',
      'Science',
      'History',
      'Literature',
      'Physics',
      'Chemistry'
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Subject'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: subjects
              .map((subject) => ListTile(
                    title: Text(subject),
                    leading: Radio<String>(
                      value: subject,
                      groupValue: _currentSubject,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _currentSubject = value);
                          Navigator.pop(context);
                          _initializeChat();
                        }
                      },
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _exportChat() {
    // In a real app, this would generate and download a PDF
    _showToast('Chat export functionality would work here');
  }

  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Chat'),
        content: Text(
            'Are you sure you want to delete all messages in this conversation? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearChat();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
    });
    _saveChatHistory();
    _initializeChat();
    _showToast('Chat cleared');
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.colorScheme.inverseSurface,
      textColor: AppTheme.lightTheme.colorScheme.onInverseSurface,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: ChatAppBarWidget(
        currentSubject: _currentSubject,
        onBackPressed: () => Navigator.pop(context),
        onMenuPressed: _showQuickActions,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            if (!_isConnected)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 1.h),
                color: AppTheme.lightTheme.colorScheme.errorContainer,
                child: Text(
                  'No internet connection - messages will be queued',
                  textAlign: TextAlign.center,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await _loadChatHistory();
                  _showToast('Chat history refreshed');
                },
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length && _isTyping) {
                      return TypingIndicatorWidget();
                    }

                    final message = _messages[index];
                    return MessageBubbleWidget(
                      message: message['message'] as String,
                      isUser: message['isUser'] as bool,
                      timestamp: message['timestamp'] as DateTime,
                      onLongPress: () => _showMessageContextMenu(
                        context,
                        message['id'] as String,
                        message['message'] as String,
                      ),
                    );
                  },
                ),
              ),
            ),
            MessageInputWidget(
              onSendMessage: _sendMessage,
              onImageSelected: (imagePath) {
                _sendMessage(
                    'I\'ve shared an image with you. Can you help me understand what\'s in it?');
              },
              onVoiceRecorded: (audioPath) {
                _sendMessage(
                    'I\'ve recorded a voice message. Can you help me with my question?');
              },
            ),
          ],
        ),
      ),
    );
  }
}