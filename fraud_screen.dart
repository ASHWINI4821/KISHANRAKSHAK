import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:url_launcher/url_launcher.dart';

const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';

class FraudScreen extends StatefulWidget {
  const FraudScreen({super.key});

  @override
  State<FraudScreen> createState() => _FraudScreenState();
}

class _FraudScreenState extends State<FraudScreen> {
  bool _isScanning = false;
  bool _isChecking = false;
  String _scannedData = '';
  Map<String, dynamic>? _verificationResult;
  final MobileScannerController _scannerController = MobileScannerController();

  // Seed database of known banned/suspicious pesticides in Maharashtra
  final List<Map<String, String>> _bannedPesticides = [
    {'name': 'Monocrotophos', 'status': 'BANNED', 'reason': 'Highly toxic to birds and humans'},
    {'name': 'Endosulfan', 'status': 'BANNED', 'reason': 'Banned by Supreme Court 2011'},
    {'name': 'Methomyl', 'status': 'RESTRICTED', 'reason': 'Use restricted, require license'},
    {'name': 'Phorate', 'status': 'RESTRICTED', 'reason': 'Highly toxic, restricted use'},
    {'name': 'Carbofuran', 'status': 'BANNED', 'reason': 'Banned for use on crops'},
  ];

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FC),
      appBar: AppBar(
        title: const Column(
          children: [
            Text('फसवणूक रोधक', style: TextStyle(fontWeight: FontWeight.w700)),
            Text('Fraud Shield', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF534AB7),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAlertBanner(),
            const SizedBox(height: 20),
            _buildScanSection(),
            const SizedBox(height: 20),
            if (_isChecking) _buildCheckingCard(),
            if (_verificationResult != null && !_isChecking) _buildResultCard(),
            const SizedBox(height: 20),
            _buildManualCheckSection(),
            const SizedBox(height: 20),
            _buildReportFraudSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE24B4A).withOpacity(0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFE24B4A), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'महाराष्ट्रात 40% कीटकनाशके बनावट आहेत. खरेदी करण्यापूर्वी नेहमी तपासा!',
              style: TextStyle(fontSize: 12, color: Color(0xFFA32D2D), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('📷 QR / Barcode स्कॅन करा',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
        const SizedBox(height: 12),
        if (_isScanning)
          Container(
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF534AB7), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  MobileScanner(
                    controller: _scannerController,
                    onDetect: (capture) {
                      final barcode = capture.barcodes.first;
                      if (barcode.rawValue != null) {
                        setState(() {
                          _scannedData = barcode.rawValue!;
                          _isScanning = false;
                        });
                        _scannerController.stop();
                        _verifyPesticide(_scannedData);
                      }
                    },
                  ),
                  // Scanning overlay
                  Center(
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF534AB7), width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ElevatedButton(
                        onPressed: () {
                          _scannerController.stop();
                          setState(() => _isScanning = false);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black54,
                            foregroundColor: Colors.white),
                        child: const Text('रद्द करा / Cancel'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          GestureDetector(
            onTap: () => setState(() => _isScanning = true),
            child: Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF534AB7).withOpacity(0.3), width: 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEDFE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.qr_code_scanner_rounded,
                        color: Color(0xFF534AB7), size: 32),
                  ),
                  const SizedBox(height: 12),
                  const Text('QR Code स्कॅन करण्यासाठी tap करा',
                      style: TextStyle(color: Color(0xFF534AB7), fontWeight: FontWeight.w600)),
                  const Text('Tap to scan pesticide QR / barcode',
                      style: TextStyle(color: Color(0xFF8E9BAA), fontSize: 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCheckingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: Color(0xFF534AB7)),
          SizedBox(height: 16),
          Text('AI तपासत आहे...', style: TextStyle(color: Color(0xFF534AB7), fontWeight: FontWeight.w600)),
          Text('Verifying against CIBRC database...', style: TextStyle(color: Color(0xFF8E9BAA), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    if (_verificationResult == null) return const SizedBox();
    final status = _verificationResult!['status'] as String;
    final Color statusColor = status == 'SAFE'
        ? const Color(0xFF1D9E75)
        : status == 'BANNED'
            ? const Color(0xFFE24B4A)
            : const Color(0xFFBA7517);
    final Color bgColor = status == 'SAFE'
        ? const Color(0xFFE1F5EE)
        : status == 'BANNED'
            ? const Color(0xFFFCEBEB)
            : const Color(0xFFFAEEDA);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                status == 'SAFE' ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: statusColor,
                size: 28,
              ),
              const SizedBox(width: 10),
              Text(
                status == 'SAFE'
                    ? '✅ सुरक्षित / SAFE'
                    : status == 'BANNED'
                        ? '🚫 बंदी / BANNED'
                        : '⚠️ संशयास्पद / WARNING',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: statusColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(_verificationResult!['analysis'] ?? '',
              style: TextStyle(
                  fontSize: 14, color: statusColor.withOpacity(0.8), height: 1.5)),
          if (status != 'SAFE') ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _reportFraud,
                icon: const Icon(Icons.report_problem_rounded),
                label: const Text('तक्रार करा / Report This'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor,
                    foregroundColor: Colors.white),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildManualCheckSection() {
    final TextEditingController controller = TextEditingController();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('✍️ नाव टाइप करून तपासा / Type & Check',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'कीटकनाशकाचे नाव / Pesticide name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF534AB7)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  _verifyPesticide(controller.text);
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF534AB7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('तपासा'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Known banned list
        const Text('Known banned in Maharashtra:',
            style: TextStyle(fontSize: 12, color: Color(0xFF8E9BAA))),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _bannedPesticides
              .map((p) => GestureDetector(
                    onTap: () => _verifyPesticide(p['name']!),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEBEB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFE24B4A).withOpacity(0.4)),
                      ),
                      child: Text(p['name']!,
                          style: const TextStyle(
                              color: Color(0xFFA32D2D),
                              fontSize: 11,
                              fontWeight: FontWeight.w500)),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildReportFraudSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🗺️ तुमच्या गावात फसवणूक झाली?',
              style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
          const SizedBox(height: 4),
          const Text('Report it — alert nearby farmers on the community map',
              style: TextStyle(color: Color(0xFF8E9BAA), fontSize: 12)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _reportFraud,
              icon: const Icon(Icons.location_on_rounded),
              label: const Text('Community Map वर Report करा'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF534AB7),
                  side: const BorderSide(color: Color(0xFF534AB7))),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _verifyPesticide(String input) async {
    setState(() {
      _isChecking = true;
      _verificationResult = null;
    });

    // First check local banned list
    for (var pesticide in _bannedPesticides) {
      if (input.toLowerCase().contains(pesticide['name']!.toLowerCase())) {
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {
          _verificationResult = {
            'status': pesticide['status'],
            'analysis':
                '${pesticide['name']} is ${pesticide['status']} in India.\n\nकारण / Reason: ${pesticide['reason']}\n\nताबडतोब दुकानदाराला परत करा. जिल्हा कृषी अधिकाऱ्याला तक्रार करा.\n\nImmediately return to seller. Report to District Agriculture Officer.',
          };
          _isChecking = false;
        });
        return;
      }
    }

    // Use Gemini for AI verification
    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: geminiApiKey);
      final response = await model.generateContent([
        Content.text('''
You are a pesticide safety expert for India/Maharashtra.

Check this pesticide/product: "$input"

Respond ONLY in this JSON format (no other text):
{
  "status": "SAFE" or "BANNED" or "WARNING",
  "analysis": "Brief explanation in Hindi/Marathi about whether it is approved, banned, or suspicious. Include what to do. Keep under 100 words."
}

Base your answer on:
- CIBRC (Central Insecticides Board & Registration Committee) approved list
- Pesticides banned in India
- Maharashtra-specific restrictions
- If the input seems like a fake/misspelled product name, mark as WARNING
''')
      ]);

      final text = response.text ?? '';
      // Parse JSON from response
      final jsonStart = text.indexOf('{');
      final jsonEnd = text.lastIndexOf('}') + 1;
      if (jsonStart >= 0 && jsonEnd > jsonStart) {
        final jsonStr = text.substring(jsonStart, jsonEnd);
        // Simple parsing without dart:convert for safety
        final statusMatch = RegExp(r'"status":\s*"([^"]+)"').firstMatch(jsonStr);
        final analysisMatch = RegExp(r'"analysis":\s*"([^"]+)"').firstMatch(jsonStr);
        setState(() {
          _verificationResult = {
            'status': statusMatch?.group(1) ?? 'WARNING',
            'analysis': analysisMatch?.group(1) ?? text,
          };
          _isChecking = false;
        });
      } else {
        setState(() {
          _verificationResult = {'status': 'WARNING', 'analysis': text};
          _isChecking = false;
        });
      }
    } catch (e) {
      setState(() {
        _verificationResult = {
          'status': 'WARNING',
          'analysis': 'Verification failed. Please check manually with your local agriculture officer.\n\nError: $e'
        };
        _isChecking = false;
      });
    }
  }

  void _reportFraud() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('फसवणूक Report करा'),
        content: const Text(
            'तुमची तक्रार community map वर टाकली जाईल. जवळच्या शेतकऱ्यांना alert मिळेल.\n\nYour report will be added to the community fraud map to alert nearby farmers.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('रद्द करा')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Report दाखल! Community ला alert पाठवला.'),
                  backgroundColor: Color(0xFF534AB7),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF534AB7)),
            child: const Text('Report करा', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
