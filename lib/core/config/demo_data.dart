import '../config/app_config.dart';

/// Centralized mock data used when [AppConfig.isDemo] is true.
///
/// Every repository routes through these payloads in demo mode, so the
/// provider → UI pipeline is exercised exactly as it is against the live
/// gateway. Flip [AppConfig.isDemo] to false and the same providers hit the
/// real `/api/v1/*` endpoints with no UI changes.
class DemoData {
  DemoData._();

  static final DateTime _now = DateTime.now();
  static String _iso(Duration ago) => _now.subtract(ago).toIso8601String();

  // ─── Requests ────────────────────────────────────────────────────────
  static List<Map<String, dynamic>> requests() => [
        {
          'id': 'demo-req-1',
          'customerId': AppConfig.mockUserId,
          'ambassadorId': 'demo-amb-1',
          'title': 'خرید و ارسال دارو از داروخانه',
          'description': 'لطفاً داروهای نسخه پیوست را از داروخانه مرکزی تهیه کنید.',
          'category': 'shopping',
          'status': 'in_progress',
          'budgetMin': 120000,
          'finalPrice': 150000,
          'originLat': 37.5527,
          'originLng': 45.0759,
          'originAddress': 'ارومیه، خیابان امام، نبش کوچه ۳',
          'city': 'Urmia',
          'expiresAt': _iso(const Duration(hours: -2)),
          'createdAt': _iso(const Duration(hours: 3)),
          'updatedAt': _iso(const Duration(hours: 1)),
          'customerName': AppConfig.mockUserName,
          'customerPhone': '09141234567',
          'ambassadorName': 'رضا محمدی',
          'ambassadorPhone': '09151112233',
          'ambassadorRating': 4.8,
          'hasRated': false,
        },
        {
          'id': 'demo-req-2',
          'customerId': AppConfig.mockUserId,
          'title': 'انجام کارهای اداری بانک',
          'description': 'مراجعه به بانک و واریز فیش و دریافت رسید.',
          'category': 'office',
          'status': 'bidding',
          'budgetMin': 80000,
          'originLat': 37.5510,
          'originLng': 45.0700,
          'originAddress': 'ارومیه، بلوار شهید بهشتی',
          'city': 'Urmia',
          'expiresAt': _iso(const Duration(hours: -1)),
          'createdAt': _iso(const Duration(hours: 6)),
          'updatedAt': _iso(const Duration(hours: 6)),
          'customerName': AppConfig.mockUserName,
        },
        {
          'id': 'demo-req-3',
          'customerId': AppConfig.mockUserId,
          'ambassadorId': 'demo-amb-2',
          'title': 'حمل بسته به دفتر پستی',
          'description': 'تحویل یک بسته کوچک به نزدیک‌ترین دفتر پستی.',
          'category': 'delivery',
          'status': 'completed',
          'budgetMin': 60000,
          'finalPrice': 70000,
          'originLat': 37.5490,
          'originLng': 45.0820,
          'originAddress': 'ارومیه، خیابان کاشانی',
          'city': 'Urmia',
          'expiresAt': _iso(const Duration(days: 2)),
          'createdAt': _iso(const Duration(days: 2, hours: 1)),
          'updatedAt': _iso(const Duration(days: 2)),
          'customerName': AppConfig.mockUserName,
          'customerPhone': '09141234567',
          'ambassadorName': 'علی رضایی',
          'ambassadorPhone': '09152223344',
          'ambassadorRating': 4.6,
          'hasRated': false,
        },
        {
          'id': 'demo-req-4',
          'customerId': AppConfig.mockUserId,
          'title': 'تعمیر شیر آب آشپزخانه',
          'description': 'شیر آب چکه می‌کند و نیاز به تعمیر دارد.',
          'category': 'repair',
          'status': 'cancelled',
          'budgetMin': 200000,
          'originLat': 37.5530,
          'originLng': 45.0760,
          'originAddress': 'ارومیه، خیابان دانشکده',
          'city': 'Urmia',
          'expiresAt': _iso(const Duration(days: 3)),
          'createdAt': _iso(const Duration(days: 3, hours: 2)),
          'updatedAt': _iso(const Duration(days: 3)),
          'customerName': AppConfig.mockUserName,
        },
      ];

  static Map<String, dynamic> request(String id) => requests().firstWhere(
        (r) => r['id'] == id,
        orElse: () => requests().first,
      );

  // ─── Bids ────────────────────────────────────────────────────────────
  static List<Map<String, dynamic>> bids(String requestId) => [
        {
          'id': 'demo-bid-1',
          'requestId': requestId,
          'ambassadorId': 'demo-amb-1',
          'ambassadorName': 'رضا محمدی',
          'price': 150000,
          'message': 'سلام، نزدیک شما هستم و سریع انجام می‌دهم.',
          'etaMinutes': 25,
          'status': 'pending',
          'rating': 4.8,
          'totalJobs': 124,
          'createdAt': _iso(const Duration(minutes: 30)),
        },
        {
          'id': 'demo-bid-2',
          'requestId': requestId,
          'ambassadorId': 'demo-amb-2',
          'ambassadorName': 'علی رضایی',
          'price': 135000,
          'message': 'قابلی ندارد، در خدمتم.',
          'etaMinutes': 40,
          'status': 'pending',
          'rating': 4.6,
          'totalJobs': 89,
          'createdAt': _iso(const Duration(minutes: 22)),
        },
        {
          'id': 'demo-bid-3',
          'requestId': requestId,
          'ambassadorId': 'demo-amb-3',
          'ambassadorName': 'سارا حسینی',
          'price': 160000,
          'message': 'با کیفیت و با ضمانت انجام می‌شود.',
          'etaMinutes': 20,
          'status': 'pending',
          'rating': 4.9,
          'totalJobs': 210,
          'createdAt': _iso(const Duration(minutes: 15)),
        },
      ];

