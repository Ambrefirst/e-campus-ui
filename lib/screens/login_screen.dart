import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController(text: 'amina.mba@ecampus.example');
  final TextEditingController _passwordController = TextEditingController(text: '••••••••');
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin(AppState state) async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      state.login(_emailController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    // Auto-detect role based on typed email
    final detectedIsTeacher = _emailController.text.toLowerCase().contains('diallo') ||
        _emailController.text.toLowerCase().contains('teacher') ||
        _emailController.text.toLowerCase().contains('prof');
    final detectedRoleLabel = detectedIsTeacher ? 'Enseignante' : 'Étudiante';

    return Scaffold(
      backgroundColor: EcampusColors.paper,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GlassContainer(
                padding: const EdgeInsets.all(24),
                borderRadius: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Brand Logo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: EcampusColors.wine, width: 2),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              bottomLeft: Radius.circular(8),
                            ),
                          ),
                          child: const Text('e', style: TextStyle(fontFamily: 'Georgia', fontStyle: FontStyle.italic, color: EcampusColors.wine, fontSize: 22, fontWeight: FontWeight.bold)),
                        ),
                        Container(
                          height: 36,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.only(left: 4, right: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: EcampusColors.wine, width: 2),
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(8),
                              bottomRight: Radius.circular(8),
                            ),
                          ),
                          child: Text('Campus', style: TextStyle(color: EcampusColors.wineDeep, fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Connexion eCampus', style: TextStyle(fontFamily: 'Georgia', fontSize: 22, fontWeight: FontWeight.bold, color: EcampusColors.ink)),
                    const SizedBox(height: 6),
                    const Text('Accédez à vos cours, travaux et échanges universitaires.', textAlign: TextAlign.center, style: TextStyle(color: EcampusColors.muted, fontSize: 13, height: 1.4)),
                    const SizedBox(height: 24),

                    // Quick Login Presets
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _emailController.text = 'amina.mba@ecampus.example';
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              side: BorderSide(color: !detectedIsTeacher ? EcampusColors.wine : EcampusColors.line),
                            ),
                            child: const Text('Compte Étudiante', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _emailController.text = 'samira.diallo@ecampus.example';
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              side: BorderSide(color: detectedIsTeacher ? EcampusColors.wine : EcampusColors.line),
                            ),
                            child: const Text('Compte Professeur', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Email Field
                    TextField(
                      controller: _emailController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Adresse email académique',
                        hintText: 'exemple@ecampus.example',
                        prefixIcon: const Icon(Icons.email_outlined, color: EcampusColors.muted, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 14),

                    // Password Field
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline, color: EcampusColors.muted, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 14),

                    // Auto-Detected Role Indicator Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: EcampusColors.wineSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFDFCACA)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.verified_user_outlined, size: 16, color: EcampusColors.wineDeep),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Rôle détecté automatiquement : $detectedRoleLabel',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: EcampusColors.wineDeep, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Submit Login Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : () => _handleLogin(state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: EcampusColors.wine,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Se connecter', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
