import 'package:flutter/material.dart';
import 'package:study_mate_common/study_mate_common.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  String? _selectedChatId;
  Student? _selectedStudent;
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _selectedChatId = FirebaseService().activeChatNotifier.value;
    FirebaseService().activeChatNotifier.addListener(_chatListener);
  }

  @override
  void dispose() {
    FirebaseService().activeChatNotifier.removeListener(_chatListener);
    _messageController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _chatListener() {
    final activeChat = FirebaseService().activeChatNotifier.value;
    if (activeChat != null) {
      setState(() {
        _selectedChatId = activeChat;
      });
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedChatId != null) {
      return _buildConversationView();
    }
    return _buildChatListView();
  }

  Widget _buildChatListView() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats', style: TextStyle(fontWeight: FontWeight.bold)),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddStudentDialog(context),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search messages...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF6C63FF)),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Student>>(
              stream: FirebaseService().getStudentsStream(),
              builder: (context, studentsSnapshot) {
                if (studentsSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (studentsSnapshot.hasError) {
                  return Center(child: Text('Error loading chats: ${studentsSnapshot.error}'));
                }

                final students = studentsSnapshot.data ?? [];
                final query = _searchController.text.trim().toLowerCase();
                final filteredStudents = students.where((student) {
                  if (query.isEmpty) return true;
                  return student.name.toLowerCase().contains(query) ||
                      student.course.toLowerCase().contains(query);
                }).toList();

                if (filteredStudents.isEmpty) {
                  return Center(
                    child: Text(query.isEmpty ? 'No students available to chat with' : 'No chats match "$query"'),
                  );
                }

                return StreamBuilder<List<ChatMessage>>(
                  stream: FirebaseService().getMessagesStream(),
                  builder: (context, messagesSnapshot) {
                    final messages = messagesSnapshot.data ?? [];
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredStudents.length,
                      separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey[200]),
                      itemBuilder: (context, index) {
                        final student = filteredStudents[index];
                        final studentMessages = messages.where((m) => m.chatId == student.id).toList()
                          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
                        final lastMessage = studentMessages.isEmpty ? null : studentMessages.last;

                        return ListTile(
                          leading: Stack(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                                child: Text(student.emoji, style: const TextStyle(fontSize: 24)),
                              ),
                              if (student.online)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            lastMessage?.text ?? student.course,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            lastMessage?.time ?? (student.online ? 'Online' : ''),
                            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                          ),
                          onTap: () {
                            FirebaseService().activeChatNotifier.value = student.id;
                            setState(() {
                              _selectedChatId = student.id;
                              _selectedStudent = student;
                            });
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationView() {
    return StreamBuilder<List<Student>>(
      stream: FirebaseService().getStudentsStream(),
      builder: (context, studentsSnapshot) {
        final students = studentsSnapshot.data ?? [];
        Student? selectedStudent = _selectedStudent;
        for (final student in students) {
          if (student.id == _selectedChatId) {
            selectedStudent = student;
            break;
          }
        }

        return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            FirebaseService().activeChatNotifier.value = null;
            setState(() => _selectedChatId = null);
          },
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: Text(selectedStudent?.emoji ?? '🎓'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedStudent?.name ?? 'Chat', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  if (selectedStudent?.online == true)
                    const Text('Online', style: TextStyle(fontSize: 12, color: Colors.greenAccent)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Messages Stream
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: FirebaseService().getMessagesStream(chatId: _selectedChatId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error loading messages: ${snapshot.error}'));
                }
                
                final messages = snapshot.data ?? [];
                
                // Scroll to bottom after frame rendered
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet. Start the conversation.',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    
                    final isMe = msg.sender == 'me'; 
                    
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        child: Column(
                          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isMe ? const Color(0xFF6C63FF) : Colors.grey[200],
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                                  bottomRight: Radius.circular(isMe ? 4 : 16),
                                ),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(msg.time, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Input
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendCurrentMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF6C63FF),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendCurrentMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
      },
    );
  }

  void _sendCurrentMessage() async {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      _messageController.clear();
      await FirebaseService().sendMessage(text, 'me', chatId: _selectedChatId!);
      _scrollToBottom();
    }
  }

  void _showAddStudentDialog(BuildContext context) {
    final nameController = TextEditingController();
    final courseController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. John Doe'),
            ),
            TextField(
              controller: courseController,
              decoration: const InputDecoration(labelText: 'Course', hintText: 'e.g. Computer Science'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                FirebaseService().addStudent(Student(
                  id: '',
                  name: nameController.text.trim(),
                  course: courseController.text.trim(),
                  emoji: '🎓',
                  online: true,
                ));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
