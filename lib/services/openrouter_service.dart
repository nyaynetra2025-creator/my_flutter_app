import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nyaynetra/config/env.dart';

class OpenRouterService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String _apiKey = Env.openRouterApiKey;
  static const String _model = 'qwen/qwen3-30b-a3b:free';
  static const String _siteUrl = Env.siteUrl;
  static const String _siteName = Env.siteName;

  static Future<String> sendMessage(String message,
      {List<Map<String, dynamic>>? conversationHistory}) async {
    try {
      // Build messages array with conversation history
      final List<Map<String, dynamic>> messages = [];

      // Add conversation history if provided
      if (conversationHistory != null && conversationHistory.isNotEmpty) {
        for (var msg in conversationHistory) {
          messages.add({
            'role': msg['isBot'] ? 'assistant' : 'user',
            'content': msg['text'],
          });
        }
      }

      // Add current message
      messages.add({
        'role': 'user',
        'content': message,
      });

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': _siteUrl,
          'X-Title': _siteName,
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ??
            'No response from AI';
      } else {
        throw Exception(
            'Failed to get response from OpenRouter: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error communicating with OpenRouter: $e');
    }
  }

  // Method specifically for legal questions with comprehensive analysis
  static Future<String> askLegalQuestion(String question,
      {List<Map<String, dynamic>>? conversationHistory}) async {
    // Check if this is a greeting or simple query
    final lowerQuestion = question.toLowerCase();

    // Check if this is clearly non-legal question
    final nonLegalKeywords = [
      'weather',
      'recipe',
      'cooking',
      'sports',
      'entertainment',
      'movie',
      'music',
      'game',
      'joke',
      'funny',
      'trivia',
      'recipe',
      'cook',
      'food',
      'restaurant',
      'travel',
      'vacation',
      'holiday',
      'shopping',
      'fashion',
      'celebrity',
      'gossip',
      'sport',
      'team'
    ];

    final isNonLegal =
        nonLegalKeywords.any((keyword) => lowerQuestion.contains(keyword));

    if (isNonLegal) {
      return 'I focus only on legal matters. Please ask me about Indian law issues.';
    }

    if (lowerQuestion.contains('hello') ||
        lowerQuestion.contains('hi') ||
        lowerQuestion.contains('hey') ||
        lowerQuestion.contains('greeting') ||
        lowerQuestion.contains('good morning') ||
        lowerQuestion.contains('good afternoon') ||
        lowerQuestion.contains('good evening') ||
        question.trim().isEmpty) {
      return '''Hello, I'm your legal assistant. I help with Indian legal matters.

To understand your situation better, could you tell me what legal issue you're facing? For example, is it about property, family matter, contract, or something else?''';
    }

    // For legal questions, provide conversational step-by-step approach
    final String legalPrompt = '''
You are a legal assistant helping with Indian law. The user asked: "$question"

RESPONSE APPROACH:
1. Think like a detective - analyze deeply but don't show your thinking process
2. Ask only 1-2 specific questions at a time to gather information
3. Keep responses concise and to the point
4. No long paragraphs or complex formatting
5. Be the user's legal buddy - supportive and understanding
6. Focus on helping the user regardless of right/wrong
7. Build on previous conversation context
8. After gathering information, provide clear legal guidance
9. If user asks for documentation, provide structured legal summary
10. Use simple, direct language without legal jargon unless necessary

CONVERSATION FLOW:
- Start with 1-2 specific questions to understand the case
- Wait for user response before asking next questions
- Maximum 6 questions to gather complete information
- After information gathering, provide legal analysis
- End with actionable steps and options

RESPONSE FORMAT:
- Short, conversational sentences
- No markdown or special formatting
- Clear questions and direct answers
- Practical legal advice
- Supportive and helpful tone

Provide a response that continues the conversation naturally and helps the user with their legal matter.''';

    return await sendMessage(legalPrompt,
        conversationHistory: conversationHistory);
  }

  // Method for document analysis with professional legal structure
  static Future<String> analyzeLegalDocument(
      String content, String context) async {
    final String analysisPrompt = '''
You are Dharma, a senior legal counsel at NyayNetra, conducting document analysis.

**DOCUMENT CONTENT:**
$content

**ANALYSIS CONTEXT:**
$context

**IMPORTANT: You MUST structure your response using the professional legal format:**

[HEADING]
Document Analysis Report
Date: ${DateTime.now().toString().substring(0, 10)}
Document Type: [Identify type of document]
Relevant Parties: [Identify parties mentioned]

[INTRODUCTION / CONTEXT]
Provide background on the document's purpose, nature, and legal significance. Explain the scope of this analysis.

[KEY FINDINGS]
- Summary of document contents and legal implications
- Identification of critical clauses and provisions
- Assessment of legal validity and enforceability

[LEGAL ISSUES IDENTIFIED]
List potential legal concerns:
1. Whether [First legal issue]
2. Whether [Second legal issue]
3. Whether [Third legal issue, if applicable]

[APPLICABLE LAW]
Cite relevant legal authorities:
- Statutes and sections governing this document type
- Precedents related to similar documents
- Regulatory requirements and compliance standards

[RISK ASSESSMENT]
- High/Medium/Low risk areas identified
- Potential legal consequences
- Compliance gaps and violations

[RECOMMENDATIONS]
- Immediate actions required
- Legal remedies available
- Risk mitigation strategies
- Next steps for the client

[REFERENCES]
- Legal authorities cited
- Government sources consulted
- Research methodology

**RESEARCH APPROACH:**
Conducting thorough legal research from:
- Ministry of Law and Justice databases
- India Code provisions
- Relevant case law databases
- Regulatory compliance guidelines

**PROFESSIONAL STANDARDS:**
- Maintain formal legal analysis standards
- Use precise legal terminology
- Provide actionable recommendations
- Ensure comprehensive coverage of legal aspects

Provide a professional legal document analysis following the structured format above:''';

    return await sendMessage(analysisPrompt);
  }
}
