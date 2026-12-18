import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../models.dart';
import '../theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return AnimatedFadeSlide(
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Screen Heading
          LayoutBuilder(
            builder: (context, constraints) {
              final isTeacher = state.currentRole == UserRole.teacher;
              if (constraints.maxWidth < 500) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.greetingTitle,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF25303D),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.greetingSubtitle,
                      style: const TextStyle(color: EcampusColors.muted, fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (isTeacher) {
                          _showCreateTaskDialog(context, state);
                        } else {
                          state.setScreen('calendar');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: EcampusColors.wine,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 40),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Text('＋', style: TextStyle(fontSize: 14)),
                      label: Text(
                        isTeacher ? 'Créer un travail' : 'Voir mon agenda',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.greetingTitle,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF25303D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.greetingSubtitle,
                          style: const TextStyle(color: EcampusColors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (isTeacher) {
                        _showCreateTaskDialog(context, state);
                      } else {
                        state.setScreen('calendar');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EcampusColors.wine,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 40),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: const Text('＋', style: TextStyle(fontSize: 14)),
                    label: Text(
                      isTeacher ? 'Créer un travail' : 'Voir mon agenda',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Feed Layout (Main Feed + Rail)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 700) {
                return Column(
                  children: [
                    _buildFeedColumn(context, state),
                    const SizedBox(height: 16),
                    _buildRail(context, state),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 16, child: _buildFeedColumn(context, state)),
                  const SizedBox(width: 16),
                  Expanded(flex: 9, child: _buildRail(context, state)),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

  Widget _buildFeedColumn(BuildContext context, AppState state) {
    return Column(
      children: [
        // Stories Card (Course Shortcuts)
        GlassContainer(
          padding: const EdgeInsets.all(16),
          borderRadius: 16,
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Accès rapide à mes cours', style: TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => state.setScreen('courses'),
                    child: Text('Tous les cours →', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: state.courses.map((c) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: InkWell(
                        onTap: () => state.openCourse(c),
                        borderRadius: BorderRadius.circular(26),
                        child: Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFD5C08F), width: 2),
                                shape: BoxShape.circle,
                                color: const Color(0xFFF6F0E5),
                                boxShadow: [BoxShadow(color: EcampusColors.wine.withValues(alpha: 0.1), blurRadius: 6)],
                              ),
                              child: Text(c.shortcutLetter, style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: EcampusColors.wineDeep)),
                            ),
                            const SizedBox(height: 6),
                            Text(c.title, style: const TextStyle(color: Color(0xFF69727A), fontSize: 11, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Feed Card 1: Teacher announcement & assignment
        GlassContainer(
          padding: EdgeInsets.zero,
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE4D7C3)),
                        shape: BoxShape.circle,
                        color: const Color(0xFFF3EADC),
                      ),
                      child: Text('SD', style: TextStyle(color: EcampusColors.wineDeep, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.currentRole == UserRole.student ? 'Samira Diallo · Informatique' : 'Vous · Informatique',
                            style: const TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text('Il y a 18 min · visible à la classe', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: const Color(0xFFEFF3EE),
                      ),
                      child: const Text('Annonce de cours', style: TextStyle(color: Color(0xFF65756A), fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Text.rich(
                  TextSpan(
                    text: state.currentRole == UserRole.student
                        ? 'Le support du cours est disponible. '
                        : 'Consigne pour le groupe G1. ',
                    style: TextStyle(fontWeight: FontWeight.bold, color: EcampusColors.ink, fontSize: 13, height: 1.5),
                    children: [
                      TextSpan(
                        text: state.currentRole == UserRole.student
                            ? 'J’ai ajouté les exemples SQL de la séance d’aujourd’hui dans les ressources du cours.'
                            : 'Le projet de base de données est prêt à être publié avec une date limite et des rappels.',
                        style: const TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF58636B)),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE8E0D1)),
                  borderRadius: BorderRadius.circular(10),
                  color: const Color(0xFFFBF8F1),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Text('Projet de base de données · groupe G1', style: TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.w700, height: 1.4)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: const Color(0xFFF4EAD7),
                          ),
                          child: const Text('Dans 2 jours', style: TextStyle(color: Color(0xFF8A5E22), fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Échéance · mer. 13 janv. à 23 h 59', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => state.setScreen('calendar'),
                          child: Text('Voir les consignes →', style: TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFF0EDE7))),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => state.openCourse(state.courses.firstWhere((c) => c.id == 'info')),
                      child: const Text('↗ Ouvrir le cours', style: TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 16),
                    InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Élément sauvegardé !'), duration: Duration(seconds: 1)),
                        );
                      },
                      child: const Text('▣ Enregistrer', style: TextStyle(color: Color(0xFF777F84), fontSize: 11, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Feed Card 2: Student post
        if (state.currentRole == UserRole.student)
          GlassContainer(
            padding: EdgeInsets.zero,
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE4D7C3)),
                          shape: BoxShape.circle,
                          color: const Color(0xFFF3EADC),
                        ),
                        child: Text('YN', style: TextStyle(color: EcampusColors.wineDeep, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Yanis N. · L2', style: TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 2),
                            Text('Il y a 12 min · étudiants du campus', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: const Color(0xFFEFF3EE),
                        ),
                        child: const Text('Communauté', style: TextStyle(color: Color(0xFF65756A), fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Text.rich(
                    TextSpan(
                      text: 'Quelqu’un sait si la bibliothèque reste ouverte plus tard cette semaine ? ',
                      style: TextStyle(fontWeight: FontWeight.bold, color: EcampusColors.ink, fontSize: 13, height: 1.5),
                      children: [
                        TextSpan(
                          text: 'J’aimerais avancer le projet avec quelques personnes. 🙂',
                          style: TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF58636B)),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFF0EDE7))),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Fil participatif · Pour toi', style: TextStyle(color: Color(0xFF777F84), fontSize: 11)),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          state.setScreen('community');
                          state.setCommunityFilter('campus');
                        },
                        child: Text('Ouvrir le fil →', style: TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (state.currentRole == UserRole.student) const SizedBox(height: 16),

        // Feed Card 3: Grade update
        GlassContainer(
          padding: EdgeInsets.zero,
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE4D7C3)),
                        shape: BoxShape.circle,
                        color: const Color(0xFFF3EADC),
                      ),
                      child: Text('e', style: TextStyle(color: EcampusColors.wineDeep, fontSize: 16, fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Votre espace étudiant', style: TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('Mise à jour de votre dossier · aujourd’hui', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: const Color(0xFFEFF3EE),
                      ),
                      child: const Text('Privé', style: TextStyle(color: Color(0xFF65756A), fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Text.rich(
                  TextSpan(
                    text: 'Un résultat a été publié pour vous. ',
                    style: TextStyle(fontWeight: FontWeight.bold, color: EcampusColors.ink, fontSize: 13, height: 1.5),
                    children: [
                      TextSpan(
                        text: 'Consultez votre relevé dans l’espace des notes.',
                        style: TextStyle(fontWeight: FontWeight.normal, color: Color(0xFF58636B)),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: EcampusColors.greenSoft,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: EcampusColors.surface,
                      ),
                      child: const Text('15', style: TextStyle(fontFamily: 'Georgia', fontSize: 16, fontWeight: FontWeight.bold, color: EcampusColors.green)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Informatique · Projet', style: TextStyle(color: Color(0xFF35483A), fontSize: 12, fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('Visible uniquement par vous dans cet aperçu.', style: TextStyle(color: Color(0xFF57665C), fontSize: 11)),
                        ],
                      ),
                    ),
                    const Text('15,0', style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF355A43))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFFF0EDE7))),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => state.openCourse(state.courses.firstWhere((c) => c.id == 'info'), targetView: 'grades'),
                      child: const Text('▤ Consulter mes notes', style: TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRail(BuildContext context, AppState state) {
    return Column(
      children: [
        // Rail Card 1: À venir
        GlassContainer(
          padding: const EdgeInsets.all(16),
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('À venir', style: TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => state.setScreen('calendar'),
                    child: Text('Calendrier →', style: TextStyle(color: EcampusColors.wine, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _agendaDateTile('13', 'janv.', 'Projet base de données', 'Groupe G1 · à rendre le mercredi'),
              _agendaDateTile('21', 'janv.', 'Exercices SQL · série 2', 'À faire à la maison · rappel activé'),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => state.setScreen('calendar'),
                child: Text('Ouvrir mon calendrier →', style: TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Rail Card 2: Raccourcis
        GlassContainer(
          padding: const EdgeInsets.all(16),
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Raccourcis', style: TextStyle(color: EcampusColors.ink, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('Mes messages', style: TextStyle(color: EcampusColors.ink, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 3),
              const Text('Une réponse de Mme Diallo', style: TextStyle(color: EcampusColors.muted, fontSize: 11)),
              const SizedBox(height: 10),
              InkWell(
                onTap: () {
                  state.setScreen('community');
                  state.setCommunityPanel('messages');
                },
                child: Text('Ouvrir mes messages →', style: TextStyle(color: EcampusColors.wine, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _agendaDateTile(String day, String month, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF0EDE7))),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: EcampusColors.line),
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFFFCFAF6),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(day, style: TextStyle(color: EcampusColors.wine, fontSize: 14, fontWeight: FontWeight.bold, height: 1)),
                const SizedBox(height: 2),
                Text(month.toUpperCase(), style: const TextStyle(color: EcampusColors.wine, fontSize: 8, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: EcampusColors.ink, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: EcampusColors.muted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateTaskDialog(BuildContext context, AppState state) {
    final titleController = TextEditingController();
    final subtitleController = TextEditingController();
    String category = 'deadline';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Créer un travail / échéance', style: TextStyle(fontFamily: 'Georgia', fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Titre du travail', hintText: 'Ex. Projet base de données'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: subtitleController,
                decoration: const InputDecoration(labelText: 'Consignes / Groupe', hintText: 'Ex. Groupe G1 · à rendre'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'deadline', child: Text('À rendre / Devoir')),
                  DropdownMenuItem(value: 'class', child: Text('Séance de cours')),
                  DropdownMenuItem(value: 'exam', child: Text('Évaluation surveillée')),
                ],
                onChanged: (val) {
                  if (val != null) category = val;
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isNotEmpty) {
                  state.addAgendaEvent(
                    titleController.text.trim(),
                    subtitleController.text.trim().isEmpty ? 'Consignes publiées' : subtitleController.text.trim(),
                    category,
                    '18',
                    '14:00',
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Travail créé et ajouté au calendrier !'), duration: Duration(seconds: 2)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: EcampusColors.wine, foregroundColor: Colors.white),
              child: const Text('Créer', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
