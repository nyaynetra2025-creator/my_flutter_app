import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nyaynetra/services/gemini_service.dart';

class AdvancedChatBotScreen extends StatefulWidget {
  const AdvancedChatBotScreen({super.key});

  @override
  State<AdvancedChatBotScreen> createState() => _AdvancedChatBotScreenState();
}

class _AdvancedChatBotScreenState extends State<AdvancedChatBotScreen> {
  final TextEditingController queryController = TextEditingController();
  final List<Map<String, dynamic>> messages = [];
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();
  File? _selectedFile;
  String? _fileName;
  bool _showWebSearch = false;

  Future<void> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileSize = await file.length();

        // Check file size (2MB limit)
        if (fileSize > 2 * 1024 * 1024) {
          _showError('File size must be less than 2MB');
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
      final analysis = await GeminiService.analyzeLegalDocument(
        content,
        'Please analyze this legal document',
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

  Future<void> _searchWeb(String query) async {
    final searchUrl =
        'https://www.google.com/search?q=${Uri.encodeComponent('site:gov.in $query Indian law')}';

    if (await canLaunchUrl(Uri.parse(searchUrl))) {
      await launchUrl(Uri.parse(searchUrl));
    } else {
      _showError('Could not launch web search');
    }
  }

  Future<void> _openLegalPortal() async {
    const portalUrl = 'https://www.indiacode.nic.in/';

    if (await canLaunchUrl(Uri.parse(portalUrl))) {
      await launchUrl(Uri.parse(portalUrl));
    } else {
      _showError('Could not open legal portal');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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

    _scrollToBottom();

    try {
      final String botResponse =
          await GeminiService.askLegalQuestion(userMessage);

      setState(() {
        messages.add({
          'text': botResponse,
          'isBot': true,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        messages.add({
          'text': 'Sorry, I encountered an error. Please try again later.',
          'isBot': true,
          'isError': true,
          'timestamp': DateTime.now(),
        });
        _isLoading = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final bool isBot = message['isBot'];
    final bool isError = message['isError'] ?? false;
    final bool isFile = message['isFile'] ?? false;
    final bool isLoading = message['isLoading'] ?? false;
    final String text = message['text'];

    return Padding(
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
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isError
                    ? Colors.red[100]
                    : isFile
                        ? Colors.green[100]
                        : isBot
                            ? Colors.blueGrey[50]
                            : Colors.blue[100],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomLeft: isBot ? Radius.circular(4) : Radius.circular(20),
                  bottomRight: isBot ? Radius.circular(20) : Radius.circular(4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: isLoading
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Analyzing...'),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isBot && !isError && !isFile)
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
        actions: [
          IconButton(
            icon: Icon(Icons.language),
            onPressed: _openLegalPortal,
            tooltip: 'Open India Code Portal',
          ),
          IconButton(
            icon: Icon(_showWebSearch ? Icons.search_off : Icons.search),
            onPressed: () => setState(() => _showWebSearch = !_showWebSearch),
            tooltip: 'Toggle Web Search',
          ),
        ],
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
                              SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 8),
                              Text('Dharma is thinking...'),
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
          if (_showWebSearch)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: Colors.grey[100],
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Web search enabled - Tap search icon to search current query',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.search, size: 20),
                    onPressed: () {
                      if (queryController.text.isNotEmpty) {
                        _searchWeb(queryController.text);
                      }
                    },
                  ),
                ],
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
                      tooltip: 'Upload Document (2MB max)',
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
