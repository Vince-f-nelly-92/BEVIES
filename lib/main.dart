
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BeviesApp());
}

class BeviesApp extends StatelessWidget {
  const BeviesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bevies',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
        ),
        fontFamily: 'Arial',
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.data?.uid ==
              'cpQN3WSueUaE1ibQEu6tR2ljsTU2') {
            return const DashboardPage();
          }

          return const LoginPage();
        },
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  String error = '';
  bool loading = false;
  bool hidePassword = true;

  Future<void> login() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      final result = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );

      if (result.user?.uid !=
          'cpQN3WSueUaE1ibQEu6tR2ljsTU2') {
        await FirebaseAuth.instance.signOut();

        if (mounted) {
          setState(() {
            error = 'Accès non autorisé.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Connexion impossible. Vérifie tes identifiants.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1875C9),
              Color(0xFF90CAF9),
            ],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 70,
              left: 30,
              child: Icon(
                Icons.cloud,
                color: Colors.white70,
                size: 110,
              ),
            ),
            const Positioned(
              top: 160,
              right: 25,
              child: Icon(
                Icons.cloud,
                color: Colors.white70,
                size: 90,
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFD740),
                        size: 80,
                      ),
                      const Text(
                        'BEVIES',
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFFD740),
                          letterSpacing: 4,
                          shadows: [
                            Shadow(
                              color: Color(0xFF123B75),
                              offset: Offset(3, 5),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        'Notre aventure en famille',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Card(
                        elevation: 12,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(28),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(26),
                          child: Column(
                            children: [
                              const Text(
                                'Bienvenue Papa !',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ton espace familial privé',
                              ),
                              const SizedBox(height: 24),
                              TextField(
                                controller: email,
                                keyboardType:
                                    TextInputType.emailAddress,
                                decoration:
                                    const InputDecoration(
                                  labelText: 'Adresse e-mail',
                                  prefixIcon:
                                      Icon(Icons.mail_outline),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: password,
                                obscureText: hidePassword,
                                onSubmitted: (_) {
                                  if (!loading) login();
                                },
                                decoration: InputDecoration(
                                  labelText: 'Mot de passe',
                                  prefixIcon:
                                      const Icon(Icons.lock),
                                  border:
                                      const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                    onPressed: () {
                                      setState(() {
                                        hidePassword =
                                            !hidePassword;
                                      });
                                    },
                                    icon: Icon(
                                      hidePassword
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (error.isNotEmpty)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(
                                    bottom: 12,
                                  ),
                                  child: Text(
                                    error,
                                    style: const TextStyle(
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: FilledButton(
                                  onPressed:
                                      loading ? null : login,
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        const Color(0xFFFFC107),
                                    foregroundColor:
                                        const Color(0xFF173B70),
                                  ),
                                  child: loading
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'Entrer dans BEVIES',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Grandir avec eux.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}