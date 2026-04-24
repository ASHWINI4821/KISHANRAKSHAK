import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:speech_to_text/speech_to_text.dart';

// ⚠️ IMPORTANT: Replace with your actual Gemini API key
const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';

class CropScreen extends StatefulWidget {
  const CropScreen({super.key});

  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  File? _selectedImage;
  String _result = '';
  bool _isLoading = false;
  bool _isListening = false;
  String _voiceText = '';
  final SpeechToText _speech = SpeechToText();
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F6),
      appBar: AppBar(
        title: const Column(
          children: [
            Text('पीक रक्षक', style: TextStyle(fontWeight: FontWeight.w700)),
            Text('Crop Guardian', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF1D9E75),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instruction card
            _buildInstructionCard(),
            const SizedBox(height: 20),

            // Photo section
            _buildPhotoSection(),
            const SizedBox(height: 20),

            // Voice section
            _buildVoiceSection(),
            const SizedBox(height: 20),

            // Analyze button
            if (_selectedImage != null || _voiceText.isNotEmpty)
              _buildAnalyzeButton(),

            // Loading
            if (_isLoading) _buildLoadingCard(),

            // Result
            if (_result.isNotEmpty && !_isLoading) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F5EE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1D9E75).withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFF0F6E56), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'पिकाचा फोटो काढा किंवा Marathi मध्ये सांगा — AI लगेच सांगेल काय झाले आणि इलाज काय आहे.',
              style: TextStyle(fontSize: 13, color: Color(0xFF0F6E56), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('📸 पिकाचा फोटो / Crop Photo',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _showImagePicker,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _selectedImage != null
                    ? const Color(0xFF1D9E75)
                    : const Color(0xFFE0E0E0),
                width: _selectedImage != null ? 2 : 1,
              ),
            ),
            child: _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(_selectedImage!, fit: BoxFit.cover),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_rounded,
                          size: 48, color: Color(0xFF1D9E75)),
                      SizedBox(height: 8),
                      Text('फोटो काढा / Photo घ्या',
                          style: TextStyle(color: Color(0xFF1D9E75), fontWeight: FontWeight.w500)),
                      Text('Tap to open camera or gallery',
                          style: TextStyle(color: Color(0xFF8E9BAA), fontSize: 12)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('🎙️ आवाजाने सांगा / Speak in Marathi',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isListening ? const Color(0xFF1D9E75) : const Color(0xFFE0E0E0),
              width: _isListening ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: _toggleListening,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isListening
                        ? const Color(0xFFE24B4A)
                        : const Color(0xFF1D9E75),
                    boxShadow: _isListening
                        ? [BoxShadow(color: const Color(0xFFE24B4A).withOpacity(0.3), blurRadius: 16, spreadRadius: 4)]
                        : [],
                  ),
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isListening ? 'ऐकतोय... बोला / Listening...' : 'बोलण्यासाठी दाबा / Tap to speak',
                style: TextStyle(
                  color: _isListening ? const Color(0xFFE24B4A) : const Color(0xFF8E9BAA),
                  fontWeight: _isListening ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (_voiceText.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F5EE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _voiceText,
                    style: const TextStyle(color: Color(0xFF0F6E56), fontSize: 14),
                  ),
                ),
              ]
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _analyzeCrop,
        icon: const Icon(Icons.biotech_rounded),
        label: const Text('AI से विश्लेषण करा / Analyze Now',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1D9E75),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: Color(0xFF1D9E75)),
          SizedBox(height: 16),
          Text('Gemini AI विश्लेषण करत आहे...',
              style: TextStyle(color: Color(0xFF5F6B7A))),
          Text('Analyzing your crop...', style: TextStyle(color: Color(0xFF8E9BAA), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1D9E75).withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1F5EE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.eco_rounded, color: Color(0xFF1D9E75), size: 20),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI निदान / AI Diagnosis',
                      style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1D9E75), fontSize: 15)),
                  Text('Powered by Gemini', style: TextStyle(color: Color(0xFF8E9BAA), fontSize: 11)),
                ],
              ),
            ],
          ),
          const Divider(height: 20),
          Text(_result,
              style: const TextStyle(fontSize: 14, color: Color(0xFF2C3E50), height: 1.6)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _result = '';
                    _selectedImage = null;
                    _voiceText = '';
                  }),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('नवीन / New'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1D9E75),
                      side: const BorderSide(color: Color(0xFF1D9E75))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Share'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D9E75),
                      foregroundColor: Colors.white),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('फोटो कसा घ्यायचा?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE1F5EE),
                  child: Icon(Icons.camera_alt_rounded, color: Color(0xFF1D9E75))),
              title: const Text('Camera — आत्ता फोटो काढा'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE1F5EE),
                  child: Icon(Icons.photo_library_rounded, color: Color(0xFF1D9E75))),
              title: const Text('Gallery — जुना फोटो निवडा'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (file != null) {
      setState(() => _selectedImage = File(file.path));
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() => _voiceText = result.recognizedWords);
          },
          localeId: 'mr_IN', // Marathi locale
        );
      }
    }
  }

  Future<void> _analyzeCrop() async {
    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: geminiApiKey,
      );

      String prompt = '''
You are an expert agricultural scientist and farmer advisor for Maharashtra, India.
Analyze this crop problem and respond ONLY in this exact format:

🌿 रोगाचे नाव / Disease Name:
[disease name in Marathi and English]

🔍 लक्षणे / Symptoms Identified:
[what you observed]

💊 3-स्टेप जैविक उपाय / 3-Step Organic Treatment:
Step 1: [immediate action today]
Step 2: [treatment this week]  
Step 3: [prevention next season]

⚠️ तातडीची कारवाई / Urgent Action:
[most critical thing to do RIGHT NOW]

🌾 इतर शेतकऱ्यांना सावधान / Community Alert:
[should neighbours be warned? why?]

Keep response in simple Hindi/Marathi that an uneducated farmer can understand. Be specific, practical, and compassionate.
''';

      if (_voiceText.isNotEmpty) {
        prompt += '\n\nFarmer described in Marathi/Hindi: "$_voiceText"';
      }

      List<Content> content;

      if (_selectedImage != null) {
        final imageBytes = await _selectedImage!.readAsBytes();
        content = [
          Content.multi([
            TextPart(prompt),
            DataPart('image/jpeg', imageBytes),
          ])
        ];
      } else {
        content = [Content.text(prompt)];
      }

      final response = await model.generateContent(content);
      setState(() {
        _result = response.text ?? 'माफ करा, विश्लेषण करता आले नाही. कृपया पुन्हा प्रयत्न करा.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e\n\nकृपया तुमचा internet connection तपासा आणि पुन्हा प्रयत्न करा.';
        _isLoading = false;
      });
    }
  }
}
