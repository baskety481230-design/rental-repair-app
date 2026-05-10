import 'dart:async';

import 'package:uuid/uuid.dart';

import 'mock_data.dart';
import 'models.dart';

const _uuid = Uuid();

class AuthRepository {
  AppUser? _current;
  final _controller = StreamController<AppUser?>.broadcast();

  Stream<AppUser?> watchUser() async* {
    yield _current;
    yield* _controller.stream;
  }

  AppUser? get currentUser => _current;

  Future<AppUser> signIn({required String email, required String password, required UserRole role}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final user = role == UserRole.admin ? MockData.admin : MockData.owner;
    _current = user;
    _controller.add(user);
    return user;
  }

  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _current = null;
    _controller.add(null);
  }
}

class RepairRepository {
  final List<RepairRequest> _items = MockData.repairs();
  final _controller = StreamController<List<RepairRequest>>.broadcast();

  Stream<List<RepairRequest>> watchAll() async* {
    yield List.unmodifiable(_items);
    yield* _controller.stream;
  }

  List<RepairRequest> all() => List.unmodifiable(_items);

  RepairRequest? byId(String id) => _items.where((e) => e.id == id).firstOrNull;

  List<RepairRequest> forOwner(String ownerId) =>
      _items.where((e) => e.ownerId == ownerId).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Future<RepairRequest> create({
    required String ownerId,
    required String propertyId,
    required String title,
    required String description,
    required RepairCategory category,
    required RepairUrgency urgency,
    List<RepairAttachment> attachments = const [],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final now = DateTime.now();
    final req = RepairRequest(
      id: 'req-${_uuid.v4().substring(0, 8)}',
      ownerId: ownerId,
      propertyId: propertyId,
      title: title,
      description: description,
      category: category,
      urgency: urgency,
      status: RepairStatus.received,
      createdAt: now,
      updatedAt: now,
      attachments: attachments,
    );
    _items.insert(0, req);
    _controller.add(List.unmodifiable(_items));
    return req;
  }

  Future<void> updateStatus(String id, RepairStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(status: status, updatedAt: DateTime.now());
    _controller.add(List.unmodifiable(_items));
  }
}

class ChatRepository {
  final List<ChatThread> _threads = MockData.chatThreads();
  final Map<String, List<ChatMessage>> _messages = {
    for (final t in MockData.chatThreads()) t.id: MockData.messagesFor(t.id),
  };

  final _threadsCtrl = StreamController<List<ChatThread>>.broadcast();
  final Map<String, StreamController<List<ChatMessage>>> _msgCtrls = {};

  Stream<List<ChatThread>> watchThreads() async* {
    yield List.unmodifiable(_threads);
    yield* _threadsCtrl.stream;
  }

  Stream<List<ChatMessage>> watchMessages(String threadId) async* {
    final ctrl = _msgCtrls.putIfAbsent(threadId, () => StreamController<List<ChatMessage>>.broadcast());
    yield List.unmodifiable(_messages[threadId] ?? const []);
    yield* ctrl.stream;
  }

  ChatThread? threadById(String id) => _threads.where((t) => t.id == id).firstOrNull;

