import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/login_request.dart';
import '../home/home_page.dart';
import 'login_bloc.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _domainController = TextEditingController();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();

  double _opacity = 0;
  Offset _offset = const Offset(0, 0.1);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _opacity = 1;
        _offset = Offset.zero;
      });
    });
  }

  void _submitLogin(BuildContext context) {
    if (_domainController.text.isEmpty ||
        _userController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos')),
      );
      return;
    }

    final request = LoginRequest(
      domain: _domainController.text.trim(),
      username: _userController.text.trim(),
      password: _passwordController.text.trim(),
    );
    context.read<LoginBloc>().add(LoginSubmitted(request));
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF1A2E3B); // fundo escuro
    const fieldColor = Color(0xFF2E3E4E); // campos discretos
    const textColor = Colors.white;
    const buttonColor = Color(0xFF0078D4);
    const buttonShadow = Color(0xFF005A9E);
    const errorColor = Color(0xFFD83B01);

    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
        }
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 700),
              opacity: _opacity,
              child: AnimatedSlide(
                offset: _offset,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/logo.png', height: 80),
                    const SizedBox(height: 32),
                    Text(
                      'Acesso ao Sistema',
                      style: GoogleFonts.openSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildField(_domainController, 'Domínio', Icons.vpn_key, fieldColor, textColor),
                    const SizedBox(height: 16),
                    _buildField(_userController, 'Usuário', Icons.person, fieldColor, textColor),
                    const SizedBox(height: 16),
                    _buildField(_passwordController, 'Senha', Icons.lock, fieldColor, textColor, obscure: true),
                    const SizedBox(height: 24),
                    BlocBuilder<LoginBloc, LoginState>(
                      builder: (context, state) {
                        if (state is LoginLoading) return const Center(child: CircularProgressIndicator(color: Colors.white));
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _submitLogin(context),
                          child: Ink(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color: buttonColor,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: buttonShadow.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text('Entrar', style: TextStyle(color: Colors.white, fontSize: 16)),
                            ),
                          ),
                        );
                      },
                    ),
                    BlocBuilder<LoginBloc, LoginState>(
                      builder: (context, state) {
                        if (state is LoginFailure) {
                          return const Padding(
                            padding: EdgeInsets.only(top: 16),
                            child: Text('Falha no login', style: TextStyle(color: errorColor)),
                          );
                        }
                        return const SizedBox.shrink();
                      },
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

  Widget _buildField(TextEditingController controller, String label, IconData icon, Color bg, Color textColor,
      {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: textColor),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: bg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
