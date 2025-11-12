import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // ✅ Adicionado

import '../widgets/responsible_gaming_banner.dart';
import 'html_page.dart';

// --- CORES TEMA ---
const Color _gradientStart = Color(0xFFE53935);
const Color _gradientEnd = Color(0xFFEF9A9A);
const Color _primaryTextColor = Color(0xFF333333);

// --- CHAVES LOCAIS ---
const String _keyUserName = 'last_user_name';
const String _keyIsLoggedIn = 'is_logged_in';
const String _keyUserId = 'user_id';
const String _keyUserNamesList = 'user_names_list';

class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_gradientStart, _gradientEnd],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isValidEmail(String value) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(value);
  }

  bool loading = true;
  bool isRegister = false;
  String error = '';

  List<String> previousUsernames = [];
  final _secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _checkAutoLogin();
  }

  // ✅ GUARDA TOKEN DO UTILIZADOR NO FIRESTORE
  Future<void> _guardarToken(String userId) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'fcmToken': token,
        });
        print("✅ Token FCM guardado para utilizador $userId");
      } else {
        print("⚠️ Token FCM não disponível");
      }
    } catch (e) {
      print("❌ Erro ao guardar token FCM: $e");
    }
  }

  // --- LOGIN AUTOMÁTICO ---
  Future<void> _checkAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    final lastUserId = prefs.getString(_keyUserId);
    final savedNames = prefs.getStringList(_keyUserNamesList) ?? [];

    setState(() {
      previousUsernames = savedNames;
    });

    if (isLoggedIn && lastUserId != null) {
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(lastUserId)
            .get();

        if (userDoc.exists && mounted) {
          final data = userDoc.data();
          if (data != null) {
            final userData = {...data, 'id': userDoc.id};
            await _guardarToken(userDoc.id); // ✅ Atualiza token ao abrir
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/home', arguments: userData);
              }
            });
            return;
          }
        }
      } catch (e) {
        await prefs.setBool(_keyIsLoggedIn, false);
      }
    }

    setState(() => loading = false);
  }

  // --- LOGIN / REGISTO ---
  Future<void> handleAuth() async {
    setState(() {
      loading = true;
      error = '';
    });

    final nome = nomeController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if ((isRegister && (nome.isEmpty || email.isEmpty || password.isEmpty)) ||
        (!isRegister && (nome.isEmpty || password.isEmpty))) {
      setState(() {
        loading = false;
        error = 'Preenche todos os campos';
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final usersRef = FirebaseFirestore.instance.collection('users');

    try {
      if (isRegister) {
        // --- REGISTO ---
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(email)) {
          setState(() {
            loading = false;
            error = 'Email inválido. Exemplo: nome@gmail.com';
          });
          return;
        }

        final existing = await usersRef.where('email', isEqualTo: email).get();

        if (existing.docs.isNotEmpty) {
          setState(() => error = 'Esse email já está registado');
        } else {
          final docRef = await usersRef.add({
            'nome': nome,
            'email': email,
            'password': password,
            'role': 'user',
            'saldo': 10.0,
            'createdAt': FieldValue.serverTimestamp(),
          });

          final namesList = prefs.getStringList(_keyUserNamesList) ?? [];
          if (!namesList.contains(nome)) {
            namesList.add(nome);
            await prefs.setStringList(_keyUserNamesList, namesList);
          }
          await _secureStorage.write(key: nome, value: password);
          await prefs.setString(_keyUserName, nome);
          await prefs.setString(_keyUserId, docRef.id);
          await prefs.setBool(_keyIsLoggedIn, true);

          await _guardarToken(docRef.id); // ✅ Guarda token após registo

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Conta criada com sucesso!')),
            );
            final userData = {
              'id': docRef.id,
              'nome': nome,
              'email': email,
              'role': 'user',
              'saldo': 10.0,
            };
            Navigator.pushReplacementNamed(context, '/home', arguments: userData);
          }
        }
      } else {
        // --- LOGIN ---
        QuerySnapshot<Map<String, dynamic>> snapshot;

        // Tenta login por email OU nome
        if (isValidEmail(nome)) {
          snapshot = await usersRef
              .where('email', isEqualTo: nome)
              .where('password', isEqualTo: password)
              .limit(1)
              .get();
        } else {
          snapshot = await usersRef
              .where('nome', isEqualTo: nome)
              .where('password', isEqualTo: password)
              .limit(1)
              .get();
        }

        if (snapshot.docs.isNotEmpty) {
          final doc = snapshot.docs.first;
          final user = doc.data();

          await prefs.setBool(_keyIsLoggedIn, true);
          await prefs.setString(_keyUserId, doc.id);
          await prefs.setString(_keyUserName, user['nome']);

          await _guardarToken(doc.id); // ✅ Guarda token ao fazer login

          if (mounted) {
            final userData = user..['id'] = doc.id;
            Navigator.pushReplacementNamed(context, '/home', arguments: userData);
          }
        } else {
          setState(() => error = 'Email/nome ou Palavra-passe incorretos');
        }
      }
    } catch (e, st) {
      print('🔥 ERRO FIREBASE: $e');
      print(st);
      setState(() => error = 'Erro ao comunicar com o servidor.');
    } finally {
      setState(() => loading = false);
    }
  }

  // --- INTERFACE ---
  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isRegister ? 'CRIAR CONTA' : 'LOGIN',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: _gradientStart,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 30),
                        TextField(
                          controller: nomeController,
                          decoration: InputDecoration(
                            labelText: isRegister
                                ? 'Nome de Utilizador'
                                : 'Nome de Utilizador ou Email',
                            prefixIcon: const Icon(Icons.person, color: _primaryTextColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        if (isRegister)
                          TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: const Icon(Icons.email, color: _primaryTextColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        if (isRegister) const SizedBox(height: 15),
                        TextField(
                          controller: passwordController,
                          decoration: InputDecoration(
                            labelText: 'Palavra-passe',
                            prefixIcon: const Icon(Icons.lock, color: _primaryTextColor),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          obscureText: true,
                        ),
                        const SizedBox(height: 25),
                        if (error.isNotEmpty)
                          Text(
                            error,
                            style: const TextStyle(
                                color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: loading ? null : handleAuth,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _gradientStart,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: loading
                                ? const CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 3)
                                : Text(
                              isRegister ? 'REGISTAR' : 'ENTRAR',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isRegister = !isRegister;
                              error = '';
                            });
                          },
                          child: Text(
                            isRegister
                                ? 'Já tens conta? Entrar'
                                : 'Ainda não tens conta? Criar conta',
                            style: const TextStyle(
                                color: _primaryTextColor,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // EMAIL SUPORTE
            Positioned(
              top: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  Text(
                    'Qualquer inconveniente ou parceria?',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 5),
                  SelectableText(
                    'masm.dev6@gmail.com',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // RODAPÉ
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HtmlPage(
                                assetPath: 'assets/docs/sobre.html',
                                title: 'Sobre Nós',
                              ),
                            ),
                          );
                        },
                        child: const Text('Sobre Nós',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ),
                      const Text(" | ",
                          style: TextStyle(color: Colors.white54)),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HtmlPage(
                                assetPath: 'assets/docs/privacidade.html',
                                title: 'Política de Privacidade',
                              ),
                            ),
                          );
                        },
                        child: const Text('Política de Privacidade',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const ResponsibleGamingBanner(),
                  const SizedBox(height: 10),
                  const Text(
                    'Patrocinadores',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/logos/vh.png', height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
