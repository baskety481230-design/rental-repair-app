import 'models.dart';

class MockData {
  MockData._();

  static final AppUser owner = const AppUser(
    id: 'owner-001',
    name: '山田 太郎',
    email: 'owner@example.com',
    role: UserRole.owner,
    phone: '090-1234-5678',
  );

  static final AppUser admin = const AppUser(
    id: 'admin-001',
    name: '管理会社 田中',
    email: 'admin@example.com',
    role: UserRole.admin,
    phone: '03-1234-5678',
  );

  static final List<AppUser> otherOwners = [
    const AppUser(id: 'owner-002', name: '佐藤 花子', email: 'sato@example.com', role: UserRole.owner),
    const AppUser(id: 'owner-003', name: '鈴木 一郎', email: 'suzuki@example.com', role: UserRole.owner),
    const AppUser(id: 'owner-004', name: '高橋 美咲', email: 'takahashi@example.com', role: UserRole.owner),
  ];

  static final List<Property> properties = [
    const Property(
      id: 'prop-001',
      ownerId: 'owner-001',
      name: 'グレース青山 201号室',
      address: '東京都港区南青山3-15-2',
      type: 'マンション',
      units: 1,
      yearBuilt: 2015,
    ),
    const Property(
      id: 'prop-002',
      ownerId: 'owner-001',
      name: 'パークサイド渋谷',
      address: '東京都渋谷区神宮前6-8-12',
      type: 'マンション 1棟',
      units: 12,
      yearBuilt: 2008,
    ),
    const Property(
      id: 'prop-003',
      ownerId: 'owner-001',
      name: 'ベルコート目黒 305号室',
      address: '東京都目黒区中目黒2-4-7',
      type: 'マンション',
      units: 1,
      yearBuilt: 2019,
    ),
    const Property(
      id: 'prop-004',
      ownerId: 'owner-002',
      name: 'メゾン世田谷',
      address: '東京都世田谷区三軒茶屋1-22-5',
      type: 'アパート 1棟',
      units: 8,
      yearBuilt: 2003,
    ),
  ];

