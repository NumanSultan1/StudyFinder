import 'package:flutter/material.dart';
import 'package:study_mate_common/study_mate_common.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyFinder', style: TextStyle(fontWeight: FontWeight.bold)),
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
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Chip(
              label: Text(
                FirebaseService().isMock ? 'Mock Mode' : 'Live Sync',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              backgroundColor: FirebaseService().isMock ? Colors.amber[800] : Colors.green[800],
              side: BorderSide.none,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey[50]!, Colors.grey[100]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search input
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search groups or topics...',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF6C63FF)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              const Text(
                'Suggested Groups',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              
              Expanded(
                child: StreamBuilder<List<Group>>(
                  stream: FirebaseService().getGroupsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error loading groups: ${snapshot.error}'));
                    }
                    final groups = (snapshot.data ?? []).where((group) {
                      if (query.isEmpty) return true;
                      return group.name.toLowerCase().contains(query) ||
                          group.course.toLowerCase().contains(query) ||
                          group.description.toLowerCase().contains(query);
                    }).toList();
                    if (groups.isEmpty) {
                      return Center(child: Text(query.isEmpty ? 'No groups found' : 'No groups match "$query"'));
                    }
                    
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              radius: 24,
                              backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                              child: const Icon(Icons.group, color: Color(0xFF6C63FF)),
                            ),
                            title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${group.course} • ${group.members} members'),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: group.joined ? Colors.green[50] : const Color(0xFF6C63FF).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                group.joined ? 'Joined' : 'Open',
                                style: TextStyle(
                                  color: group.joined ? Colors.green[700] : const Color(0xFF6C63FF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 24),
              const Text(
                'Suggested Students',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              
              Expanded(
                child: StreamBuilder<List<Student>>(
                  stream: FirebaseService().getStudentsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error loading students: ${snapshot.error}'));
                    }
                    final students = (snapshot.data ?? []).where((student) {
                      if (query.isEmpty) return true;
                      return student.name.toLowerCase().contains(query) ||
                          student.course.toLowerCase().contains(query);
                    }).toList();
                    if (students.isEmpty) {
                      return Center(child: Text(query.isEmpty ? 'No students found' : 'No students match "$query"'));
                    }
                    
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                                  child: Text(student.emoji, style: const TextStyle(fontSize: 24)),
                                ),
                                if (student.online)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(student.course),
                            trailing: IconButton(
                              icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFF6C63FF)),
                              onPressed: () {
                                // Navigate programmatically to Chat tab and select this student
                                FirebaseService().activeChatNotifier.value = student.id;
                                FirebaseService().activeTabNotifier.value = 2;
                                FirebaseService().sendCommand('navigate_chat', {'studentId': student.id});
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