  static Map<String, dynamic> bid(String id) => bids('demo-req-2').firstWhere(
        (b) => b['id'] == id,
        orElse: () => bids('demo-req-2').first,
      );

  // ─── Chats ───────────────────────────────────────────────────────────
  static List<Map<String, dynamic>> chats() => [
        {
          'id': 'demo-chat-1',
          'otherUserId': 'demo-amb-1',
          'otherUserName': 'رضا محمدی',
          'lastMessage': 'سلام، در مسیر هستم',
          'lastMessageAt': _iso(const Duration(minutes: 5)),
          'unreadCount': 2,
        },
        {
          'id': 'demo-chat-2',
          'otherUserId': 'demo-amb-2',
          'otherUserName': 'علی رضایی',
          'lastMessage': 'باشه، ممنون',
          'lastMessageAt': _iso(const Duration(hours: 20)),
          'unreadCount': 0,
        },
        {
          'id': 'demo-chat-3',
          'otherUserId': 'demo-amb-3',
          'otherUserName': 'سارا حسینی',
          'lastMessage': 'چقدر طول می‌کشه؟',
          'lastMessageAt': _iso(const Duration(hours: 22)),
          'unreadCount': 0,
        },
      ];

  static List<Map<String, dynamic>> messages(String chatId) => [
        {
          'id': 'demo-msg-1',
          'chatId': chatId,
          'senderId': 'demo-amb-1',
          'content': 'سلام، درخواست شما را دیدم.',
          'type': 'text',
          'createdAt': _iso(const Duration(minutes: 30)),
        },
        {
          'id': 'demo-msg-2',
          'chatId': chatId,
          'senderId': AppConfig.mockUserId,
          'content': 'سلام، ممنون. کی می‌رسید؟',
          'type': 'text',
          'createdAt': _iso(const Duration(minutes: 24)),
          'currentUserId': AppConfig.mockUserId,
        },
        {
          'id': 'demo-msg-3',
          'chatId': chatId,
          'senderId': 'demo-amb-1',
          'content': 'حدود ۲۰ دقیقه دیگه.',
          'type': 'text',
          'createdAt': _iso(const Duration(minutes: 18)),
        },
        {
          'id': 'demo-msg-4',
          'chatId': chatId,
          'senderId': 'demo-amb-1',
          'content': 'در مسیر هستم 🚗',
          'type': 'text',
          'createdAt': _iso(const Duration(minutes: 5)),
        },
      ];

  // ─── Wallet & transactions ─────────────────────────────────────────────
  static Map<String, dynamic> wallet() => {
        'id': 'demo-wallet-1',
        'balance': 2500000,
        'lockedBalance': 150000,
      };

  static List<Map<String, dynamic>> transactions() => [
        {
          'id': 'demo-txn-1',
          'walletId': 'demo-wallet-1',
          'type': 'deposit',
          'amount': 500000,
          'status': 'completed',
          'description': 'شارژ کیف پول',
          'createdAt': _iso(const Duration(days: 1)),
        },
        {
          'id': 'demo-txn-2',
          'walletId': 'demo-wallet-1',
          'type': 'escrow_hold',
          'amount': 150000,
          'status': 'completed',
          'description': 'مسدودسازی برای درخواست خرید دارو',
          'createdAt': _iso(const Duration(hours: 3)),
        },
        {
          'id': 'demo-txn-3',
          'walletId': 'demo-wallet-1',
          'type': 'escrow_release',
          'amount': 70000,
          'status': 'completed',
          'description': 'آزادسازی امانت حمل بسته',
          'createdAt': _iso(const Duration(days: 2)),
        },
        {
          'id': 'demo-txn-4',
          'walletId': 'demo-wallet-1',
          'type': 'withdraw',
          'amount': 300000,
          'status': 'completed',
          'description': 'برداشت به حساب بانکی',
          'createdAt': _iso(const Duration(days: 4)),
        },
      ];

  // ─── Profile ───────────────────────────────────────────────────────────
  static Map<String, dynamic> profile() => {
        'id': AppConfig.mockUserId,
        'phone': AppConfig.mockPhone,
        'name': AppConfig.mockUserName,
        'isAmbassadorApproved': true,
        'rating': 4.8,
        'totalJobs': 12,
        'totalRequests': 25,
        'createdAt': _iso(const Duration(days: 90)),
      };

  // ─── Notifications ──────────────────────────────────────────────────────
  static List<Map<String, dynamic>> notifications() => [
        {
          'id': 'demo-notif-1',
          'type': 'bid',
          'title': 'پیشنهاد جدید',
          'body': 'رضا محمدی برای درخواست شما پیشنهاد ثبت کرد.',
          'data': {'requestId': 'demo-req-2'},
          'readAt': null,
          'createdAt': _iso(const Duration(minutes: 30)),
        },
        {
          'id': 'demo-notif-2',
          'type': 'payment',
          'title': 'پرداخت امانی انجام شد',
          'body': 'مبلغ ۱۵۰٬۰۰۰ تومان به صورت امانی مسدود شد.',
          'data': {'requestId': 'demo-req-1'},
          'readAt': _iso(const Duration(hours: 2)),
          'createdAt': _iso(const Duration(hours: 3)),
        },
      ];
}
