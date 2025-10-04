import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:nyaynetra/services/openrouter_service.dart';
import 'package:nyaynetra/config/constants.dart';
import 'dart:async';

class ChatBotScreen extends StatefulWidget {
  const ChatBotScreen({super.key});

  @override
  State<ChatBotScreen> createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen>
    with TickerProviderStateMixin {
  final TextEditingController queryController = TextEditingController();
  final List<Map<String, dynamic>> messages = [];
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();
  File? _selectedFile;
  String? _fileName;

  late AnimationController _typingController;
  Timer? _typingTimer;
  int _typingDots = 0;

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _typingController.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _startTypingIndicator() {
    _typingTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (mounted) {
        setState(() {
          _typingDots = (_typingDots + 1) % 4;
        });
      }
    });
  }

  void _stopTypingIndicator() {
    _typingTimer?.cancel();
    setState(() {
      _typingDots = 0;
    });
  }

  Future<void> sendMessage() async {
    if (queryController.text.trim().isEmpty) return;

    final String userMessage = queryController.text.trim();
    queryController.clear();

    setState(() {
      messages.add({
        'text': userMessage,
        'isBot': false,
        'timestamp': DateTime.now(),
      });
      _isLoading = true;
    });

    _startTypingIndicator();

    // Scroll to bottom after adding user message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    try {
      final String botResponse = await OpenRouterService.askLegalQuestion(
          userMessage,
          conversationHistory: messages);

      _stopTypingIndicator();
      setState(() {
        messages.add({
          'text': botResponse,
          'isBot': true,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });

      // Scroll to bottom after bot response
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    } catch (e) {
      _stopTypingIndicator();
      setState(() {
        messages.add({
          'text': 'Sorry, I encountered an error. Please try again later.',
          'isBot': true,
          'timestamp': DateTime.now(),
          'isError': true,
        });
        _isLoading = false;
      });
    }
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final bool isBot = message['isBot'];
    final bool isError = message['isError'] ?? false;
    final String text = message['text'];

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 300),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(isBot ? -50 * (1 - value) : 50 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          mainAxisAlignment:
              isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
          children: [
            if (isBot)
              CircleAvatar(
                backgroundColor: Colors.blueGrey,
                child: Text(
                  'D',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isError
                      ? Colors.red[100]
                      : isBot
                          ? Colors.blueGrey[50]
                          : Colors.blue[100],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomLeft:
                        isBot ? Radius.circular(4) : Radius.circular(20),
                    bottomRight:
                        isBot ? Radius.circular(20) : Radius.circular(4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isBot && !isError)
                      Text(
                        'Dharma - Legal Expert',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey[800],
                          fontSize: 12,
                        ),
                      ),
                    SizedBox(height: 4),
                    Text(
                      text,
                      style: TextStyle(
                        color: isError ? Colors.red[800] : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _formatTime(message['timestamp']),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isBot) SizedBox(width: 8),
            if (!isBot)
              CircleAvatar(
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, color: Colors.white, size: 18),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.allowedFileExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileSize = await file.length();

        // Check file size (4MB limit)
        if (fileSize > AppConstants.maxFileSizeBytes) {
          _showError('File size must be less than 4MB');
          return;
        }

        setState(() {
          _selectedFile = file;
          _fileName = result.files.single.name;
        });

        // Add file upload message
        setState(() {
          messages.add({
            'text': '📄 Uploaded document: $_fileName',
            'isBot': false,
            'isFile': true,
            'timestamp': DateTime.now(),
          });
        });

        _scrollToBottom();
      }
    } catch (e) {
      _showError('Error picking file: $e');
    }
  }

  Future<void> _analyzeDocument() async {
    if (_selectedFile == null) return;

    setState(() {
      _isLoading = true;
      messages.add({
        'text': 'Analyzing document...',
        'isBot': true,
        'isLoading': true,
        'timestamp': DateTime.now(),
      });
    });

    try {
      final content = await _selectedFile!.readAsString();
      final analysis = await OpenRouterService.analyzeLegalDocument(
        content,
        'Please analyze this legal document and provide legal insights',
      );

      setState(() {
        messages.removeLast(); // Remove loading message
        messages.add({
          'text': analysis,
          'isBot': true,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        messages.removeLast(); // Remove loading message
        messages.add({
          'text': 'Error analyzing document: $e',
          'isBot': true,
          'isError': true,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });
    }

    _scrollToBottom();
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

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NyayNetra Legal Assistant'),
        backgroundColor: Colors.blueGrey[800],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(vertical: 8),
              itemCount: messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == messages.length && _isLoading) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.blueGrey,
                          child: Text(
                            'D',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedBuilder(
                                animation: _typingController,
                                builder: (context, child) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(3, (dotIndex) {
                                      return Container(
                                        margin: EdgeInsets.only(right: 4),
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: Colors.blueGrey.withOpacity(
                                            _typingController.value * 0.5 + 0.5,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      );
                                    }),
                                  );
                                },
                              ),
                              SizedBox(width: 8),
                              Text('Typing${'.' * _typingDots}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return _buildMessageBubble(messages[index]);
              },
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                if (_selectedFile != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    margin: EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.attachment,
                            color: Colors.green[800], size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _fileName!,
                            style: TextStyle(
                                fontSize: 12, color: Colors.green[800]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.analytics,
                              color: Colors.green[800], size: 18),
                          onPressed: _analyzeDocument,
                          tooltip: 'Analyze Document',
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.red, size: 18),
                          onPressed: () {
                            setState(() {
                              _selectedFile = null;
                              _fileName = null;
                            });
                          },
                          tooltip: 'Remove File',
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.attach_file),
                      onPressed: _pickDocument,
                      tooltip: 'Upload Document (4MB max)',
                    ),
                    Expanded(
                      child: TextField(
                        controller: queryController,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: 'Ask a legal question about Indian law...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        onSubmitted: (_) => sendMessage(),
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isLoading ? Colors.grey : Colors.blue,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.send, color: Colors.white),
                        onPressed: _isLoading ? null : sendMessage,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
