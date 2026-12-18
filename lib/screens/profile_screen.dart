import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditingAbout = false;
  bool _isEditingLinks = false;

  late TextEditingController _bioController;
  late List<Map<String, TextEditingController>> _extraControllers;
  late List<Map<String, TextEditingController>> _linkControllers;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _initAboutControllers(state);
    _initLinkControllers(state);
  }

  void _initAboutControllers(AppState state) {
    _bioController = TextEditingController(text: state.bio);
    _extraControllers = state.extraInfo.map((e) {
      return {
        'name': TextEditingController(text: e['name']),
        'detail': TextEditingController(text: e['detail']),
      };
    }).toList();
  }

  void _initLinkControllers(AppState state) {
    _linkControllers = state.links.map((l) {
      return {
        'name': TextEditingController(text: l['name']),
        'address': TextEditingController(text: l['address']),
      };
    }).toList();
  }

  @override
  void dispose() {
    _bioController.dispose();
    for (var m in _extraControllers) {
      m['name']?.dispose();
      m['detail']?.dispose();
    }
    for (var m in _linkControllers) {
      m['name']?.dispose();
      m['address']?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return AnimatedFadeSlide(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Mon profil', style: TextStyle(fontFamily: 'Georgia', fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFF25303D))),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, color: EcampusColors.wine, size: 24),
                  onPressed: () => _showProfileSettingsModal(context, state),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Glass Identity Card with Camera & Photo Pick Support
            GlassContainer(
              padding: const EdgeInsets.all(18),
              borderRadius: 16,
              child: Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFD5C08F), width: 2.5),
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xFFF3EADC),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)],
                            ),
                            child: Text(state.initials, style: TextStyle(color: EcampusColors.wineDeep, fontSize: 26, fontWeight: FontWeight.bold)),
                          ),
                          Positioned(
                            bottom: -4,
                            right: -4,
                            child: InkWell(
                              onTap: () => _showPhotoPickerModal(context, state),
                              child: Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: EcampusColors.wine,
                                  border: Border.all(color: EcampusColors.surface, width: 2),
                                  boxShadow: [BoxShadow(color: EcampusColors.wine.withValues(alpha: 0.4), blurRadius: 6)],
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.name, style: const TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.w600, color: EcampusColors.ink)),
                            const SizedBox(height: 4),
                            Text(state.roleLabel, style: const TextStyle(color: EcampusColors.muted, fontSize: 12)),
                            const SizedBox(height: 3),
                            Text(state.email, style: const TextStyle(color: EcampusColors.muted, fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (state.isPhotoPendingValidation) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: EcampusColors.goldSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: EcampusColors.gold.withValues(alpha: 0.5)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.hourglass_top_rounded, size: 16, color: EcampusColors.gold),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Demande de modification de photo envoyée — en cours de validation par l’administration.',
                              style: TextStyle(color: Color(0xFF725522), fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Glass About Section
            GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('À propos', style: TextStyle(color: EcampusColors.ink, fontSize: 14, fontWeight: FontWeight.bold)),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isEditingAbout = !_isEditingAbout;
                            if (_isEditingAbout) _initAboutControllers(state);
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: EcampusColors.line),
                            borderRadius: BorderRadius.circular(8),
                            color: EcampusColors.surface,
                          ),
                          child: Text(_isEditingAbout ? 'Annuler' : 'Modifier', style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!_isEditingAbout) ...[
                    Text(state.bio, style: const TextStyle(color: Color(0xFF4F5B64), fontSize: 13, height: 1.6)),
                    const SizedBox(height: 12),
                    ...state.extraInfo.map((extra) {
                      return Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F3EC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Text('${extra['name']} : ', style: const TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.bold)),
                            Expanded(child: Text(extra['detail']!, style: const TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF59646C), fontSize: 12))),
                          ],
                        ),
                      );
                    }),
                  ] else ...[
                    const Text('Votre présentation', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _bioController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: EcampusColors.line)),
                        contentPadding: const EdgeInsets.all(12),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    const Text('Informations à partager', style: TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._extraControllers.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final map = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: TextField(
                                controller: map['name'],
                                decoration: const InputDecoration(hintText: 'Nom (ex. Hobbies)', border: OutlineInputBorder(), contentPadding: EdgeInsets.all(8)),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              flex: 6,
                              child: TextField(
                                controller: map['detail'],
                                decoration: const InputDecoration(hintText: 'Détail', border: OutlineInputBorder(), contentPadding: EdgeInsets.all(8)),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: EcampusColors.redBadge, size: 20),
                              onPressed: () => setState(() => _extraControllers.removeAt(idx)),
                            ),
                          ],
                        ),
                      );
                    }),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _extraControllers.add({
                            'name': TextEditingController(text: 'Nouvelle info'),
                            'detail': TextEditingController(text: ''),
                          });
                        });
                      },
                      icon: const Icon(Icons.add, size: 16, color: EcampusColors.wine),
                      label: const Text('＋ Ajouter une information', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () {
                          final newExtras = _extraControllers.map((m) {
                            return {'name': m['name']!.text.trim(), 'detail': m['detail']!.text.trim()};
                          }).where((m) => m['name']!.isNotEmpty).toList();

                          state.updateProfile(_bioController.text, newExtras, state.links);
                          setState(() => _isEditingAbout = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Section À propos mise à jour !'), duration: Duration(seconds: 1)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: EcampusColors.wine,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Enregistrer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Glass Links Section
            GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mes liens', style: TextStyle(color: EcampusColors.ink, fontSize: 14, fontWeight: FontWeight.bold)),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isEditingLinks = !_isEditingLinks;
                            if (_isEditingLinks) _initLinkControllers(state);
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: EcampusColors.line),
                            borderRadius: BorderRadius.circular(8),
                            color: EcampusColors.surface,
                          ),
                          child: Text(_isEditingLinks ? 'Annuler' : 'Modifier', style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!_isEditingLinks) ...[
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: state.links.map((link) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: EcampusColors.wineSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFDFCACA)),
                          ),
                          child: Text(
                            '${link['name']} ↗',
                            style: const TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                    ),
                  ] else ...[
                    ..._linkControllers.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final map = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: TextField(
                                controller: map['name'],
                                decoration: const InputDecoration(hintText: 'Nom du lien', border: OutlineInputBorder(), contentPadding: EdgeInsets.all(8)),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              flex: 6,
                              child: TextField(
                                controller: map['address'],
                                decoration: const InputDecoration(hintText: 'https://...', border: OutlineInputBorder(), contentPadding: EdgeInsets.all(8)),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: EcampusColors.redBadge, size: 20),
                              onPressed: () => setState(() => _linkControllers.removeAt(idx)),
                            ),
                          ],
                        ),
                      );
                    }),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _linkControllers.add({
                            'name': TextEditingController(text: 'Mon lien'),
                            'address': TextEditingController(text: 'https://'),
                          });
                        });
                      },
                      icon: const Icon(Icons.add, size: 16, color: EcampusColors.wine),
                      label: const Text('＋ Ajouter un lien', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () {
                          final newLinks = _linkControllers.map((m) {
                            return {'name': m['name']!.text.trim(), 'address': m['address']!.text.trim()};
                          }).where((m) => m['name']!.isNotEmpty).toList();

                          state.updateProfile(state.bio, state.extraInfo, newLinks);
                          setState(() => _isEditingLinks = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Liens mis à jour !'), duration: Duration(seconds: 1)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: EcampusColors.wine,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Enregistrer les liens', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileSettingsModal(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Paramètres & Options', style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.bookmark_rounded, color: EcampusColors.wine),
                  title: const Text('Éléments enregistrés', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  trailing: Text('${state.savedPostIds.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: EcampusColors.wine)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showSavedItemsModal(context, state);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded, color: EcampusColors.wine),
                  title: const Text('Confidentialité du compte', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.pop(ctx),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_none_rounded, color: EcampusColors.wine),
                  title: const Text('Préférences de notification', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.pop(ctx),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: EcampusColors.redBadge),
                  title: const Text('Se déconnecter', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: EcampusColors.redBadge)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.logout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSavedItemsModal(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.bookmark_rounded, color: EcampusColors.wine, size: 20),
                        SizedBox(width: 8),
                        Text('Mes éléments enregistrés', style: TextStyle(fontFamily: 'Georgia', fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 12),
                if (state.savedPostIds.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('Aucune publication enregistrée.', style: TextStyle(color: EcampusColors.muted, fontSize: 12))),
                  )
                else
                  SizedBox(
                    height: 250,
                    child: ListView(
                      children: state.posts.where((p) => state.savedPostIds.contains(p.id)).map((post) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: const Color(0xFFF6F3EC), borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    const SizedBox(height: 2),
                                    Text(post.copy, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: EcampusColors.ink)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18, color: EcampusColors.redBadge),
                                onPressed: () => state.toggleSavePost(post.id),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPhotoPickerModal(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Changer ma photo de profil', style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Sélectionnez le mode d’importation de votre photo.', style: TextStyle(color: EcampusColors.muted, fontSize: 12)),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.camera_alt_rounded, color: EcampusColors.wine)),
                  title: const Text('Prendre une photo (Caméra)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Capture directe depuis votre appareil', style: TextStyle(fontSize: 10)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.setCustomProfilePhoto('camera_photo');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Photo capturée depuis la caméra et mise à jour !'), duration: Duration(seconds: 2)),
                    );
                  },
                ),
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.photo_library_rounded, color: EcampusColors.wine)),
                  title: const Text('Choisir depuis la Galerie', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Parcourir vos images récentes', style: TextStyle(fontSize: 10)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.setCustomProfilePhoto('gallery_photo');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Image sélectionnée depuis la galerie !'), duration: Duration(seconds: 2)),
                    );
                  },
                ),
                ListTile(
                  leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.folder_rounded, color: EcampusColors.wine)),
                  title: const Text('Parcourir les Fichiers', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Fichiers JPG, PNG ou WEBP', style: TextStyle(fontSize: 10)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.setCustomProfilePhoto('file_photo');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fichier image chargé avec succès !'), duration: Duration(seconds: 2)),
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
}
