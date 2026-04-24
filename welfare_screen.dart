// =============================================
// welfare_screen.dart
// Save this as: lib/welfare_engine/welfare_screen.dart
// =============================================

import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

const String geminiApiKeyWelfare = 'YOUR_GEMINI_API_KEY_HERE';

class WelfareScreen extends StatefulWidget {
  const WelfareScreen({super.key});

  @override
  State<WelfareScreen> createState() => _WelfareScreenState();
}

class _WelfareScreenState extends State<WelfareScreen> {
  final _landController = TextEditingController();
  String _selectedCrop = 'Cotton / कापूस';
  String _selectedDistrict = 'Jalna / जालना';
  bool _isSearching = false;
  String _schemesResult = '';

  final List<String> _crops = [
    'Cotton / कापूस', 'Soybean / सोयाबीन', 'Sugarcane / ऊस',
    'Wheat / गहू', 'Rice / भात', 'Onion / कांदा',
    'Tomato / टोमॅटो', 'Other / इतर'
  ];

  final List<String> _districts = [
    'Jalna / जालना', 'Aurangabad / औरंगाबाद', 'Nanded / नांदेड',
    'Latur / लातूर', 'Osmanabad / उस्मानाबाद', 'Beed / बीड',
    'Hingoli / हिंगोली', 'Parbhani / परभणी', 'Nagpur / नागपूर',
    'Amravati / अमरावती', 'Pune / पुणे', 'Other / इतर'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F5FB),
      appBar: AppBar(
        title: const Column(
          children: [
            Text('योजना नेव्हिगेटर', style: TextStyle(fontWeight: FontWeight.w700)),
            Text('Welfare Engine', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF185FA5),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 20),
            _buildInputForm(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSearching ? null : _findSchemes,
                icon: const Icon(Icons.search_rounded),
                label: const Text('योजना शोधा / Find Schemes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185FA5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            if (_isSearching) ...[
              const SizedBox(height: 20),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF185FA5)),
                    SizedBox(height: 12),
                    Text('AI सरकारी योजना शोधत आहे...',
                        style: TextStyle(color: Color(0xFF185FA5))),
                  ],
                ),
              ),
            ],
            if (_schemesResult.isNotEmpty && !_isSearching) ...[
              const SizedBox(height: 20),
              _buildResultCard(),
            ],
            const SizedBox(height: 20),
            _buildQuickLinks(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F1FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF185FA5).withOpacity(0.3)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_rounded, color: Color(0xFF185FA5), size: 20),
              SizedBox(width: 8),
              Text('तुमच्यासाठी कोणत्या योजना आहेत?',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0C447C), fontSize: 14)),
            ],
          ),
          SizedBox(height: 8),
          Text('PM-KISAN, Namo Shetkari, PMFBY, आणि इतर 50+ सरकारी योजना — AI तुम्हाला सांगेल तुम्ही eligible आहात का आणि कागदपत्रे काय लागतात.',
              style: TextStyle(fontSize: 12, color: Color(0xFF185FA5), height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildInputForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('तुमची माहिती भरा / Your Details',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Color(0xFF2C3E50))),
          const SizedBox(height: 16),
          TextField(
            controller: _landController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'जमीन किती एकर? / Land in acres',
              hintText: 'उदा: 2.5',
              prefixIcon: const Icon(Icons.landscape_rounded, color: Color(0xFF185FA5)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF185FA5)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _selectedCrop,
            decoration: InputDecoration(
              labelText: 'मुख्य पीक / Main Crop',
              prefixIcon: const Icon(Icons.grass_rounded, color: Color(0xFF185FA5)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: _crops.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _selectedCrop = v!),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _selectedDistrict,
            decoration: InputDecoration(
              labelText: 'जिल्हा / District',
              prefixIcon: const Icon(Icons.location_city_rounded, color: Color(0xFF185FA5)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
            onChanged: (v) => setState(() => _selectedDistrict = v!),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF185FA5).withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_rounded, color: Color(0xFF185FA5)),
              SizedBox(width: 8),
              Text('तुमच्यासाठी योजना / Your Schemes',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF185FA5), fontSize: 15)),
            ],
          ),
          const Divider(height: 20),
          Text(_schemesResult,
              style: const TextStyle(fontSize: 14, color: Color(0xFF2C3E50), height: 1.7)),
        ],
      ),
    );
  }

  Widget _buildQuickLinks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('उपयुक्त लिंक्स / Quick Links',
            style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF2C3E50))),
        const SizedBox(height: 10),
        _buildLinkTile('PM-KISAN Portal', 'pmkisan.gov.in', Icons.open_in_new_rounded),
        _buildLinkTile('Maharashtra Agri Dept', 'krishi.maharashtra.gov.in', Icons.open_in_new_rounded),
        _buildLinkTile('PMFBY Insurance', 'pmfby.gov.in', Icons.open_in_new_rounded),
      ],
    );
  }

  Widget _buildLinkTile(String title, String url, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: ListTile(
        leading: const Icon(Icons.link_rounded, color: Color(0xFF185FA5)),
        title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        subtitle: Text(url, style: const TextStyle(fontSize: 11, color: Color(0xFF8E9BAA))),
        trailing: Icon(icon, color: const Color(0xFF185FA5), size: 16),
        onTap: () {},
        dense: true,
      ),
    );
  }

  Future<void> _findSchemes() async {
    if (_landController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('कृपया जमीन किती एकर आहे ते सांगा')),
      );
      return;
    }
    setState(() { _isSearching = true; _schemesResult = ''; });

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: geminiApiKeyWelfare);
      final response = await model.generateContent([
        Content.text('''
You are a government welfare scheme expert for Maharashtra, India.

Farmer details:
- Land: ${_landController.text} acres
- Crop: $_selectedCrop
- District: $_selectedDistrict, Maharashtra

List ALL government schemes this farmer qualifies for. For each scheme:
1. Scheme name (Hindi/Marathi + English)
2. Benefit amount (₹ per year)  
3. Eligibility confirmation for this farmer
4. Documents needed (simple list)
5. How to apply / nearest office

Include: PM-KISAN, Namo Shetkari Mahasanman, PMFBY, PM Krishi Sinchai, Soil Health Card, any Maharashtra state schemes.

Use simple Hindi/Marathi language. Format clearly with emojis. Be specific about rupee amounts.
''')
      ]);
      setState(() {
        _schemesResult = response.text ?? 'माफ करा, योजना सापडल्या नाहीत.';
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _schemesResult = 'Error: $e\nकृपया internet तपासा.';
        _isSearching = false;
      });
    }
  }
}
