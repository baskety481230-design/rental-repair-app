import 'package:flutter/material.dart';

enum UserRole { owner, admin }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final String? phone;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.phone,
  });
}

class Property {
  final String id;
  final String ownerId;
  final String name;
  final String address;
  final String type;
  final int units;
  final int yearBuilt;
  final String? imageUrl;

  const Property({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.type,
    required this.units,
    required this.yearBuilt,
    this.imageUrl,
  });
}

enum RepairCategory {
  water('水回り', Icons.water_drop_outlined),
  electric('電気・照明', Icons.bolt_outlined),
  ac('エアコン・空調', Icons.ac_unit),
  lock('鍵・セキュリティ', Icons.lock_outline),
  appliance('設備・家電', Icons.kitchen_outlined),
  exterior('外装・共用部', Icons.apartment_outlined),
  other('その他', Icons.build_outlined);

  final String label;
  final IconData icon;
  const RepairCategory(this.label, this.icon);
}

enum RepairUrgency {
  low('通常', Color(0xFF6B7280)),
  medium('優先', Color(0xFFE08E45)),
  high('緊急', Color(0xFFDC2626));

  final String label;
  final Color color;
  const RepairUrgency(this.label, this.color);
}

enum RepairStatus {
  received('受付済'),
  inProgress('対応中'),
  scheduled('訪問日確定'),
  completed('完了'),
  cancelled('キャンセル');

  final String label;
  const RepairStatus(this.label);

  bool get isActive => this == received || this == inProgress || this == scheduled;
}

class RepairAttachment {
  final String id;
  final String name;
  final String type;
  final int sizeBytes;
  final String? url;

  const RepairAttachment({
    required this.id,
    required this.name,
    required this.type,
    required this.sizeBytes,
    this.url,
  });

  bool get isImage => type.startsWith('image/');
  bool get isVideo => type.startsWith('video/');
}

class RepairRequest {
  final String id;
  final String ownerId;
  final String propertyId;
  final String title;
  final String description;
  final RepairCategory category;
  final RepairUrgency urgency;
  final RepairStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? scheduledAt;
  final List<RepairAttachment> attachments;
  final int? estimatedCost;
  final String? assignedContractor;

  const RepairRequest({
    required this.id,
    required this.ownerId,
    required this.propertyId,
    required this.title,
    required this.description,
    required this.category,
    required this.urgency,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.scheduledAt,
    this.attachments = const [],
    this.estimatedCost,
    this.assignedContractor,
  });

  RepairRequest copyWith({
    RepairStatus? status,
    DateTime? scheduledAt,
    DateTime? updatedAt,
    List<RepairAttachment>? attachments,
    int? estimatedCost,
    String? assignedContractor,
  }) =>
      RepairRequest(
        id: id,
        ownerId: ownerId,
        propertyId: propertyId,
        title: title,
        description: description,
        category: category,
        urgency: urgency,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        scheduledAt: scheduledAt ?? this.scheduledAt,
        attachments: attachments ?? this.attachments,
        estimatedCost: estimatedCost ?? this.estimatedCost,
        assignedContractor: assignedContractor ?? this.assignedContractor,
      );
}

enum ChatSender { owner, admin, system }

class ChatMessage {
  final String id;
  final String threadId;
  final ChatSender sender;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final bool read;
  final List<RepairAttachment> attachments;

  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.sender,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.read = false,
    this.attachments = const [],
  });
}

class ChatThread {
  final String id;
  final String ownerId;
  final String? repairRequestId;
  final String title;
  final String? lastMessagePreview;
  final DateTime lastMessageAt;
  final int unreadCount;

  const ChatThread({
    required this.id,
    required this.ownerId,
    this.repairRequestId,
    required this.title,
    this.lastMessagePreview,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });
}

enum NotificationType {
  repairUpdate('修理依頼', Icons.build_circle_outlined),
  message('メッセージ', Icons.chat_bubble_outline),
  schedule('訪問予定', Icons.event_available_outlined),
  invoice('請求', Icons.receipt_long_outlined),
  system('お知らせ', Icons.info_outline);

  final String label;
  final IconData icon;
  const NotificationType(this.label, this.icon);
}

class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final String? linkPath;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.linkPath,
  });

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        userId: userId,
        type: type,
        title: title,
        body: body,
        createdAt: createdAt,
        read: read ?? this.read,
        linkPath: linkPath,
      );
}

enum ContractStatus { active, expiring, terminated }

class Contract {
  final String id;
  final String ownerId;
  final String propertyId;
  final String managementCompany;
  final DateTime startDate;
  final DateTime endDate;
  final int monthlyFee;
  final ContractStatus status;
  final List<String> services;

  const Contract({
    required this.id,
    required this.ownerId,
    required this.propertyId,
    required this.managementCompany,
    required this.startDate,
    required this.endDate,
    required this.monthlyFee,
    required this.status,
    required this.services,
  });
}

enum InvoiceStatus { paid, unpaid, overdue }

class Invoice {
  final String id;
  final String ownerId;
  final String? repairRequestId;
  final String propertyId;
  final String title;
  final int amount;
  final DateTime issuedAt;
  final DateTime dueAt;
  final InvoiceStatus status;

  const Invoice({
    required this.id,
    required this.ownerId,
    this.repairRequestId,
    required this.propertyId,
    required this.title,
    required this.amount,
    required this.issuedAt,
    required this.dueAt,
    required this.status,
  });
}

enum InspectionResult { good, attention, action }

class Inspection {
  final String id;
  final String propertyId;
  final DateTime inspectedAt;
  final String inspector;
  final String summary;
  final InspectionResult result;
  final List<String> findings;

  const Inspection({
    required this.id,
    required this.propertyId,
    required this.inspectedAt,
    required this.inspector,
    required this.summary,
    required this.result,
    required this.findings,
  });
}
