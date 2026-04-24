import 'package:flutter/material.dart';
import 'crop_guardian/crop_screen.dart';
import 'fraud_shield/fraud_screen.dart';
import 'welfare_engine/welfare_screen.dart';
import 'crisis_net/crisis_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 24),

              // Stats bar
              _buildStatsBar(),
              const SizedBox(height: 28),

              // Section title
              const Text(
                'तुमचे रक्षक / Your Guardians',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 16),

              // Pillar 1 - Crop Guardian (full width, hero card)
              _buildHeroPillarCard(
                context,
                title: 'पीक रक्षक',
                subtitle: 'Crop Guardian',
                description:
                    'Photo or voice में बताओ — Gemini AI बताएगा क्या बीमारी है और जैविक इलाज क्या है',
                icon: Icons.eco_rounded,
                color: const Color(0xFF1D9E75),
                lightColor: const Color(0xFFE1F5EE),
                destination: const CropScreen(),
                badge: 'AI Powered',
              ),
              const SizedBox(height: 14),

              // Pillar 2 & 3 side by side
              Row(
                children: [
                  Expanded(
                    child: _buildSmallPillarCard(
                      context,
                      title: 'फसवणूक रोधक',
                      subtitle: 'Fraud Shield',
                      description: 'नकली कीटकनाशक पकड़ो',
                      icon: Icons.shield_rounded,
                      color: const Color(0xFF534AB7),
                      lightColor: const Color(0xFFEEEDFE),
                      destination: const FraudScreen(),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildSmallPillarCard(
                      context,
                      title: 'योजना नेव्हिगेटर',
                      subtitle: 'Welfare Engine',
                      description: 'सरकारी योजनाएं खोजो',
                      icon: Icons.account_balance_rounded,
                      color: const Color(0xFF185FA5),
                      lightColor: const Color(0xFFE6F1FB),
                      destination: const WelfareScreen(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Pillar 4 - Crisis Net (full width, red accent)
              _buildCrisisCard(context),
              const SizedBox(height: 28),

              // Today's tip
              _buildTodayTip(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'सुप्रभात 🌅';
    } else if (hour < 17) {
      greeting = 'नमस्कार 🌿';
    } else {
      greeting = 'शुभ संध्या 🌙';
    }

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF1D9E75),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.agriculture_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1D9E75),
                ),
              ),
              const Text(
                'किसान राखण दार — आपका AI साथी',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF5F6B7A),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: Color(0xFF5F6B7A)),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D9E75), Color(0xFF0F6E56)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildStatItem('767', 'Farmer lives\nat risk Q1 2025', Icons.warning_amber_rounded),
          _buildStatDivider(),
          _buildStatItem('₹2817Cr', 'Govt Digital\nAgriculture fund', Icons.account_balance_wallet),
          _buildStatDivider(),
          _buildStatItem('5 SDGs', 'This app\naddresses', Icons.public),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
        height: 40, width: 0.5, color: Colors.white30,
        margin: const EdgeInsets.symmetric(horizontal: 4));
  }

  Widget _buildHeroPillarCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required Color lightColor,
    required Widget destination,
    String? badge,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => destination)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: color)),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(badge,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ]
                    ],
                  ),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8E9BAA),
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Text(description,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF5F6B7A), height: 1.4)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: color.withOpacity(0.5), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallPillarCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required Color lightColor,
    required Widget destination,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => destination)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25), width: 1),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(title,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color)),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF8E9BAA))),
            const SizedBox(height: 6),
            Text(description,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF5F6B7A))),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('Open',
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 2),
                Icon(Icons.arrow_forward_rounded, color: color, size: 14),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCrisisCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const CrisisScreen())),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE24B4A).withOpacity(0.4),
              width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFFCEBEB),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.favorite_rounded,
                  color: Color(0xFFE24B4A), size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('किसान संकट जाळे',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFE24B4A))),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE24B4A),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('24/7',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const Text('Kisan Crisis Net',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8E9BAA),
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  const Text(
                      'बात करो — AI सुनेगा, ज़रूरत पड़ी तो Kisan Mitra से जोड़ेगा',
                      style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5F6B7A),
                          height: 1.4)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Color(0xFFE24B4A), size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayTip() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF3E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF9F27).withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_rounded,
              color: Color(0xFFBA7517), size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('आजची टीप / Today\'s Tip',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF854F0B),
                        fontSize: 12)),
                SizedBox(height: 3),
                Text(
                    'पीक फोटो सकाळी चांगल्या प्रकाशात काढा for best AI diagnosis accuracy.',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF633806),
                        height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