  static List<RepairRequest> repairs() {
    final now = DateTime.now();
    return [
      RepairRequest(
        id: 'req-001',
        ownerId: 'owner-001',
        propertyId: 'prop-001',
        title: 'キッチンの蛇口から水漏れ',
        description: 'シンク下の収納が濡れています。蛇口の付け根から少しずつ漏れているようです。\n入居者から連絡を受けました。',
        category: RepairCategory.water,
        urgency: RepairUrgency.high,
        status: RepairStatus.scheduled,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 5)),
        scheduledAt: now.add(const Duration(days: 1, hours: 4)),
        estimatedCost: 18000,
        assignedContractor: '株式会社水まわり工房',
        attachments: const [
          RepairAttachment(id: 'a1', name: 'sink_leak.jpg', type: 'image/jpeg', sizeBytes: 1240000),
          RepairAttachment(id: 'a2', name: 'cabinet.jpg', type: 'image/jpeg', sizeBytes: 980000),
        ],
      ),
      RepairRequest(
        id: 'req-002',
        ownerId: 'owner-001',
        propertyId: 'prop-002',
        title: '共用部の蛍光灯が切れている',
        description: '2階廊下の蛍光灯2本が切れています。',
        category: RepairCategory.electric,
        urgency: RepairUrgency.medium,
        status: RepairStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 1)),
        estimatedCost: 6000,
      ),
      RepairRequest(
        id: 'req-003',
        ownerId: 'owner-001',
        propertyId: 'prop-001',
        title: 'エアコンの効きが悪い',
        description: '冷房をつけても部屋が冷えにくいとの連絡。フィルター清掃済みでも改善せず。',
        category: RepairCategory.ac,
        urgency: RepairUrgency.medium,
        status: RepairStatus.received,
        createdAt: now.subtract(const Duration(hours: 8)),
        updatedAt: now.subtract(const Duration(hours: 8)),
      ),
      RepairRequest(
        id: 'req-004',
        ownerId: 'owner-001',
        propertyId: 'prop-003',
        title: '玄関ドアの建付け不良',
        description: '玄関ドアが閉まりにくく、施錠時に引っかかります。',
        category: RepairCategory.lock,
        urgency: RepairUrgency.low,
        status: RepairStatus.completed,
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now.subtract(const Duration(days: 12)),
        scheduledAt: now.subtract(const Duration(days: 14)),
        estimatedCost: 8500,
        assignedContractor: 'カギの救急車',
      ),
      RepairRequest(
        id: 'req-005',
        ownerId: 'owner-001',
        propertyId: 'prop-002',
        title: '給湯器エラー表示',
        description: 'リモコンに「E110」のエラーが表示され、お湯が出ません。',
        category: RepairCategory.appliance,
        urgency: RepairUrgency.high,
        status: RepairStatus.completed,
        createdAt: now.subtract(const Duration(days: 32)),
        updatedAt: now.subtract(const Duration(days: 28)),
        scheduledAt: now.subtract(const Duration(days: 30)),
        estimatedCost: 42000,
        assignedContractor: '東京ガス指定工事店',
      ),
      RepairRequest(
        id: 'req-006',
        ownerId: 'owner-001',
        propertyId: 'prop-002',
        title: '外壁タイルの一部剥離',
        description: '正面外壁、3階付近のタイルが一部浮いている可能性。',
        category: RepairCategory.exterior,
        urgency: RepairUrgency.medium,
        status: RepairStatus.received,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      RepairRequest(
        id: 'req-007',
        ownerId: 'owner-002',
        propertyId: 'prop-004',
        title: '網戸の破れ',
        description: '101号室の網戸に大きな穴が空いています。',
        category: RepairCategory.other,
        urgency: RepairUrgency.low,
        status: RepairStatus.received,
        createdAt: now.subtract(const Duration(hours: 18)),
        updatedAt: now.subtract(const Duration(hours: 18)),
      ),
    ];
  }

  static List<ChatThread> chatThreads() {
    final now = DateTime.now();
    return [
      ChatThread(
        id: 'thread-001',
        ownerId: 'owner-001',
        repairRequestId: 'req-001',
        title: 'キッチンの蛇口から水漏れ',
        lastMessagePreview: '訪問日を明日14:00で確定しました。',
        lastMessageAt: now.subtract(const Duration(hours: 5)),
        unreadCount: 1,
      ),
      ChatThread(
        id: 'thread-002',
        ownerId: 'owner-001',
        repairRequestId: 'req-002',
        title: '共用部の蛍光灯が切れている',
        lastMessagePreview: '本日中に交換手配します。',
        lastMessageAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      ChatThread(
        id: 'thread-003',
        ownerId: 'owner-001',
        title: '一般のお問い合わせ',
        lastMessagePreview: '点検報告書をアップロードしました。',
        lastMessageAt: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  static List<ChatMessage> messagesFor(String threadId) {
    final now = DateTime.now();
    if (threadId == 'thread-001') {
      return [
        ChatMessage(
          id: 'm1',
          threadId: threadId,
          sender: ChatSender.system,
          senderName: 'システム',
          text: '修理依頼「キッチンの蛇口から水漏れ」が受け付けられました。',
          sentAt: now.subtract(const Duration(days: 2)),
          read: true,
        ),
        ChatMessage(
          id: 'm2',
          threadId: threadId,
          sender: ChatSender.admin,
          senderName: '管理会社 田中',
          text: '依頼を拝見しました。本日中に業者を手配いたします。',
          sentAt: now.subtract(const Duration(days: 2, hours: -1)),
          read: true,
        ),
        ChatMessage(
          id: 'm3',
          threadId: threadId,
          sender: ChatSender.owner,
          senderName: '山田 太郎',
          text: 'ありがとうございます。入居者の在宅時間は平日18時以降か土日終日です。',
          sentAt: now.subtract(const Duration(days: 1, hours: 22)),
          read: true,
        ),
        ChatMessage(
          id: 'm4',
          threadId: threadId,
          sender: ChatSender.admin,
          senderName: '管理会社 田中',
          text: '承知しました。業者と調整の上、改めてご連絡いたします。',
          sentAt: now.subtract(const Duration(days: 1, hours: 21)),
          read: true,
        ),
        ChatMessage(
          id: 'm5',
          threadId: threadId,
          sender: ChatSender.admin,
          senderName: '管理会社 田中',
          text: '訪問日を明日14:00で確定しました。お見積もり概算 18,000円です。',
          sentAt: now.subtract(const Duration(hours: 5)),
          read: false,
        ),
      ];
    } else if (threadId == 'thread-002') {
      return [
        ChatMessage(
          id: 'm1',
          threadId: threadId,
          sender: ChatSender.owner,
          senderName: '山田 太郎',
          text: '2階廊下の蛍光灯が切れているようです。',
          sentAt: now.subtract(const Duration(days: 4)),
          read: true,
        ),
        ChatMessage(
          id: 'm2',
          threadId: threadId,
          sender: ChatSender.admin,
          senderName: '管理会社 田中',
          text: '本日中に交換手配します。',
          sentAt: now.subtract(const Duration(days: 1, hours: 2)),
          read: true,
        ),
      ];
    }
    return [
      ChatMessage(
        id: 'm1',
        threadId: threadId,
        sender: ChatSender.admin,
        senderName: '管理会社 田中',
        text: '点検報告書をアップロードしました。ご確認ください。',
        sentAt: now.subtract(const Duration(days: 6)),
        read: true,
      ),
    ];
  }

  static List<AppNotification> notifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        userId: 'owner-001',
        type: NotificationType.schedule,
        title: '訪問日確定: キッチンの水漏れ修理',
        body: '明日 14:00 に水まわり工房が訪問予定です。',
        createdAt: now.subtract(const Duration(hours: 5)),
        linkPath: '/repairs/req-001',
      ),
      AppNotification(
        id: 'n2',
        userId: 'owner-001',
        type: NotificationType.message,
        title: '新しいメッセージ',
        body: '管理会社 田中: 訪問日を明日14:00で確定しました。',
        createdAt: now.subtract(const Duration(hours: 5)),
        linkPath: '/chat/thread-001',
      ),
      AppNotification(
        id: 'n3',
        userId: 'owner-001',
        type: NotificationType.repairUpdate,
        title: '対応中: 共用部の蛍光灯',
        body: '業者を手配しました。対応開始しています。',
        createdAt: now.subtract(const Duration(days: 1)),
        read: true,
        linkPath: '/repairs/req-002',
      ),
      AppNotification(
        id: 'n4',
        userId: 'owner-001',
        type: NotificationType.invoice,
        title: '請求書が発行されました',
        body: '玄関ドア建付け修理 ¥8,500 の請求書をご確認ください。',
        createdAt: now.subtract(const Duration(days: 12)),
        read: true,
        linkPath: '/invoices',
      ),
      AppNotification(
        id: 'n5',
        userId: 'owner-001',
        type: NotificationType.system,
        title: '定期点検の予定',
        body: '来月中旬にパークサイド渋谷の年次点検を予定しています。',
        createdAt: now.subtract(const Duration(days: 3)),
        read: true,
      ),
    ];
  }

  static List<Contract> contracts() {
    final now = DateTime.now();
    return [
      Contract(
        id: 'c1',
        ownerId: 'owner-001',
        propertyId: 'prop-001',
        managementCompany: '株式会社サクラ管理',
        startDate: DateTime(now.year - 2, 4, 1),
        endDate: DateTime(now.year + 1, 3, 31),
        monthlyFee: 4400,
        status: ContractStatus.active,
        services: const ['集金代行', '原状回復対応', '24時間トラブル対応', '修理手配'],
      ),
      Contract(
        id: 'c2',
        ownerId: 'owner-001',
        propertyId: 'prop-002',
        managementCompany: '株式会社サクラ管理',
        startDate: DateTime(now.year - 4, 4, 1),
        endDate: DateTime(now.year, 6, 30),
        monthlyFee: 38000,
        status: ContractStatus.expiring,
        services: const ['集金代行', '空室対応', '清掃管理', '点検管理', '修理手配'],
      ),
      Contract(
        id: 'c3',
        ownerId: 'owner-001',
        propertyId: 'prop-003',
        managementCompany: '株式会社サクラ管理',
        startDate: DateTime(now.year - 1, 9, 1),
        endDate: DateTime(now.year + 2, 8, 31),
        monthlyFee: 5500,
        status: ContractStatus.active,
        services: const ['集金代行', '原状回復対応', '修理手配'],
      ),
    ];
  }

  static List<Invoice> invoices() {
    final now = DateTime.now();
    return [
      Invoice(
        id: 'i1',
        ownerId: 'owner-001',
        repairRequestId: 'req-005',
        propertyId: 'prop-002',
        title: '給湯器交換工事',
        amount: 42000,
        issuedAt: now.subtract(const Duration(days: 28)),
        dueAt: now.add(const Duration(days: 2)),
        status: InvoiceStatus.unpaid,
      ),
      Invoice(
        id: 'i2',
        ownerId: 'owner-001',
        repairRequestId: 'req-004',
        propertyId: 'prop-003',
        title: '玄関ドア調整',
        amount: 8500,
        issuedAt: now.subtract(const Duration(days: 12)),
        dueAt: now.add(const Duration(days: 18)),
        status: InvoiceStatus.unpaid,
      ),
      Invoice(
        id: 'i3',
        ownerId: 'owner-001',
        propertyId: 'prop-001',
        title: '今月分管理委託料',
        amount: 4400,
        issuedAt: DateTime(now.year, now.month, 1),
        dueAt: DateTime(now.year, now.month, 28),
        status: InvoiceStatus.paid,
      ),
      Invoice(
        id: 'i4',
        ownerId: 'owner-001',
        propertyId: 'prop-002',
        title: '前月分管理委託料',
        amount: 38000,
        issuedAt: DateTime(now.year, now.month - 1, 1),
        dueAt: DateTime(now.year, now.month - 1, 28),
        status: InvoiceStatus.paid,
      ),
    ];
  }

  static List<Inspection> inspections() {
    final now = DateTime.now();
    return [
      Inspection(
        id: 'in1',
        propertyId: 'prop-002',
        inspectedAt: now.subtract(const Duration(days: 60)),
        inspector: '一級建築士 中村',
        summary: '半期定期点検を実施。共用部および設備の機能確認を行いました。',
        result: InspectionResult.attention,
        findings: const [
          '外壁タイルの一部に浮きの兆候 (要経過観察)',
          '屋上防水層に小さな亀裂を確認',
          '消火器2本を更新済み',
        ],
      ),
      Inspection(
        id: 'in2',
        propertyId: 'prop-001',
        inspectedAt: now.subtract(const Duration(days: 90)),
        inspector: '管理会社 田中',
        summary: '入居前点検を実施しました。',
        result: InspectionResult.good,
        findings: const ['全項目問題なし'],
      ),
      Inspection(
        id: 'in3',
        propertyId: 'prop-003',
        inspectedAt: now.subtract(const Duration(days: 200)),
        inspector: '管理会社 田中',
        summary: '入居前点検を実施しました。',
        result: InspectionResult.good,
        findings: const ['全項目問題なし', 'ハウスクリーニング実施済み'],
      ),
      Inspection(
        id: 'in4',
        propertyId: 'prop-002',
        inspectedAt: now.subtract(const Duration(days: 240)),
        inspector: '一級建築士 中村',
        summary: '前回半期定期点検。',
        result: InspectionResult.action,
        findings: const [
          '給湯器の経年劣化 → 後日交換 (req-005 で対応)',
          '駐輪場の照明1基交換',
        ],
      ),
    ];
  }
}
