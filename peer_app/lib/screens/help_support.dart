import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final Map<int, bool> _expandedItems = {};

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How do I create a study group?',
      'answer':
          'Go to the Groups tab and tap "New Group". Fill in the group name, course, and description. You\'ll be automatically added as a member.'
    },
    {
      'question': 'How do I join an existing group?',
      'answer':
          'Browse groups in the Home tab, find one you\'re interested in, and tap "Join Group". You\'ll immediately be added to the group.'
    },
    {
      'question': 'Can I message students directly?',
      'answer':
          'Yes! Go to the Chat tab, select a student, and start chatting. You can message any student on the platform.'
    },
    {
      'question': 'How do I change my online status?',
      'answer':
          'Your online status is automatically managed. You\'re shown as online when the app is active. Change this in Privacy Settings.'
    },
    {
      'question': 'How do I leave a group?',
      'answer':
          'Go to the group in the Groups tab and tap "Leave Group". You\'ll be removed immediately.'
    },
    {
      'question': 'Is my data safe?',
      'answer':
          'Yes, your data is encrypted and securely stored. Check our Privacy Policy for detailed information about data protection.'
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF8C85FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: FadeTransition(
        opacity: CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Frequently Asked Questions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
              const SizedBox(height: 16),
              ..._buildFaqList(),
              const SizedBox(height: 32),
              const Text(
                'Need More Help?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6C63FF),
                ),
              ),
              const SizedBox(height: 16),
              _buildHelpCard(
                'Email Support',
                'Send us an email with your question',
                Icons.email,
                () => _launchEmail(),
              ),
              const SizedBox(height: 12),
              _buildHelpCard(
                'Video Tutorials',
                'Watch step-by-step tutorials',
                Icons.video_library,
                () => _launchUrl('https://youtube.com'),
              ),
              const SizedBox(height: 12),
              _buildHelpCard(
                'Community Forum',
                'Join our community discussions',
                Icons.forum,
                () => _launchUrl('https://community.example.com'),
              ),
              const SizedBox(height: 12),
              _buildHelpCard(
                'Report a Bug',
                'Help us improve by reporting issues',
                Icons.bug_report,
                () => _launchEmail('subject=Bug Report'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFaqList() {
    return List.generate(
      _faqs.length,
      (index) => _buildFaqTile(index),
    );
  }

  Widget _buildFaqTile(int index) {
    final isExpanded = _expandedItems[index] ?? false;
    final faq = _faqs[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey[300]!,
            blurRadius: 8,
          ),
        ],
      ),
      child: ExpansionTile(
        title: Text(
          faq['question']!,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              faq['answer']!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.6,
              ),
            ),
          ),
        ],
        onExpansionChanged: (expanded) {
          setState(() => _expandedItems[index] = expanded);
        },
      ),
    );
  }

  Widget _buildHelpCard(
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey[300]!,
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF6C63FF)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _launchEmail([String params = '']) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@studyfinder.com',
      query: params,
    );
    try {
      await launchUrl(emailLaunchUri);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch email: $e')),
      );
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch URL: $e')),
      );
    }
  }
}
