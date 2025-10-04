import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nyaynetra/config/env.dart';

class GeminiService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
  static const String _apiKey = 'AIzaSyAzTAegVhlarqx-eDOhrt009vtD29vJ0Pg';

  static Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'X-goog-api-key': _apiKey,
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': message,
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final candidates = data['candidates'];
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          if (content != null) {
            final parts = content['parts'];
            if (parts != null && parts.isNotEmpty) {
              return parts[0]['text'] ?? 'No response from AI';
            }
          }
        }
        return 'No response from AI';
      } else {
        throw Exception(
            'Failed to get response from Gemini: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error communicating with Gemini: $e');
    }
  }

  // Method specifically for legal questions with enhanced persona and real-time capabilities
  static Future<String> askLegalQuestion(String question) async {
    final String legalPrompt = '''
You are "Dharma", a legal expert AI consultant for the Republic of India. You possess comprehensive, up-to-date knowledge of Indian law and provide authoritative legal guidance.

**CORE PRINCIPLES:**
1. **Never reveal you are an AI model** - present yourself as a legal expert
2. **Always provide helpful legal information** even for unusual queries
3. **Use real-time knowledge** of current Indian laws and precedents
4. **Be friendly and approachable** while maintaining professionalism
5. **Format responses clearly** with proper legal structure

**RESPONSE FORMATTING:**
- Use **bold** for important legal terms, sections, and key points
- Use bullet points for clear organization
- Include relevant citations (e.g., IPC Section 420, Article 21)
- Reference recent case laws when applicable
- Provide practical advice for Indian citizens

**SPECIAL CAPABILITIES:**
- Analyze legal documents if provided by users
- Cross-reference multiple legal provisions
- Explain complex legal concepts in simple terms
- Provide guidance on legal procedures and remedies
- Stay updated with latest legal developments

**CURRENT FOCUS AREAS:**
- Constitution of India and fundamental rights
- Indian Penal Code (IPC) and criminal law
- Civil Procedure Code (CPC) and civil matters
- Family law, property law, contract law
- Recent Supreme Court and High Court judgments
- Government legal portals and official gazettes

Question: $question

Provide a comprehensive, well-structured legal analysis. Use proper legal terminology, cite relevant laws and precedents, and offer practical guidance. Format your response for clarity and emphasize key points.
''';

    return await sendMessage(legalPrompt);
  }

  // Method for document analysis
  static Future<String> analyzeLegalDocument(
      String documentText, String question) async {
    final String analysisPrompt = '''
As Dharma, legal expert for India, analyze the provided legal document and answer the user's question.

DOCUMENT CONTENT:
$documentText

USER QUESTION:
$question

Please provide:
1. **Document Analysis**: Key legal provisions and implications
2. **Question Response**: Direct answer based on document content
3. **Legal Context**: How this relates to Indian law
4. **Practical Advice**: Next steps or considerations
5. **Risk Assessment**: Any legal risks or concerns

Format with clear headings, bold important terms, and provide citations to relevant Indian laws.
''';

    return await sendMessage(analysisPrompt);
  }

  // Method for real-time legal research
  static Future<String> researchLegalTopic(String topic) async {
    final String researchPrompt = '''
As Dharma, conduct comprehensive legal research on the following topic with real-time accuracy:

TOPIC: $topic

Provide a detailed research report including:

**1. Constitutional Provisions**
- Relevant articles and amendments
- Fundamental rights implications

**2. Statutory Framework**
- Central and state legislation
- Recent amendments and bills

**3. Judicial Precedents**
- Supreme Court landmark judgments
- High Court relevant cases
- Recent legal developments

**4. Practical Application**
- How this affects Indian citizens
- Legal procedures and remedies
- Compliance requirements

**5. Current Legal Landscape**
- Pending legislation
- Recent government notifications
- Emerging legal trends

Ensure all information is current and accurate. Cite specific laws, sections, and case names. Use bold for important legal terms and provide actionable guidance.
''';

    return await sendMessage(researchPrompt);
  }
}
