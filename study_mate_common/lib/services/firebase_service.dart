import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint, ValueNotifier;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/group.dart';
import '../models/student.dart';
import '../models/chat_message.dart';
import '../models/session_command.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  String _sessionId = 'default-session';
  bool _isMock = true;
  Timer? _syncTimer;
  int _lastModifiedTime = 0;

  final ValueNotifier<int> activeTabNotifier = ValueNotifier<int>(0);
  final ValueNotifier<String?> activeChatNotifier = ValueNotifier<String?>(null);

  bool get isMock => _isMock;
  String get sessionId => _sessionId;

  void stopLocalSyncForTesting() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  // In-memory data for local fallback. Starts empty so UI reflects real user/session data.
  List<Group> _mockGroups = [];
  List<Student> _mockStudents = [];
  List<ChatMessage> _mockMessages = [];
  List<SessionCommand> _mockCommands = [];

  // Stream controllers for mock database
  final StreamController<List<Group>> _groupsController = StreamController<List<Group>>.broadcast();
  final StreamController<List<Student>> _studentsController = StreamController<List<Student>>.broadcast();
  final StreamController<List<ChatMessage>> _messagesController = StreamController<List<ChatMessage>>.broadcast();
  final StreamController<List<SessionCommand>> _commandsController = StreamController<List<SessionCommand>>.broadcast();

  // SharedPreferences key prefix for this session
  String get _prefsPrefix => 'db_$_sessionId';

  void init({String? sessionId}) {
    if (sessionId != null && sessionId.trim().isNotEmpty) {
      _sessionId = sessionId.trim();
    }
    
    try {
      if (Firebase.apps.isNotEmpty) {
        _isMock = false;
      } else {
        _isMock = true;
      }
    } catch (_) {
      _isMock = true;
    }

    if (_isMock) {
      _loadFromPrefs(); // Load persisted data first
      _initSharedFileSync();
    }
  }

  // ── SharedPreferences persistence ────────────────────────────────────

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataJson = prefs.getString('${_prefsPrefix}_data');
      if (dataJson != null && dataJson.isNotEmpty) {
        final data = jsonDecode(dataJson) as Map<String, dynamic>;
        _applyDataMap(data);
        _emitMockData();
        debugPrint('Loaded data from SharedPreferences for session $_sessionId');
      }
    } catch (e) {
      debugPrint('Error loading from SharedPreferences: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _buildDataMap();
      await prefs.setString('${_prefsPrefix}_data', jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving to SharedPreferences: $e');
    }
  }

  Map<String, dynamic> _buildDataMap() {
    return {
      'groups': _mockGroups.map((g) => g.toMap()).toList(),
      'students': _mockStudents.map((s) => s.toMap()).toList(),
      'messages': _mockMessages.map((m) => m.toMap()).toList(),
      'commands': _mockCommands.map((c) => c.toMap()).toList(),
    };
  }

  void _applyDataMap(Map<String, dynamic> data) {
    if (data.containsKey('groups')) {
      _mockGroups = (data['groups'] as List)
          .map((x) => Group.fromMap(x as Map<String, dynamic>))
          .toList();
    }
    if (data.containsKey('students')) {
      _mockStudents = (data['students'] as List)
          .map((x) => Student.fromMap(x as Map<String, dynamic>))
          .toList();
    }
    if (data.containsKey('messages')) {
      _mockMessages = (data['messages'] as List)
          .map((x) => ChatMessage.fromMap(x as Map<String, dynamic>))
          .toList();
    }
    if (data.containsKey('commands')) {
      _mockCommands = (data['commands'] as List)
          .map((x) => SessionCommand.fromMap(x as Map<String, dynamic>))
          .toList();
    }
  }

  // ── Temp-file sync for cross-app communication ──────────────────────

  void _initSharedFileSync() {
    if (kIsWeb) return;
    
    // Stop any existing sync timer
    _syncTimer?.cancel();
    
    // Periodically poll the shared temp file (every 300ms)
    _syncTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      _readSharedFile();
    });
    
    // Try to perform a first-time read
    _readSharedFile();
  }

  void _writeSharedFile() {
    if (kIsWeb) return;
    try {
      final tempDir = io.Directory.systemTemp.path;
      final file = io.File('$tempDir/study_mate_sync_$_sessionId.json');
      final data = _buildDataMap();
      file.writeAsStringSync(jsonEncode(data));
      _lastModifiedTime = file.lastModifiedSync().millisecondsSinceEpoch;
    } catch (e) {
      debugPrint('Error writing to shared sync file: $e');
    }
  }

  void _readSharedFile() {
    if (kIsWeb) return;
    try {
      final tempDir = io.Directory.systemTemp.path;
      final file = io.File('$tempDir/study_mate_sync_$_sessionId.json');
      
      if (!file.existsSync()) {
        // If file doesn't exist yet, write the initial state to create it
        _writeSharedFile();
        return;
      }
      
      final modTime = file.lastModifiedSync().millisecondsSinceEpoch;
      if (modTime > _lastModifiedTime) {
        _lastModifiedTime = modTime;
        final content = file.readAsStringSync();
        if (content.trim().isEmpty) return;
        
        final data = jsonDecode(content) as Map<String, dynamic>;
        _applyDataMap(data);
        _emitMockData();
        
        // Also persist to SharedPreferences so data survives temp-dir cleanup
        _saveToPrefs();
      }
    } catch (e) {
      debugPrint('Error reading from shared sync file: $e');
    }
  }

  // ── Persist helper: writes to both temp file AND SharedPreferences ──

  void _persistAll() {
    _writeSharedFile();
    _saveToPrefs();
  }

  void _emitMockData() {
    _groupsController.add(List.unmodifiable(_mockGroups));
    _studentsController.add(List.unmodifiable(_mockStudents));
    _messagesController.add(List.unmodifiable(_mockMessages));
    _commandsController.add(List.unmodifiable(_mockCommands));
  }

  // ── Stream getters ──────────────────────────────────────────────────

  Stream<List<Group>> getGroupsStream() {
    if (_isMock) {
      Stream<List<Group>> mockStream() async* {
        yield List.unmodifiable(_mockGroups);
        yield* _groupsController.stream;
      }

      return mockStream();
    } else {
      return FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('groups')
          .snapshots()
          .map((snap) => snap.docs.map((doc) => Group.fromMap(doc.data())).toList());
    }
  }

  Stream<List<Student>> getStudentsStream() {
    if (_isMock) {
      Stream<List<Student>> mockStream() async* {
        yield List.unmodifiable(_mockStudents);
        yield* _studentsController.stream;
      }

      return mockStream();
    } else {
      return FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('students')
          .snapshots()
          .map((snap) => snap.docs.map((doc) => Student.fromMap(doc.data())).toList());
    }
  }

  Stream<List<ChatMessage>> getMessagesStream({String? chatId}) {
    if (_isMock) {
      List<ChatMessage> filterMessages(List<ChatMessage> messages) {
        if (chatId == null) return List.unmodifiable(messages);
        return List.unmodifiable(messages.where((m) => m.chatId == chatId));
      }

      Stream<List<ChatMessage>> mockStream() async* {
        yield filterMessages(_mockMessages);
        yield* _messagesController.stream.map(filterMessages);
      }

      return mockStream();
    } else {
      final query = FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('messages')
          .orderBy('timestamp', descending: false);
          
      return query.snapshots().map((snap) {
        final allMsgs = snap.docs.map((doc) => ChatMessage.fromMap(doc.data(), docId: doc.id)).toList();
        if (chatId != null) {
          return allMsgs.where((m) => m.chatId == chatId).toList();
        }
        return allMsgs;
      });
    }
  }

  Stream<List<SessionCommand>> getCommandsStream() {
    if (_isMock) {
      Stream<List<SessionCommand>> mockStream() async* {
        yield List.unmodifiable(_mockCommands);
        yield* _commandsController.stream;
      }

      return mockStream();
    } else {
      return FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('commands')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snap) => snap.docs.map((doc) => SessionCommand.fromMap(doc.data(), docId: doc.id)).toList());
    }
  }

  // ── Mutation methods ────────────────────────────────────────────────

  Future<void> toggleGroupJoin(String groupId) async {
    if (_isMock) {
      final index = _mockGroups.indexWhere((g) => g.id == groupId);
      if (index != -1) {
        final g = _mockGroups[index];
        _mockGroups[index] = g.copyWith(
          joined: !g.joined,
          members: g.joined ? g.members - 1 : g.members + 1,
        );
        _persistAll();
        _groupsController.add(List.from(_mockGroups));
      }
    } else {
      final docRef = FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('groups')
          .doc(groupId);
      
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snap = await transaction.get(docRef);
        if (snap.exists) {
          final data = snap.data()!;
          final bool currentJoined = data['joined'] as bool? ?? false;
          final int currentMembers = data['members'] as int? ?? 0;
          transaction.update(docRef, {
            'joined': !currentJoined,
            'members': currentJoined ? currentMembers - 1 : currentMembers + 1,
          });
        }
      });
    }
  }

  Future<void> addStudent(Student student) async {
    if (_isMock) {
      final newStudent = student.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
      _mockStudents.add(newStudent);
      _persistAll();
      _studentsController.add(List.from(_mockStudents));
    } else {
      final docRef = FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('students')
          .doc();
      await docRef.set(student.copyWith(id: docRef.id).toMap());
    }
  }

  Future<void> addGroup({
    required String name,
    required String course,
    required String description,
    String? createdBy,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final group = Group(
      id: id,
      name: name,
      course: course,
      members: 1,
      description: description,
      joined: true,
      createdBy: createdBy ?? 'Unknown',
      createdAt: DateTime.now(),
    );

    if (_isMock) {
      _mockGroups.add(group);
      _persistAll();
      _groupsController.add(List.from(_mockGroups));
    } else {
      await FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('groups')
          .doc(id)
          .set(group.toMap());
    }
  }

  Future<void> sendMessage(String text, String sender, {required String chatId}) async {
    final now = DateTime.now();
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";
    
    if (_isMock) {
      final msg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        chatId: chatId,
        text: text,
        sender: sender,
        time: timeStr,
        timestamp: now,
      );
      _mockMessages.add(msg);
      _persistAll();
      _messagesController.add(List.from(_mockMessages));
    } else {
      final docRef = FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('messages')
          .doc();
      
      final msg = ChatMessage(
        id: docRef.id,
        chatId: chatId,
        text: text,
        sender: sender,
        time: timeStr,
        timestamp: now,
      );
      await docRef.set(msg.toMap());
    }
  }

  Future<void> sendCommand(String action, Map<String, dynamic> payload) async {
    final now = DateTime.now();
    if (_isMock) {
      final cmd = SessionCommand(
        id: now.millisecondsSinceEpoch.toString(),
        action: action,
        payload: payload,
        status: 'pending',
        timestamp: now,
      );
      _mockCommands.add(cmd);
      _persistAll();
      _commandsController.add(List.from(_mockCommands));
    } else {
      final docRef = FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('commands')
          .doc();
      
      final cmd = SessionCommand(
        id: docRef.id,
        action: action,
        payload: payload,
        status: 'pending',
        timestamp: now,
      );
      await docRef.set(cmd.toMap());
    }
  }

  Future<void> updateCommandStatus(String commandId, String status) async {
    if (_isMock) {
      final index = _mockCommands.indexWhere((c) => c.id == commandId);
      if (index != -1) {
        final c = _mockCommands[index];
        _mockCommands[index] = SessionCommand(
          id: c.id,
          action: c.action,
          payload: c.payload,
          status: status,
          timestamp: c.timestamp,
        );
        _persistAll();
        _commandsController.add(List.from(_mockCommands));
      }
    } else {
      await FirebaseFirestore.instance
          .collection('sessions')
          .doc(_sessionId)
          .collection('commands')
          .doc(commandId)
          .update({'status': status});
    }
  }
}
