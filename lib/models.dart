enum UserRole { student, teacher }

class Course {
  final String id;
  final String code;
  final String title;
  final int coefficient;
  final String teacherName;
  final String group;
  final String shortcutLetter;
  final String currentTopic;
  final String currentSummary;
  final String previousTopic;
  final String previousSummary;
  final int newResourcesCount;
  final String statusSummary;

  Course({
    required this.id,
    required this.code,
    required this.title,
    required this.coefficient,
    required this.teacherName,
    required this.group,
    required this.shortcutLetter,
    required this.currentTopic,
    required this.currentSummary,
    required this.previousTopic,
    required this.previousSummary,
    required this.newResourcesCount,
    required this.statusSummary,
  });
}

class LessonResource {
  final String title;
  final String type;
  final String size;
  final String addedBy;

  LessonResource({
    required this.title,
    required this.type,
    required this.size,
    required this.addedBy,
  });
}

class LessonItem {
  final String title;
  final String topic;
  final String summary;
  final String dateStr;
  final int period;
  final List<LessonResource> resources;

  LessonItem({
    required this.title,
    required this.topic,
    required this.summary,
    required this.dateStr,
    required this.period,
    required this.resources,
  });
}

class SocialPost {
  final String id;
  final String authorInitials;
  final String authorName;
  final String authorMeta;
  final String scopeTag;
  final String copy;
  final String topic;
  final int replyCount;
  final bool hasMedia;
  final String? mediaCaption;
  final String feedScope; // 'campus' or 'class'

  SocialPost({
    required this.id,
    required this.authorInitials,
    required this.authorName,
    required this.authorMeta,
    required this.scopeTag,
    required this.copy,
    required this.topic,
    required this.replyCount,
    this.hasMedia = false,
    this.mediaCaption,
    required this.feedScope,
  });
}

class ChatMessage {
  final String text;
  final String time;
  final bool isMine;
  final String? senderName;

  ChatMessage({
    required this.text,
    required this.time,
    required this.isMine,
    this.senderName,
  });
}

class Conversation {
  final String id;
  final String avatar;
  final String title;
  final String subtitle;
  final String time;
  bool unread;
  final List<ChatMessage> messages;

  Conversation({
    required this.id,
    required this.avatar,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.unread,
    required this.messages,
  });
}

class FriendRequestItem {
  final String id;
  final String authorInitials;
  final String authorName;
  final String authorMeta;
  final String kind;
  final String copy;

  FriendRequestItem({
    required this.id,
    required this.authorInitials,
    required this.authorName,
    required this.authorMeta,
    required this.kind,
    required this.copy,
  });
}

class AgendaEventItem {
  final String day;
  final String month;
  final String time;
  final String title;
  final String subtitle;
  final String category; // 'class', 'deadline', 'exam', 'campus'
  final bool isGold;

  AgendaEventItem({
    required this.day,
    required this.month,
    required this.time,
    required this.title,
    required this.subtitle,
    required this.category,
    this.isGold = false,
  });
}
