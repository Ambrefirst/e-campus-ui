import 'package:flutter/material.dart';
import 'models.dart';

class CampusNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final bool isRead;

  CampusNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    this.isRead = false,
  });
}

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false; // Auth state
  UserRole _currentRole = UserRole.student;
  String _currentScreen = 'home'; // 'home', 'courses', 'course-detail', 'calendar', 'community', 'profile'

  bool _isDarkMode = false;
  bool _isAppBarVisible = true; // Top app bar visibility for scroll hiding

  Course? _activeCourse;
  String? _activeConversationId;

  String _communityFilter = 'all'; // 'all', 'class', 'campus'
  String _communityPanel = 'posts'; // 'posts', 'messages'
  String _messageView = 'inbox'; // 'inbox', 'requests'
  String _courseView = 'resources'; // 'overview', 'resources', 'assignments', 'grades', 'discussion'
  int _coursePeriod = 2;

  // Calendar State
  int _weekOffset = 0; // 0: 11-17 Jan 2027
  int? _selectedDayIndex; // null for all, 0..6 for Mon..Sun
  bool _isMonthCalendarExpanded = false; // Expanded month grid
  String _calendarView = 'week'; // 'week', 'agenda'
  String _calendarFilter = 'all'; // 'all', 'class', 'deadline', 'exam', 'campus'

  // Profile photo state
  String? _customProfilePhoto; // Preset or image URL/path

  // Social interactions state
  final Set<String> _likedPostIds = {};
  final Set<String> _savedPostIds = {};
  final Set<String> _hiddenPostIds = {};

  // Profile fields
  String _bio = 'En licence d’informatique, j’aime créer des outils utiles et découvrir le design produit. Partante pour échanger sur les projets étudiants et les idées web; je développe aussi Campus Buddy, un mini-site de révision.';
  List<Map<String, String>> _extraInfo = [
    {'name': 'Centres d’intérêt', 'detail': 'Club robotique, photographie'}
  ];
  List<Map<String, String>> _links = [
    {'name': 'Campus Buddy', 'address': 'https://campus-buddy.example'}
  ];

  // Photo change request state
  bool _isPhotoPendingValidation = false;
  String? _pendingPhotoInitials;

  bool get isLoggedIn => _isLoggedIn;
  bool get isDarkMode => _isDarkMode;
  bool get isPhotoPendingValidation => _isPhotoPendingValidation;
  String? get pendingPhotoInitials => _pendingPhotoInitials;
  bool get isAppBarVisible => _isAppBarVisible;
  bool get isMonthCalendarExpanded => _isMonthCalendarExpanded;
  String? get customProfilePhoto => _customProfilePhoto;

  Set<String> get likedPostIds => _likedPostIds;
  Set<String> get savedPostIds => _savedPostIds;
  Set<String> get hiddenPostIds => _hiddenPostIds;

  // Notifications
  final List<CampusNotification> notifications = [
    CampusNotification(
      id: 'n1',
      title: 'Nouvelle note publiée',
      message: 'Votre note pour le Projet d’Informatique (15,0/20) est disponible.',
      time: 'Il y a 30 min',
      icon: Icons.grade_rounded,
    ),
    CampusNotification(
      id: 'n2',
      title: 'Rappel d’échéance',
      message: 'Le projet de base de données (Groupe G1) est à rendre dans 2 jours.',
      time: 'Il y a 2 h',
      icon: Icons.event_note_rounded,
    ),
    CampusNotification(
      id: 'n3',
      title: 'Nouveau support de cours',
      message: 'Mme Diallo a ajouté le support de la Séance 08 en Informatique.',
      time: 'Hier',
      icon: Icons.picture_as_pdf_rounded,
    ),
  ];

  // Getters
  UserRole get currentRole => _currentRole;
  String get currentScreen => _currentScreen;
  Course? get activeCourse => _activeCourse;
  String? get activeConversationId => _activeConversationId;
  String get communityFilter => _communityFilter;
  String get communityPanel => _communityPanel;
  String get messageView => _messageView;
  String get courseView => _courseView;
  int get coursePeriod => _coursePeriod;

  int get weekOffset => _weekOffset;
  int? get selectedDayIndex => _selectedDayIndex;
  String get calendarView => _calendarView;
  String get calendarFilter => _calendarFilter;

  String get bio => _bio;
  List<Map<String, String>> get extraInfo => _extraInfo;
  List<Map<String, String>> get links => _links;

  // Role info
  String get initials => _currentRole == UserRole.student ? 'AM' : 'SD';
  String get name => _currentRole == UserRole.student ? 'Amina Mba' : 'Samira Diallo';
  String get roleLabel => _currentRole == UserRole.student ? 'Étudiante · Licence 2' : 'Enseignante · Informatique';
  String get email => _currentRole == UserRole.student ? 'amina.mba@ecampus.example' : 'samira.diallo@ecampus.example';
  String get greetingTitle => _currentRole == UserRole.student ? 'Bonjour, Amina.' : 'Bonjour, Samira.';
  String get greetingSubtitle => _currentRole == UserRole.student
      ? 'Retrouvez les nouveautés de vos cours et vos prochaines échéances.'
      : 'Suivez vos classes et préparez les prochaines échéances.';

  // Data lists
  final List<Course> courses = [
    Course(
      id: 'info',
      code: 'INFO-204',
      title: 'Informatique',
      coefficient: 3,
      teacherName: 'Samira Diallo',
      group: 'Groupe G1',
      shortcutLetter: 'I',
      currentTopic: 'Normalisation et clés',
      currentSummary: 'Notions vues, exemples SQL et exercices de révision.',
      previousTopic: 'Requêtes jointes',
      previousSummary: 'Jointures internes, externes et cas pratiques.',
      newResourcesCount: 2,
      statusSummary: 'Samira Diallo · 2 nouveautés · projet à finaliser le 13 janvier',
    ),
    Course(
      id: 'math',
      code: 'MATH-102',
      title: 'Mathématiques',
      coefficient: 4,
      teacherName: 'Marc Nguema',
      group: 'Groupe G1',
      shortcutLetter: 'M',
      currentTopic: 'Fonctions et dérivées',
      currentSummary: 'Variations, dérivées et méthodes de résolution.',
      previousTopic: 'Suites numériques',
      previousSummary: 'Convergence et exercices d’application.',
      newResourcesCount: 1,
      statusSummary: 'Marc Nguema · exercice et support de cours',
    ),
    Course(
      id: 'droit',
      code: 'DROIT-110',
      title: 'Droit',
      coefficient: 2,
      teacherName: 'Chantal Essono',
      group: 'Groupe G1',
      shortcutLetter: 'D',
      currentTopic: 'Contrats et obligations',
      currentSummary: 'Notions clés et cas pratiques de la période.',
      previousTopic: 'Responsabilité civile',
      previousSummary: 'Principes et exemples vus en séance.',
      newResourcesCount: 0,
      statusSummary: 'Chantal Essono · aucun nouveau document',
    ),
    Course(
      id: 'eco',
      code: 'ECO-206',
      title: 'Économie',
      coefficient: 3,
      teacherName: 'Pauline Mba',
      group: 'Groupe G1',
      shortcutLetter: 'É',
      currentTopic: 'Offre, demande et marché',
      currentSummary: 'Équilibre du marché et exercices d’application.',
      previousTopic: 'Introduction à la microéconomie',
      previousSummary: 'Les principaux agents et leurs décisions.',
      newResourcesCount: 1,
      statusSummary: 'Pauline Mba · 1 annonce de la classe',
    ),
  ];

  final List<SocialPost> posts = [
    SocialPost(
      id: '1',
      authorInitials: 'YN',
      authorName: 'Yanis N. · L2',
      authorMeta: 'Il y a 12 min · étudiants du campus',
      scopeTag: 'Communauté',
      copy: 'Quelqu’un sait si la bibliothèque reste ouverte plus tard cette semaine ? J’aimerais bien avancer le projet avec quelques personnes. 🙂',
      topic: 'Vie du campus',
      replyCount: 4,
      feedScope: 'campus',
    ),
    SocialPost(
      id: '2',
      authorInitials: 'LE',
      authorName: 'Léa E. · L1',
      authorMeta: 'Il y a 1 h · étudiants du campus',
      scopeTag: 'Communauté',
      copy: 'Journée d’intégration aujourd’hui ! J’aime bien ce petit coin près de la bibliothèque — parfait pour souffler entre deux cours. 🌿',
      topic: 'Vie du campus',
      replyCount: 2,
      hasMedia: true,
      mediaCaption: 'Journée d’intégration · le coin préféré de Léa près de la bibliothèque.',
      feedScope: 'campus',
    ),
    SocialPost(
      id: '3',
      authorInitials: 'G1',
      authorName: 'Groupe G1 · Informatique',
      authorMeta: 'Il y a 2 h · réservé à la classe',
      scopeTag: 'Ma classe',
      copy: 'On se retrouve jeudi après le cours pour réviser les jointures. J’ai réservé une table à la bibliothèque.',
      topic: 'Entraide',
      replyCount: 3,
      feedScope: 'class',
    ),
  ];

  final List<Conversation> conversations = [
    Conversation(
      id: 'samira',
      avatar: 'SD',
      title: 'Samira Diallo',
      subtitle: 'Informatique · Pense à vérifier les consignes du projet.',
      time: '10:42',
      unread: true,
      messages: [
        ChatMessage(text: 'Bonjour Amina, avez-vous pu avancer sur la partie modélisation ?', time: '10:15', isMine: false, senderName: 'Samira Diallo'),
        ChatMessage(text: 'Oui madame, nous avons validé les tables principales avec le groupe.', time: '10:30', isMine: true),
        ChatMessage(text: 'Parfait ! Pense à vérifier les consignes du projet pour le rendu.', time: '10:42', isMine: false, senderName: 'Samira Diallo'),
      ],
    ),
    Conversation(
      id: 'g1',
      avatar: 'G1',
      title: 'Classe G1 · Informatique',
      subtitle: 'Yanis : J’ai ajouté un exemple de schéma.',
      time: 'Hier',
      unread: false,
      messages: [
        ChatMessage(text: 'Salut tout le monde, qui vient bosser à la BU jeudi ?', time: 'Hier 14:00', isMine: false, senderName: 'Yanis N.'),
        ChatMessage(text: 'J’ y serai vers 10h !', time: 'Hier 14:10', isMine: true),
        ChatMessage(text: 'J’ai ajouté un exemple de schéma dans les partages.', time: 'Hier 16:30', isMine: false, senderName: 'Yanis N.'),
      ],
    ),
    Conversation(
      id: 'marc',
      avatar: 'MN',
      title: 'Marc Nguema',
      subtitle: 'Mathématiques · Le corrigé est disponible dans le cours.',
      time: 'Lun.',
      unread: false,
      messages: [
        ChatMessage(text: 'Le corrigé de la série sur les dérivées est disponible dans le cours.', time: 'Lun. 09:00', isMine: false, senderName: 'Marc Nguema'),
        ChatMessage(text: 'Merci monsieur.', time: 'Lun. 09:30', isMine: true),
      ],
    ),
  ];

  final List<FriendRequestItem> friendRequests = [
    FriendRequestItem(
      id: 'req1',
      authorInitials: 'YN',
      authorName: 'Yanis N. · L2',
      authorMeta: 'Groupe B3 · autre classe',
      kind: 'Demande d’ami',
      copy: '« Salut Amina, j’ai vu ton post sur la bibliothèque. Ça te dirait qu’on échange des conseils de révision ? »',
    ),
    FriendRequestItem(
      id: 'req2',
      authorInitials: 'LD',
      authorName: 'Léa D. · L1',
      authorMeta: 'Groupe A2 · autre classe',
      kind: 'Demande de message',
      copy: '« Bonjour ! Je cherche des étudiants intéressés par le club photo du campus. »',
    ),
  ];

  final List<AgendaEventItem> agendaEvents = [
    AgendaEventItem(day: '13', month: 'janv.', time: '10:00', title: 'Projet base de données', subtitle: 'Groupe G1 · à rendre le mercredi', category: 'deadline', isGold: true),
    AgendaEventItem(day: '14', month: 'janv.', time: '14:00', title: 'Cours d’Informatique', subtitle: 'Salle B204 · Normalisation', category: 'class'),
    AgendaEventItem(day: '21', month: 'janv.', time: '09:00', title: 'Exercices SQL · série 2', subtitle: 'À faire à la maison · rappel activé', category: 'deadline'),
    AgendaEventItem(day: '25', month: 'janv.', time: '11:00', title: 'Évaluation de Mathématiques', subtitle: 'Amphi A · Examen surveillé', category: 'exam'),
  ];

  final Map<String, List<LessonResource>> dynamicResources = {};

  void setCustomProfilePhoto(String photoPathOrPreset) {
    _customProfilePhoto = photoPathOrPreset;
    _isPhotoPendingValidation = false;
    notifyListeners();
  }

  void toggleMonthCalendarExpanded() {
    _isMonthCalendarExpanded = !_isMonthCalendarExpanded;
    notifyListeners();
  }

  // Social actions
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleLikePost(String postId) {
    if (_likedPostIds.contains(postId)) {
      _likedPostIds.remove(postId);
    } else {
      _likedPostIds.add(postId);
    }
    notifyListeners();
  }

  void toggleSavePost(String postId) {
    if (_savedPostIds.contains(postId)) {
      _savedPostIds.remove(postId);
    } else {
      _savedPostIds.add(postId);
    }
    notifyListeners();
  }

  void hidePost(String postId) {
    _hiddenPostIds.add(postId);
    notifyListeners();
  }

  // Auth & Role Detection
  void login(String inputEmail) {
    _isLoggedIn = true;
    if (inputEmail.toLowerCase().contains('diallo') || inputEmail.toLowerCase().contains('teacher') || inputEmail.toLowerCase().contains('prof')) {
      _currentRole = UserRole.teacher;
    } else {
      _currentRole = UserRole.student;
    }
    _currentScreen = 'home';
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _currentScreen = 'home';
    notifyListeners();
  }

  void setAppBarVisibility(bool visible) {
    if (_isAppBarVisible != visible) {
      _isAppBarVisible = visible;
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await Future.delayed(const Duration(milliseconds: 600));
    notifyListeners();
  }

  void submitPhotoRequest(String avatarPresetInitials) {
    _isPhotoPendingValidation = true;
    _pendingPhotoInitials = avatarPresetInitials;
    notifyListeners();
  }

  void setRole(UserRole role) {
    _currentRole = role;
    notifyListeners();
  }

  void setScreen(String screen) {
    if (screen == 'courses') {
      _activeCourse = null;
    }
    _currentScreen = screen;
    notifyListeners();
  }

  bool handleBackPress() {
    if (_currentScreen == 'course-detail') {
      _currentScreen = 'courses';
      _activeCourse = null;
      notifyListeners();
      return true;
    }
    if (_currentScreen == 'community' && _activeConversationId != null && _activeConversationId!.isNotEmpty) {
      _activeConversationId = null;
      notifyListeners();
      return true;
    }
    if (_currentScreen != 'home') {
      _currentScreen = 'home';
      notifyListeners();
      return true;
    }
    return false;
  }

  void openCourse(Course course, {String targetView = 'resources'}) {
    _activeCourse = course;
    _courseView = targetView;
    _currentScreen = 'course-detail';
    notifyListeners();
  }

  void openConversation(String convId) {
    _activeConversationId = convId;
    final conv = conversations.firstWhere((c) => c.id == convId, orElse: () => conversations.first);
    conv.unread = false;
    notifyListeners();
  }

  void acceptFriendRequest(FriendRequestItem req) {
    friendRequests.removeWhere((r) => r.id == req.id);
    conversations.insert(0, Conversation(
      id: req.id,
      avatar: req.authorInitials,
      title: req.authorName,
      subtitle: 'Demande acceptée · Vous pouvez échanger.',
      time: 'À l’instant',
      unread: false,
      messages: [
        ChatMessage(text: req.copy, time: 'Hier', isMine: false, senderName: req.authorName),
        ChatMessage(text: 'Bonjour ! J’ai accepté ta demande.', time: 'À l’instant', isMine: true),
      ],
    ));
    notifyListeners();
  }

  void ignoreFriendRequest(FriendRequestItem req) {
    friendRequests.removeWhere((r) => r.id == req.id);
    notifyListeners();
  }

  void setCommunityFilter(String filter) {
    _communityFilter = filter;
    notifyListeners();
  }

  void setCommunityPanel(String panel) {
    _communityPanel = panel;
    notifyListeners();
  }

  void setMessageView(String view) {
    _messageView = view;
    notifyListeners();
  }

  void setCourseView(String view) {
    _courseView = view;
    notifyListeners();
  }

  void setCoursePeriod(int period) {
    _coursePeriod = period;
    notifyListeners();
  }

  void changeWeek(int delta) {
    _weekOffset += delta;
    notifyListeners();
  }

  void selectCalendarDay(int? dayIndex) {
    if (_selectedDayIndex == dayIndex) {
      _selectedDayIndex = null;
    } else {
      _selectedDayIndex = dayIndex;
    }
    notifyListeners();
  }

  void setCalendarView(String view) {
    _calendarView = view;
    notifyListeners();
  }

  void setCalendarFilter(String filter) {
    _calendarFilter = filter;
    notifyListeners();
  }

  void addPost(String copy, String scope) {
    posts.insert(0, SocialPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authorInitials: initials,
      authorName: name,
      authorMeta: 'À l’instant · ${_currentRole == UserRole.student ? 'étudiants du campus' : 'enseignante'}',
      scopeTag: scope == 'campus' ? 'Communauté' : 'Ma classe',
      copy: copy,
      topic: 'Actualité',
      replyCount: 0,
      feedScope: scope,
    ));
    notifyListeners();
  }

  void updateProfile(String newBio, List<Map<String, String>> newExtras, List<Map<String, String>> newLinks) {
    _bio = newBio;
    _extraInfo = List.from(newExtras);
    _links = List.from(newLinks);
    notifyListeners();
  }

  void addAgendaEvent(String title, String subtitle, String category, String day, String time) {
    agendaEvents.insert(0, AgendaEventItem(
      day: day,
      month: 'janv.',
      time: time,
      title: title,
      subtitle: subtitle,
      category: category,
      isGold: category == 'deadline',
    ));
    notifyListeners();
  }

  void addLessonResource(String courseId, String resourceTitle, String type) {
    final list = dynamicResources[courseId] ?? [];
    list.add(LessonResource(
      title: resourceTitle,
      type: type,
      size: '1.5 Mo',
      addedBy: name,
    ));
    dynamicResources[courseId] = list;
    notifyListeners();
  }

  void sendThreadMessage(String convId, String text) {
    final convIndex = conversations.indexWhere((c) => c.id == convId);
    if (convIndex != -1) {
      final conv = conversations[convIndex];
      conv.messages.add(ChatMessage(text: text, time: 'À l’instant', isMine: true));
      conversations.removeAt(convIndex);
      conversations.insert(0, conv);
    }
    notifyListeners();
  }
}
