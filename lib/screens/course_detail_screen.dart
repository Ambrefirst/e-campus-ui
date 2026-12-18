import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../models.dart';
import '../theme.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final course = state.activeCourse ?? state.courses.first;
    final isTeacher = state.currentRole == UserRole.teacher;

    return AnimatedFadeSlide(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button
            InkWell(
              onTap: () => state.setScreen('courses'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back, size: 14, color: EcampusColors.wine),
                  SizedBox(width: 4),
                  Text('Tous mes cours', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Course Identity Header
            GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: EcampusColors.wineSoft,
                    ),
                    child: Text(course.shortcutLetter, style: TextStyle(fontFamily: 'Georgia', fontSize: 20, fontWeight: FontWeight.bold, color: EcampusColors.wine)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(course.title, style: const TextStyle(fontFamily: 'Georgia', fontSize: 20, fontWeight: FontWeight.w600, color: EcampusColors.ink)),
                        const SizedBox(height: 4),
                        Text('${course.code} · ${course.teacherName}', style: const TextStyle(color: EcampusColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Course Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _tabButton(context, 'Aperçu', 'overview', state.courseView == 'overview'),
                  const SizedBox(width: 8),
                  _tabButton(context, 'Supports', 'resources', state.courseView == 'resources'),
                  const SizedBox(width: 8),
                  _tabButton(context, 'Travail à faire', 'assignments', state.courseView == 'assignments'),
                  const SizedBox(width: 8),
                  _tabButton(context, 'Notes', 'grades', state.courseView == 'grades'),
                  const SizedBox(width: 8),
                  _tabButton(context, 'Discussion', 'discussion', state.courseView == 'discussion'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Content
            if (state.courseView == 'overview')
              GlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 12,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Après chaque séance', style: TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                        Text('À venir', style: TextStyle(color: Color(0xFF8A652C), fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text('L’enseignant ajoute le support, un résumé et les ressources utiles à la séance.', style: TextStyle(color: EcampusColors.muted, fontSize: 12, height: 1.5)),
                  ],
                ),
              )
            else if (state.courseView == 'resources')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Séances par période', style: TextStyle(color: EcampusColors.muted, fontSize: 12)),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(border: Border.all(color: EcampusColors.line), borderRadius: BorderRadius.circular(8), color: EcampusColors.surface),
                        child: Row(
                          children: [
                            _periodButton(context, 'Période 2', 2, state.coursePeriod == 2),
                            const SizedBox(width: 4),
                            _periodButton(context, 'Période 1', 1, state.coursePeriod == 1),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (state.coursePeriod == 2) ...[
                    _lessonCard(context, state, course, course.currentTopic, course.currentSummary, '13 janv. · 10:00', course.teacherName, isTeacher),
                    const SizedBox(height: 12),
                    _lessonCard(context, state, course, course.previousTopic, course.previousSummary, '6 janv. · 10:00', course.teacherName, isTeacher),
                  ] else ...[
                    _lessonCard(context, state, course, 'Séance 03 · Modèle relationnel', 'Tables, relations et contraintes d’intégrité.', '12 février · 10:00', course.teacherName, isTeacher),
                  ],
                ],
              )
            else if (state.courseView == 'assignments')
              _restrictedBox('Travail à faire dans ce cours', 'Cette rubrique regroupe le travail à préparer hors classe — TP, exercices ou projets — avec ses consignes, échéances et rappels.')
            else if (state.courseView == 'grades')
              _restrictedBox('Notes de ${course.title}', 'Les notes liées à cette matière viennent de l’API actuelle; l’affichage privé nécessite toutefois une authentification.')
            else if (state.courseView == 'discussion')
              _restrictedBox('Discussion du cours', 'Les questions et réponses de classe sont réservées aux membres du groupe.'),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(BuildContext context, String label, String viewKey, bool isSelected) {
    final state = context.read<AppState>();
    return InkWell(
      onTap: () => state.setCourseView(viewKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? EcampusColors.wineSoft : EcampusColors.surface,
          border: Border.all(color: isSelected ? const Color(0xFFDFCACA) : EcampusColors.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? EcampusColors.wineDeep : EcampusColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _periodButton(BuildContext context, String label, int period, bool isPressed) {
    final state = context.read<AppState>();
    return InkWell(
      onTap: () => state.setCoursePeriod(period),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: isPressed ? EcampusColors.wineSoft : Colors.transparent,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isPressed ? EcampusColors.wineDeep : EcampusColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _lessonCard(BuildContext context, AppState state, Course course, String title, String summary, String date, String teacher, bool isTeacher) {
    final dynamicRes = state.dynamicResources[course.id] ?? [];

    return GlassContainer(
      padding: const EdgeInsets.all(14),
      borderRadius: 12,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(summary, style: const TextStyle(color: EcampusColors.muted, fontSize: 12, height: 1.4)),
                  ],
                ),
              ),
              Text(date, style: const TextStyle(color: EcampusColors.muted, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0EDE7)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 32,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: const Color(0xFFF7EAEA)),
                child: const Text('PDF', style: TextStyle(color: Color(0xFFA64C4A), fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Support de cours', style: TextStyle(color: Color(0xFF46515A), fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('PDF · 2,4 Mo · ajouté par $teacher', style: const TextStyle(color: EcampusColors.muted, fontSize: 10)),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showDocumentViewerDialog(context, 'Support de cours · $title', 'PDF', '2,4 Mo', teacher),
                child: const Text('Ouvrir ↓', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          ...dynamicRes.map((res) {
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: const Color(0xFFF7EAEA)),
                    child: Text(res.type, style: const TextStyle(color: Color(0xFFA64C4A), fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(res.title, style: const TextStyle(color: Color(0xFF46515A), fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('${res.type} · ${res.size} · ajouté par ${res.addedBy}', style: const TextStyle(color: EcampusColors.muted, fontSize: 10)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => _showDocumentViewerDialog(context, res.title, res.type, res.size, res.addedBy),
                    child: const Text('Ouvrir ↓', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }),
          if (isTeacher) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _showAddResourceDialog(context, state, course.id),
              child: const Row(
                children: [
                  Icon(Icons.add_circle_outline, size: 16, color: EcampusColors.wine),
                  SizedBox(width: 6),
                  Text('＋ Ajouter un support à cette séance', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showDocumentViewerDialog(BuildContext context, String docTitle, String format, String size, String author) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: EcampusColors.wineSoft, borderRadius: BorderRadius.circular(6)),
                child: Text(format, style: const TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(docTitle, style: const TextStyle(fontFamily: 'Georgia', fontSize: 16, fontWeight: FontWeight.bold))),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Document $format · $size · Téléversé par $author', style: const TextStyle(color: EcampusColors.muted, fontSize: 11)),
              const SizedBox(height: 16),
              Container(
                height: 160,
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F3EC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: EcampusColors.line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded, size: 42, color: EcampusColors.wine),
                    const SizedBox(height: 8),
                    Text('Aperçu du document · Page 1 / 12', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: EcampusColors.ink)),
                    const SizedBox(height: 4),
                    const Text('Notions et exemples pratiques vus en cours.', style: TextStyle(fontSize: 11, color: EcampusColors.muted)),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Fermer'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Téléchargement de "$docTitle" lancé !'), duration: const Duration(seconds: 2)),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: EcampusColors.wine, foregroundColor: Colors.white),
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('Télécharger', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showAddResourceDialog(BuildContext context, AppState state, String courseId) {
    final titleController = TextEditingController();
    String type = 'PDF';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Ajouter un support de cours', style: TextStyle(fontFamily: 'Georgia', fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Titre du document', hintText: 'Ex. Exemples SQL avancés'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Format'),
                items: const [
                  DropdownMenuItem(value: 'PDF', child: Text('Document PDF')),
                  DropdownMenuItem(value: 'ZIP', child: Text('Archive ZIP')),
                  DropdownMenuItem(value: 'DOC', child: Text('Fichier Word / Text')),
                ],
                onChanged: (val) {
                  if (val != null) type = val;
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isNotEmpty) {
                  state.addLessonResource(courseId, titleController.text.trim(), type);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Support de cours ajouté avec succès !'), duration: Duration(seconds: 2)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: EcampusColors.wine, foregroundColor: Colors.white),
              child: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _restrictedBox(String title, String desc) {
    return GlassContainer(
      padding: const EdgeInsets.all(18),
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: EcampusColors.ink, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(color: EcampusColors.muted, fontSize: 12, height: 1.6)),
        ],
      ),
    );
  }
}
