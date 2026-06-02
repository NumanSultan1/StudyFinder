import 'package:flutter/material.dart';
import 'package:study_mate_common/study_mate_common.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _sessionController = TextEditingController();
  String _displayName = 'User';
  String _bio = 'No bio yet';
  String _avatarColor = '6C63FF';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  void _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _displayName = prefs.getString('displayName') ?? 'User';
        _bio = prefs.getString('userBio') ?? 'No bio yet';
        _avatarColor = prefs.getString('avatarColor') ?? '6C63FF';
      });
    } catch (e) {
      // Silently fail - use defaults
    }
  }

  @override
  void dispose() {
    _sessionController.dispose();
    super.dispose();
  }

  void _showChangeSessionDialog() {
    _sessionController.text = FirebaseService().sessionId;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Session ID'),
        content: TextField(
          controller: _sessionController,
          decoration: const InputDecoration(
            hintText: 'Enter session ID (e.g. math-class-1)',
            labelText: 'Session ID',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newSessionId = _sessionController.text.trim();
              if (newSessionId.isNotEmpty) {
                FirebaseService().init(sessionId: newSessionId);
                setState(() {});
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Connected to session: $newSessionId')),
                );
              }
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  void _showQrCodeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pairing QR Code', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Scan this QR code from the Peer App to pair instantly.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              height: 200,
              child: QrImageView(
                data: FirebaseService().sessionId,
                version: QrVersions.auto,
                size: 200.0,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF6C63FF),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF6C63FF),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Session: ${FirebaseService().sessionId}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _sendTestAlert() {
    FirebaseService().sendCommand('alert', {
      'message': 'Hello from the Controller App!',
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alert command sent to Peer App')),
    );
  }



  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out? You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await AuthService().signOut();
              if (mounted) {
                Navigator.pop(context);
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSessionId = FirebaseService().sessionId;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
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
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Avatar with user's color
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Color(int.parse('0xFF$_avatarColor')),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(int.parse('0xFF$_avatarColor')).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _displayName.isEmpty ? '?' : _displayName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(_displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(_bio, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text('User', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            
            const SizedBox(height: 24),

            // Stats row
            StreamBuilder<List<Group>>(
              stream: FirebaseService().getGroupsStream(),
              builder: (context, groupsSnapshot) {
                final groups = groupsSnapshot.data ?? [];
                final courses = groups.map((group) => group.course).where((course) => course.isNotEmpty).toSet().length;

                return StreamBuilder<List<Student>>(
                  stream: FirebaseService().getStudentsStream(),
                  builder: (context, studentsSnapshot) {
                    final students = studentsSnapshot.data ?? [];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStat('Groups', '${groups.length}'),
                          Container(height: 40, width: 1, color: Colors.grey[300]),
                          _buildStat('Peers', '${students.length}'),
                          Container(height: 40, width: 1, color: Colors.grey[300]),
                          _buildStat('Courses', '$courses'),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 24),
            // Mock Mode status banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: FirebaseService().isMock ? Colors.amber[50] : Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FirebaseService().isMock ? Colors.amber[300]! : Colors.green[300]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      FirebaseService().isMock ? Icons.cloud_off : Icons.cloud_done,
                      color: FirebaseService().isMock ? Colors.amber[800] : Colors.green[800],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            FirebaseService().isMock ? 'Running in Mock/Offline Mode' : 'Connected to Firestore Live',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: FirebaseService().isMock ? Colors.amber[900] : Colors.green[900],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            FirebaseService().isMock
                                ? 'Changes will sync locally on this machine.'
                                : 'Syncing in real-time with the cloud.',
                            style: TextStyle(
                              fontSize: 12,
                              color: FirebaseService().isMock ? Colors.amber[800] : Colors.green[800],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Pairing Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Session Pairing',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6C63FF)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pair with Peer App to start remote commands.',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.link, color: Colors.grey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Current Session: $currentSessionId',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _showChangeSessionDialog,
                            icon: const Icon(Icons.edit, size: 16),
                            label: const Text('Change'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.black87,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _showQrCodeDialog,
                            icon: const Icon(Icons.qr_code, size: 16),
                            label: const Text('QR Code'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C63FF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _sendTestAlert,
                          icon: const Icon(Icons.notifications_active, color: Color(0xFF6C63FF)),
                          label: const Text('Send Test Alert to Peer', style: TextStyle(color: Color(0xFF6C63FF))),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF6C63FF)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(),

            // Edit Profile
            _buildSettingsItem(
              context,
              Icons.edit,
              'Edit Profile',
              () => Navigator.pushNamed(context, '/profile_settings'),
            ),

            // Settings list
            _buildSettingsItem(
              context,
              Icons.notifications,
              'Notifications',
              () => Navigator.pushNamed(context, '/notifications'),
            ),
            _buildSettingsItem(
              context,
              Icons.lock,
              'Privacy',
              () => Navigator.pushNamed(context, '/privacy'),
            ),
            _buildSettingsItem(
              context,
              Icons.help,
              'Help & Support',
              () => Navigator.pushNamed(context, '/help'),
            ),
            _buildSettingsItem(
              context,
              Icons.info,
              'About',
              () => Navigator.pushNamed(context, '/about'),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showLogoutDialog,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Log Out', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  static Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF6C63FF))),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }

  static Widget _buildSettingsItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF6C63FF)),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