  Future<ChatMessage> send({
    required String threadId,
    required ChatSender sender,
    required String senderName,
    required String text,
    List<RepairAttachment> attachments = const [],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final msg = ChatMessage(
      id: 'm-${_uuid.v4().substring(0, 6)}',
      threadId: threadId,
      sender: sender,
      senderName: senderName,
      text: text,
      sentAt: DateTime.now(),
      read: true,
      attachments: attachments,
    );
    final list = _messages.putIfAbsent(threadId, () => []);
    list.add(msg);

    final tIdx = _threads.indexWhere((t) => t.id == threadId);
    if (tIdx >= 0) {
      final old = _threads[tIdx];
      _threads[tIdx] = ChatThread(
        id: old.id,
        ownerId: old.ownerId,
        repairRequestId: old.repairRequestId,
        title: old.title,
        lastMessagePreview: text.length > 60 ? '${text.substring(0, 60)}…' : text,
        lastMessageAt: msg.sentAt,
        unreadCount: 0,
      );
      _threadsCtrl.add(List.unmodifiable(_threads));
    }
    _msgCtrls[threadId]?.add(List.unmodifiable(list));

    if (sender == ChatSender.owner) {
      Future.delayed(const Duration(seconds: 2), () => _autoReply(threadId));
    }
    return msg;
  }

  void _autoReply(String threadId) {
    final reply = ChatMessage(
      id: 'm-${_uuid.v4().substring(0, 6)}',
      threadId: threadId,
      sender: ChatSender.admin,
      senderName: '管理会社 田中',
      text: 'メッセージを確認いたしました。担当者から改めてご連絡いたします。',
      sentAt: DateTime.now(),
      read: false,
    );
    final list = _messages.putIfAbsent(threadId, () => []);
    list.add(reply);
    _msgCtrls[threadId]?.add(List.unmodifiable(list));

    final tIdx = _threads.indexWhere((t) => t.id == threadId);
    if (tIdx >= 0) {
      final old = _threads[tIdx];
      _threads[tIdx] = ChatThread(
        id: old.id,
        ownerId: old.ownerId,
        repairRequestId: old.repairRequestId,
        title: old.title,
        lastMessagePreview: reply.text,
        lastMessageAt: reply.sentAt,
        unreadCount: old.unreadCount + 1,
      );
      _threadsCtrl.add(List.unmodifiable(_threads));
    }
  }

  Future<void> markRead(String threadId) async {
    final list = _messages[threadId];
    if (list == null) return;
    for (var i = 0; i < list.length; i++) {
      if (!list[i].read) {
        list[i] = ChatMessage(
          id: list[i].id,
          threadId: list[i].threadId,
          sender: list[i].sender,
          senderName: list[i].senderName,
          text: list[i].text,
          sentAt: list[i].sentAt,
          read: true,
          attachments: list[i].attachments,
        );
      }
    }
    final tIdx = _threads.indexWhere((t) => t.id == threadId);
    if (tIdx >= 0) {
      final old = _threads[tIdx];
      _threads[tIdx] = ChatThread(
        id: old.id,
        ownerId: old.ownerId,
        repairRequestId: old.repairRequestId,
        title: old.title,
        lastMessagePreview: old.lastMessagePreview,
        lastMessageAt: old.lastMessageAt,
        unreadCount: 0,
      );
      _threadsCtrl.add(List.unmodifiable(_threads));
    }
  }
}

class NotificationRepository {
  final List<AppNotification> _items = MockData.notifications();
  final _controller = StreamController<List<AppNotification>>.broadcast();

  Stream<List<AppNotification>> watchAll() async* {
    yield List.unmodifiable(_items);
    yield* _controller.stream;
  }

  List<AppNotification> all() => List.unmodifiable(_items);

  int unreadCount() => _items.where((e) => !e.read).length;

  Future<void> markRead(String id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(read: true);
    _controller.add(List.unmodifiable(_items));
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(read: true);
    }
    _controller.add(List.unmodifiable(_items));
  }
}

class PropertyRepository {
  final List<Property> _items = MockData.properties;

  List<Property> all() => List.unmodifiable(_items);
  List<Property> forOwner(String ownerId) => _items.where((p) => p.ownerId == ownerId).toList();
  Property? byId(String id) => _items.where((p) => p.id == id).firstOrNull;
}

class ContractRepository {
  final List<Contract> _items = MockData.contracts();

  List<Contract> forOwner(String ownerId) => _items.where((c) => c.ownerId == ownerId).toList();
  Contract? forProperty(String propertyId) =>
      _items.where((c) => c.propertyId == propertyId).firstOrNull;
}

class InvoiceRepository {
  final List<Invoice> _items = MockData.invoices();

  List<Invoice> forOwner(String ownerId) =>
      _items.where((i) => i.ownerId == ownerId).toList()
        ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
}

class InspectionRepository {
  final List<Inspection> _items = MockData.inspections();

  List<Inspection> all() {
    final list = List<Inspection>.from(_items);
    list.sort((a, b) => b.inspectedAt.compareTo(a.inspectedAt));
    return list;
  }

  List<Inspection> forProperty(String propertyId) =>
      _items.where((i) => i.propertyId == propertyId).toList()
        ..sort((a, b) => b.inspectedAt.compareTo(a.inspectedAt));
}
