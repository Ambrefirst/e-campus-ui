import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../models.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'courses_screen.dart';
import 'course_detail_screen.dart';
import 'calendar_screen.dart';
import 'community_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    // If not logged in, show the Login/Register Screen
    if (!state.isLoggedIn) {
      return const LoginScreen();
    }

    final isWide = MediaQuery.of(context).size.width >= 850;

    Widget currentScreenWidget;
    switch (state.currentScreen) {
      case 'home':
        currentScreenWidget = const HomeScreen();
        break;
      case 'courses':
        currentScreenWidget = const CoursesScreen();
        break;
      case 'course-detail':
        currentScreenWidget = const CourseDetailScreen();
        break;
      case 'calendar':
        currentScreenWidget = const CalendarScreen();
        break;
      case 'community':
        currentScreenWidget = const CommunityScreen();
        break;
      case 'profile':
        currentScreenWidget = const ProfileScreen();
        break;
      default:
        currentScreenWidget = const HomeScreen();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        state.handleBackPress();
      },
      child: isWide
          ? _buildDesktopShell(context, state, currentScreenWidget)
          : _buildMobileShell(context, state, currentScreenWidget),
    );
  }

  Widget _buildMobileShell(BuildContext context, AppState state, Widget currentScreenWidget) {
    return Scaffold(
      extendBody: true,
      backgroundColor: state.isDarkMode ? const Color(0xFF12161F) : EcampusColors.paper,
      appBar: state.isAppBarVisible
          ? AppBar(
              toolbarHeight: 56,
              backgroundColor: (state.isDarkMode ? const Color(0xFF1E2532) : Colors.white).withValues(alpha: 0.85),
              elevation: 0,
              centerTitle: false,
              titleSpacing: 8,
              title: InkWell(
                onTap: () {
                  state.refreshData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Actualisation des données eCampus...'), duration: Duration(milliseconds: 800)),
                  );
                },
                borderRadius: BorderRadius.circular(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: EcampusColors.wine, width: 1.5),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(5),
                          bottomLeft: Radius.circular(5),
                        ),
                      ),
                      child: const Text('e', style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, color: EcampusColors.wine, fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                    Container(
                      height: 26,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.only(left: 2, right: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: EcampusColors.wine, width: 1.5),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(5),
                          bottomRight: Radius.circular(5),
                        ),
                      ),
                      child: Text('Campus', style: TextStyle(color: state.isDarkMode ? Colors.white : EcampusColors.wineDeep, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              actions: [
                _headerIconButton(Icons.search, 0, () {
                  _showGlobalSearchModal(context, state);
                }),
                const SizedBox(width: 2),
                // Facebook-style Hamburger Menu Hub Icon (Image 4!)
                _headerIconButton(Icons.menu_rounded, 0, () {
                  _showFacebookMenuHubDialog(context, state);
                }),
                const SizedBox(width: 2),
                _headerIconButton(Icons.notifications_none, state.notifications.length, () {
                  _showNotificationsModal(context, state);
                }),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _showUserMenuModal(context, state),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD5C08F), width: 1.5),
                      shape: BoxShape.circle,
                      color: const Color(0xFFF3EADC),
                      boxShadow: [
                        BoxShadow(
                          color: EcampusColors.wine.withValues(alpha: 0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      state.initials,
                      style: TextStyle(color: EcampusColors.wineDeep, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(color: Colors.white.withValues(alpha: 0.6), height: 1),
              ),
            )
          : null,
      body: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 85),
              child: RefreshIndicator(
                onRefresh: () async => state.refreshData(),
                color: EcampusColors.wine,
                child: currentScreenWidget,
              ),
            ),
          ),

          // Floating Glass Bottom Bar
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: BoxDecoration(
                    color: (state.isDarkMode ? const Color(0xFF1E2532) : Colors.white).withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: EcampusColors.wineDeep.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _glassNavItem(context, 'Accueil', 'home', Icons.home_rounded),
                      _glassNavItem(context, 'Cours', 'courses', Icons.menu_book_rounded),
                      _glassNavItem(context, 'Agenda', 'calendar', Icons.calendar_month_rounded),
                      _glassNavItem(context, 'Communauté', 'community', Icons.people_alt_rounded, badge: 3),
                      _glassNavItem(context, 'Profil', 'profile', Icons.person_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopShell(BuildContext context, AppState state, Widget currentScreenWidget) {
    return Scaffold(
      backgroundColor: state.isDarkMode ? const Color(0xFF12161F) : EcampusColors.paper,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1220),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Masthead
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => state.refreshData(),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(color: EcampusColors.wine, width: 1.5),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(6),
                                bottomLeft: Radius.circular(6),
                              ),
                            ),
                            child: const Text('e', style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, color: EcampusColors.wine, fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                          Container(
                            height: 28,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.only(left: 2, right: 9),
                            decoration: BoxDecoration(
                              border: Border.all(color: EcampusColors.wine, width: 1.5),
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(6),
                                bottomRight: Radius.circular(6),
                              ),
                            ),
                            child: Text('Campus', style: TextStyle(color: state.isDarkMode ? Colors.white : EcampusColors.wineDeep, fontWeight: FontWeight.w700, fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            border: Border.all(color: EcampusColors.line),
                            borderRadius: BorderRadius.circular(10),
                            color: EcampusColors.surface,
                          ),
                          child: Row(
                            children: [
                              _roleButton(context, 'Étudiante', UserRole.student, state.currentRole == UserRole.student),
                              _roleButton(context, 'Enseignante', UserRole.teacher, state.currentRole == UserRole.teacher),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Desktop Glass App Frame
                Expanded(
                  child: GlassContainer(
                    borderRadius: 20,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        // App Header
                        Container(
                          height: 66,
                          padding: const EdgeInsets.symmetric(horizontal: 21),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.6))),
                          ),
                          child: Row(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 25,
                                    height: 25,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: EcampusColors.wine, width: 1.5),
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(5),
                                        bottomLeft: Radius.circular(5),
                                      ),
                                    ),
                                    child: const Text('e', style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, color: EcampusColors.wine, fontSize: 14)),
                                  ),
                                  Container(
                                    height: 25,
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.only(left: 2, right: 6),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: EcampusColors.wine, width: 1.5),
                                      borderRadius: const BorderRadius.only(
                                        topRight: Radius.circular(5),
                                        bottomRight: Radius.circular(5),
                                      ),
                                    ),
                                    child: Text('Campus', style: TextStyle(color: EcampusColors.wineDeep, fontWeight: FontWeight.bold, fontSize: 13)),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Center(
                                  child: InkWell(
                                    onTap: () => _showGlobalSearchModal(context, state),
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
                                      constraints: const BoxConstraints(maxWidth: 350),
                                      height: 36,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
                                        borderRadius: BorderRadius.circular(18),
                                        color: Colors.white.withValues(alpha: 0.6),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(Icons.search, size: 16, color: EcampusColors.muted),
                                          SizedBox(width: 8),
                                          Text('Rechercher un cours, un travail à faire…', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  _headerIconButton(Icons.menu_rounded, 0, () {
                                    _showFacebookMenuHubDialog(context, state);
                                  }),
                                  const SizedBox(width: 8),
                                  _headerIconButton(Icons.notifications_none, state.notifications.length, () {
                                    _showNotificationsModal(context, state);
                                  }),
                                  const SizedBox(width: 12),
                                  GestureDetector(
                                    onTap: () => _showUserMenuModal(context, state),
                                    child: Container(
                                      width: 42,
                                      height: 42,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: const Color(0xFFD5C08F), width: 2),
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFF3EADC),
                                        boxShadow: [
                                          BoxShadow(
                                            color: EcampusColors.wine.withValues(alpha: 0.15),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(state.initials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 13, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // App Body (Sidebar + Main Content)
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 200,
                                decoration: BoxDecoration(
                                  border: Border(right: BorderSide(color: Colors.white.withValues(alpha: 0.6))),
                                  color: Colors.white.withValues(alpha: 0.3),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(14, 20, 14, 18),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              border: Border.all(color: const Color(0xFFD5C08F), width: 2),
                                              shape: BoxShape.circle,
                                              color: const Color(0xFFF3EADC),
                                            ),
                                            child: Text(state.initials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 13, fontWeight: FontWeight.bold)),
                                          ),
                                          const SizedBox(width: 10),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(state.name, style: TextStyle(color: EcampusColors.ink, fontSize: 11, fontWeight: FontWeight.bold)),
                                              const SizedBox(height: 2),
                                              Text(state.roleLabel, style: TextStyle(color: EcampusColors.muted, fontSize: 9)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Divider(height: 1, color: Colors.white.withValues(alpha: 0.6)),
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(14, 14, 14, 8),
                                      child: Text('MON CAMPUS', style: TextStyle(color: Color(0xFF959994), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                    ),
                                    Expanded(
                                      child: ListView(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        children: [
                                          _navItem(context, 'Accueil', 'home', Icons.home_outlined),
                                          _navItem(context, 'Cours', 'courses', Icons.book_outlined),
                                          _navItem(context, 'Calendrier', 'calendar', Icons.calendar_today_outlined, count: 2),
                                          _navItem(context, 'Communauté', 'community', Icons.people_outline, count: 3),
                                          _navItem(context, 'Profil', 'profile', Icons.person_outline),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.6))),
                                      ),
                                      child: const Text(
                                        'Une vue claire de vos cours,\nsans fil infini ni bruit social.',
                                        style: TextStyle(color: Color(0xFF8A8E8D), fontSize: 9, height: 1.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ClipRect(
                                  child: RefreshIndicator(
                                    onRefresh: () async => state.refreshData(),
                                    child: currentScreenWidget,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Facebook-style Menu Hub Dialog (Matching Image 4!)
  void _showFacebookMenuHubDialog(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(20),
            constraints: const BoxConstraints(maxWidth: 420, maxHeight: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header User Card (Like Image 4)
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    state.setScreen('profile');
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: EcampusColors.wineSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFDFCACA)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFF3EADC),
                            border: Border.all(color: const Color(0xFFD5C08F), width: 1.5),
                          ),
                          child: Text(state.initials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(state.name, style: const TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.bold, color: EcampusColors.ink)),
                              const SizedBox(height: 2),
                              Text(state.roleLabel, style: const TextStyle(fontSize: 11, color: EcampusColors.muted)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: EcampusColors.wine),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Vos raccourcis', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: EcampusColors.muted, letterSpacing: 1.1)),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView(
                    children: [
                      // Enregistrements (Matching Image 4!)
                      ListTile(
                        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.bookmark_rounded, color: EcampusColors.wine)),
                        title: const Text('Enregistrements', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: Text('${state.savedPostIds.length} publications & supports sauvegardés', style: const TextStyle(fontSize: 11)),
                        onTap: () {
                          Navigator.pop(ctx);
                          state.setScreen('profile');
                        },
                      ),
                      // Groupes & Classes
                      ListTile(
                        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: EcampusColors.blueSoft, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.groups_rounded, color: EcampusColors.blue)),
                        title: const Text('Groupes & Classes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        subtitle: const Text('Groupe G1 · L2 Informatique', style: TextStyle(fontSize: 10)),
                        onTap: () {
                          Navigator.pop(ctx);
                          state.setScreen('community');
                        },
                      ),
                      // Mode Sombre
                      ListTile(
                        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: EcampusColors.goldSoft, borderRadius: BorderRadius.circular(10)), child: Icon(state.isDarkMode ? Icons.dark_mode : Icons.light_mode, color: EcampusColors.gold)),
                        title: const Text('Thème Liquid Glass', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        trailing: Switch(
                          value: state.isDarkMode,
                          activeThumbColor: EcampusColors.wine,
                          onChanged: (_) => state.toggleDarkMode(),
                        ),
                      ),
                      const Divider(height: 1, color: EcampusColors.line),
                      // Paramètres & Confidentialité
                      ExpansionTile(
                        leading: const Icon(Icons.settings_outlined, color: EcampusColors.wine),
                        title: const Text('Paramètres et confidentialité', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        children: [
                          ListTile(
                            title: const Text('Sécurité du compte', style: TextStyle(fontSize: 12)),
                            onTap: () => Navigator.pop(ctx),
                          ),
                          ListTile(
                            title: const Text('Préférences de notification', style: TextStyle(fontSize: 12)),
                            onTap: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      // Aide et assistance
                      ListTile(
                        leading: const Icon(Icons.help_outline_rounded, color: EcampusColors.muted),
                        title: const Text('Aide et assistance', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        onTap: () => Navigator.pop(ctx),
                      ),
                      const SizedBox(height: 10),
                      // Sign out button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          state.logout();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: EcampusColors.redBadge,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: const Text('Se déconnecter', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGlobalSearchModal(BuildContext context, AppState state) {
    String searchQuery = '';
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSearchState) {
            final matchingCourses = state.courses.where((c) => c.title.toLowerCase().contains(searchQuery.toLowerCase()) || c.code.toLowerCase().contains(searchQuery.toLowerCase())).toList();
            final matchingEvents = state.agendaEvents.where((e) => e.title.toLowerCase().contains(searchQuery.toLowerCase()) || e.subtitle.toLowerCase().contains(searchQuery.toLowerCase())).toList();
            final matchingPosts = state.posts.where((p) => p.copy.toLowerCase().contains(searchQuery.toLowerCase()) || p.topic.toLowerCase().contains(searchQuery.toLowerCase())).toList();

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                width: 480,
                height: 520,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            autofocus: true,
                            onChanged: (val) => setSearchState(() => searchQuery = val),
                            decoration: InputDecoration(
                              hintText: 'Rechercher un cours, un devoir, un post…',
                              prefixIcon: const Icon(Icons.search, color: EcampusColors.wine),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                              filled: true,
                              fillColor: const Color(0xFFF6F3EC),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded, color: EcampusColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView(
                        children: [
                          if (matchingCourses.isNotEmpty) ...[
                            const Text('COURS MATCHÉS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: EcampusColors.muted, letterSpacing: 1.1)),
                            const SizedBox(height: 8),
                            ...matchingCourses.map((c) {
                              return ListTile(
                                leading: Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(6)), child: Text(c.shortcutLetter, style: TextStyle(color: EcampusColors.wine, fontWeight: FontWeight.bold))),
                                title: Text(c.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                subtitle: Text('${c.code} · ${c.teacherName}', style: const TextStyle(fontSize: 11)),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  state.openCourse(c);
                                },
                              );
                            }),
                            const SizedBox(height: 16),
                          ],
                          if (matchingEvents.isNotEmpty) ...[
                            const Text('ÉVÉNEMENTS & DEVOIRS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: EcampusColors.muted, letterSpacing: 1.1)),
                            const SizedBox(height: 8),
                            ...matchingEvents.map((e) {
                              return ListTile(
                                leading: const Icon(Icons.calendar_month, color: EcampusColors.wine),
                                title: Text(e.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                subtitle: Text('${e.day} ${e.month} · ${e.subtitle}', style: const TextStyle(fontSize: 11)),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  state.setScreen('calendar');
                                },
                              );
                            }),
                            const SizedBox(height: 16),
                          ],
                          if (matchingPosts.isNotEmpty) ...[
                            const Text('PUBLICATIONS COMMUNAUTÉ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: EcampusColors.muted, letterSpacing: 1.1)),
                            const SizedBox(height: 8),
                            ...matchingPosts.map((p) {
                              return ListTile(
                                leading: const Icon(Icons.forum_outlined, color: EcampusColors.wine),
                                title: Text(p.authorName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                subtitle: Text(p.copy, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  state.setScreen('community');
                                },
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showNotificationsModal(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Notifications campus', style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: EcampusColors.ink)),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded, color: EcampusColors.muted)),
                  ],
                ),
                const SizedBox(height: 12),
                ...state.notifications.map((n) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(10)),
                          child: Icon(n.icon, size: 20, color: EcampusColors.wine),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: EcampusColors.ink)),
                              const SizedBox(height: 2),
                              Text(n.message, style: const TextStyle(fontSize: 11, color: EcampusColors.muted)),
                            ],
                          ),
                        ),
                        Text(n.time, style: const TextStyle(fontSize: 10, color: EcampusColors.muted)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUserMenuModal(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFF3EADC),
                        border: Border.all(color: const Color(0xFFD5C08F), width: 2),
                      ),
                      child: Text(state.initials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(state.name, style: const TextStyle(fontFamily: 'Georgia', fontSize: 16, fontWeight: FontWeight.bold, color: EcampusColors.ink)),
                          const SizedBox(height: 2),
                          Text(state.email, style: const TextStyle(fontSize: 11, color: EcampusColors.muted)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(6)),
                            child: Text('Rôle détecté : ${state.roleLabel}', style: TextStyle(color: EcampusColors.wineDeep, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: EcampusColors.line),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(state.isDarkMode ? Icons.dark_mode : Icons.light_mode_outlined, color: EcampusColors.wine),
                  title: const Text('Mode sombre Liquid Glass', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  trailing: Switch(
                    value: state.isDarkMode,
                    activeThumbColor: EcampusColors.wine,
                    onChanged: (_) => state.toggleDarkMode(),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.person_outline, color: EcampusColors.wine),
                  title: const Text('Voir mon profil complet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.setScreen('profile');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: EcampusColors.redBadge),
                  title: const Text('Se déconnecter', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: EcampusColors.redBadge)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.logout();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Déconnecté avec succès.'), duration: Duration(seconds: 2)),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _roleButton(BuildContext context, String label, UserRole role, bool isSelected) {
    final state = context.read<AppState>();
    return InkWell(
      onTap: () => state.setRole(role),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isSelected ? EcampusColors.wine : Colors.transparent,
          boxShadow: isSelected ? [BoxShadow(color: EcampusColors.wine.withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : EcampusColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _headerIconButton(IconData icon, int badgeCount, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.6),
              border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF59636D)),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: EcampusColors.redBadge,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, String label, String screenKey, IconData icon, {int? count}) {
    final state = context.watch<AppState>();
    final isSelected = state.currentScreen == screenKey;

    return InkWell(
      onTap: () => state.setScreen(screenKey),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isSelected ? EcampusColors.wineSoft : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: isSelected ? EcampusColors.wineDeep : const Color(0xFF66717B)),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? EcampusColors.wineDeep : const Color(0xFF66717B),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (count != null) ...[
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2E7E4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(color: EcampusColors.wineDeep, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _glassNavItem(BuildContext context, String label, String screenKey, IconData icon, {int? badge}) {
    final state = context.watch<AppState>();
    final isSelected = state.currentScreen == screenKey || (screenKey == 'courses' && state.currentScreen == 'course-detail');

    return InkWell(
      onTap: () => state.setScreen(screenKey),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected ? EcampusColors.wine : Colors.transparent,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: EcampusColors.wine.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? Colors.white : const Color(0xFF78818B),
                ),
                if (badge != null && !isSelected)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: EcampusColors.redBadge,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
