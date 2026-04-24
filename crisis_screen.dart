// Save this as: lib/crisis_net/crisis_screen.dart

import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:speech_to_text/speech_to_text.dart';

const String geminiApiKeyCrisis = 'YOUR_GEMINI_API_KEY_HERE';

class CrisisScreen extends StatefulWidget {
  const CrisisScreen({super.key});

  @override
  State<CrisisScreen> createState() => _CrisisScreenState();
}

class _CrisisScreenState extends State<CrisisScreen> {
  final TextEditingController _messageController = TextEditingController();
  bool _isAnalyzing = false;
  bool _isCrisisDetected = false;
  String _aiResponse = '';
  bool _isListening = false;
  final SpeechToText _speech = SpeechToText();
  final List<Map<String, String>> _chatHistory = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F8),
      appBar: AppBar(
        title: const Column(
          children: [
            Text('किसान संकट जाळे', style: TextStyle(fontWeight: FontWeight.w700)),
            Text('Kisan Crisis Net', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFFE24B4A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Always visible helpline banner
          _buildHelplineBanner(),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeCard(),
                  const SizedBox(height: 16),

                  // Chat history
                  ..._chatHistory.map((msg) => _buildChatBubble(msg)),

                  if (_isAnalyzing) _buildAnalyzingCard(),
                  if (_isCrisisDetected) _buildCrisisCard(),
                  if (_aiResponse.isNotEmpty && !_isAnalyzing && !_isCrisisDetected)
                    _buildResponseCard(),
                ],
              ),
            ),
          ),

          // Input area
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildHelplineBanner() {
    return Container(
      color: const Color(0xFFE24B4A),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.phone_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('iCall: 9152987821 | Vandrevala: 1860-2662-345',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
          ),
          GestureDetector(
            onTap: () => _callHelpline('9152987821'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Call Now',
                  style: TextStyle(color: Color(0xFFE24B4A), fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE24B4A).withOpacity(0.2)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.favorite_rounded, color: Color(0xFFE24B4A), size: 22),
              SizedBox(width: 8),
              Text('नमस्कार, मी इथे आहे',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2C3E50), fontSize: 15)),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'तुम्हाला काय त्रास होत आहे ते मला सांगा — शेतीबद्दल, कर्जाबद्दल, किंवा मनात येणाऱ्या कोणत्याही विचारांबद्दल. मी ऐकतो.\n\nTell me what\'s troubling you — about farming, debt, or anything on your mind. I\'m listening.',
            style: TextStyle(fontSize: 13, color: Color(0xFF5F6B7A), height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(Map<String, String> msg) {
    final isUser = msg['role'] == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            const CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFE24B4A),
              child: Icon(Icons.favorite_rounded, color: Colors.white, size: 14),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFFE24B4A) : Colors.white,
                borderRadius: BorderRadius.circular(14).copyWith(
                  bottomRight: isUser ? const Radius.circular(4) : null,
                  bottomLeft: !isUser ? const Radius.circular(4) : null,
                ),
                border: isUser ? null : Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Text(
                msg['text'] ?? '',
                style: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF2C3E50),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingCard() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Color(0xFFE24B4A),
            child: Icon(Icons.favorite_rounded, color: Colors.white, size: 14),
          ),
          SizedBox(width: 8),
          Text('...', style: TextStyle(fontSize: 24, color: Color(0xFFE24B4A))),
        ],
      ),
    );
  }

  Widget _buildCrisisCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE24B4A), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.volunteer_activism_rounded, color: Color(0xFFE24B4A), size: 24),
              SizedBox(width: 8),
              Text('मी इथे आहे, काळजी करू नका',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFE24B4A), fontSize: 15)),
            ],
          ),
          const SizedBox(height: 10),
          Text(_aiResponse,
              style: const TextStyle(fontSize: 14, color: Color(0xFF2C3E50), height: 1.6)),
          const SizedBox(height: 16),
          const Text('Kisan Mitra शी बोला — ते तुम्हाला मदत करतील:',
              style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C3E50), fontSize: 13)),
          const SizedBox(height: 10),
          _buildHelplineButton('iCall (TISS)', '9152987821', 'सोमवार–शनिवार 8am-10pm'),
          const SizedBox(height: 8),
          _buildHelplineButton('Vandrevala Foundation', '18602662345', '24/7 मोफत'),
          const SizedBox(height: 8),
          _buildHelplineButton('iCall WhatsApp', '9152987821', 'WhatsApp वर message करा'),
        ],
      ),
    );
  }

  Widget _buildHelplineButton(String name, String number, String timing) {
    return GestureDetector(
      onTap: () => _callHelpline(number),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE24B4A).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE24B4A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.phone_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
                  Text('$number  •  $timing',
                      style: const TextStyle(color: Color(0xFF8E9BAA), fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.call_rounded, color: Color(0xFFE24B4A)),
          ],
        ),
      ),
    );
  }

  Widget _buildResponseCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(_aiResponse,
          style: const TextStyle(fontSize: 14, color: Color(0xFF2C3E50), height: 1.6)),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggleVoice,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isListening ? const Color(0xFFE24B4A) : const Color(0xFFFCEBEB),
              ),
              child: Icon(
                _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                color: _isListening ? Colors.white : const Color(0xFFE24B4A),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _messageController,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                hintText: 'मनातलं सांगा / Type here...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Color(0xFFE24B4A)),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE24B4A),
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleVoice() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            _messageController.text = result.recognizedWords;
          },
          localeId: 'mr_IN',
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _chatHistory.add({'role': 'user', 'text': text});
      _messageController.clear();
      _isAnalyzing = true;
      _aiResponse = '';
      _isCrisisDetected = false;
    });

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: geminiApiKeyCrisis);
      final response = await model.generateContent([
        Content.text('''
You are a compassionate mental health support companion for farmers in Maharashtra, India.
A farmer has said: "$text"

STEP 1: Assess if this message shows signs of:
- Suicidal thoughts or ideation
- Extreme financial despair with hopelessness
- Mentions of ending life or not wanting to live
- Severe crisis requiring immediate human intervention

STEP 2: Respond appropriately:

If CRISIS detected, start your response with exactly: "CRISIS_DETECTED:"
Then write a warm, compassionate 3-4 sentence response in simple Hindi/Marathi acknowledging their pain, validating their feelings, telling them they are not alone, and encouraging them to call a Kisan Mitra immediately. Do NOT give generic advice. Do NOT sound like a robot.

If NO CRISIS, write a warm supportive response in Hindi/Marathi (3-5 sentences). Acknowledge their struggle, offer practical hope, ask one follow-up question to understand better. If it\'s about farming problems, gently connect it to resources available.

Always be human. Always be warm. Never be clinical.
''')
      ]);

      final responseText = response.text ?? '';

      if (responseText.startsWith('CRISIS_DETECTED:')) {
        setState(() {
          _isCrisisDetected = true;
          _aiResponse = responseText.replaceFirst('CRISIS_DETECTED:', '').trim();
          _isAnalyzing = false;
        });
      } else {
        setState(() {
          _chatHistory.add({'role': 'assistant', 'text': responseText});
          _aiResponse = '';
          _isAnalyzing = false;
        });
      }
    } catch (e) {
      setState(() {
        _chatHistory.add({
          'role': 'assistant',
          'text': 'माफ करा, थोडी technical अडचण आहे. पण तुम्ही एकटे नाही आहात. iCall: 9152987821 वर call करा.'
        });
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _callHelpline(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
