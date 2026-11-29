import 'package:flutter/material.dart';

import '../services/local_store.dart';
import '../theme/app_theme.dart';
import 'calendar_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_isLogin) {
      final valid = LocalStore.instance.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!valid) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('E-mail ou senha incorretos. Crie uma conta primeiro.')),
        );
        return;
      }
    } else {
      LocalStore.instance.register(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CalendarScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned(top: -70, right: -65, child: _Glow(color: AppTheme.pink, size: 220)),
          const Positioned(bottom: -90, left: -80, child: _Glow(color: AppTheme.aqua, size: 250)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppTheme.purple, AppTheme.pink]),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [BoxShadow(color: Color(0x446C4DFF), blurRadius: 24, offset: Offset(0, 10))],
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 24),
                      const Text('Organiza+', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: AppTheme.navy, letterSpacing: -1.5)),
                      const SizedBox(height: 6),
                      const Text('Seu dia em ordem. Sua mente mais leve.', style: TextStyle(fontSize: 17, color: Color(0xFF667085))),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [BoxShadow(color: Color(0x180D163A), blurRadius: 35, offset: Offset(0, 15))],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_isLogin ? 'Bem-vindo de volta!' : 'Crie sua conta', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: AppTheme.navy)),
                              const SizedBox(height: 6),
                              const Text('JAYR CESAR DE SOUZA TERRA  |  RA 1202018', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.purple)),
                              const SizedBox(height: 24),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.alternate_email_rounded)),
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (!text.contains('@') || !text.contains('.')) return 'Digite um e-mail válido.';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _hidePassword,
                                decoration: InputDecoration(
                                  labelText: 'Senha',
                                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                                    icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                  ),
                                ),
                                validator: (value) => (value?.length ?? 0) < 4 ? 'Use pelo menos 4 caracteres.' : null,
                              ),
                              const SizedBox(height: 22),
                              FilledButton.icon(
                                onPressed: _submit,
                                icon: Icon(_isLogin ? Icons.login_rounded : Icons.person_add_alt_1_rounded),
                                label: Text(_isLogin ? 'Entrar' : 'Cadastrar'),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: TextButton(
                                  onPressed: () => setState(() => _isLogin = !_isLogin),
                                  child: Text(_isLogin ? 'Ainda não tem conta? Cadastre-se' : 'Já possui conta? Fazer login'),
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
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.22),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.18), blurRadius: 80, spreadRadius: 30)],
      ),
    );
  }
}
