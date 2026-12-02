class Group {
  final String id;
  final String name;
  final String adminId;
  final String adminName;
  final Map<String, String> memberNames; // uid -> display name
  final String recentMessage;
  final String recentMessageSender;
  final int recentMessageTime; // millis since epoch, 0 if none
  final String recentSenderId;
  final Map<String, int> lastRead; // uid -> millis of last time chat was read

  const Group({
    required this.id,
    required this.name,
    required this.adminId,
    required this.adminName,
    required this.memberNames,
    this.recentMessage = '',
    this.recentMessageSender = '',
    this.recentMessageTime = 0,
    this.recentSenderId = '',
    this.lastRead = const {},
  });

  factory Group.fromMap(String id, Map<String, dynamic> data) {
    final names = <String, String>{};
    final raw = data['memberNames'];
    if (raw is Map) {
      raw.forEach((k, v) => names[k.toString()] = v?.toString() ?? '');
    }
    final reads = <String, int>{};
    final rawReads = data['lastRead'];
    if (rawReads is Map) {
      rawReads.forEach((k, v) {
        if (v is num) reads[k.toString()] = v.toInt();
      });
    }
    return Group(
      id: id,
      name: (data['groupName'] as String?) ?? '',
      adminId: (data['adminId'] as String?) ?? '',
      adminName: (data['adminName'] as String?) ?? '',
      memberNames: names,
      recentMessage: (data['recentMessage'] as String?) ?? '',
      recentMessageSender: (data['recentMessageSender'] as String?) ?? '',
      recentMessageTime: (data['recentMessageTime'] as num?)?.toInt() ?? 0,
      recentSenderId: (data['recentSenderId'] as String?) ?? '',
      lastRead: reads,
    );
  }

  int get memberCount => memberNames.length;

  bool hasMember(String uid) => memberNames.containsKey(uid);

  bool isAdmin(String uid) => adminId == uid;

  /// True when the latest message was sent by someone else after [uid] last
  /// opened the chat.
  bool isUnreadFor(String uid) =>
      recentMessageTime > 0 &&
      recentSenderId != uid &&
      recentMessageTime > (lastRead[uid] ?? 0);

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final int time;
  final bool edited;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.time,
    this.edited = false,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) =>
      ChatMessage(
        id: id,
        text: (data['message'] as String?) ?? '',
        senderId: (data['senderId'] as String?) ?? '',
        senderName: (data['senderName'] as String?) ?? '',
        time: (data['time'] as num?)?.toInt() ?? 0,
        edited: data['edited'] == true,
      );

  bool isMine(String uid) => senderId == uid;
}

String formatTime(int millis) {
  if (millis <= 0) return '';
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
