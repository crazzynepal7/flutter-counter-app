import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _showForm = false;
  final _idController = TextEditingController(text: 'eve.holt@reqres.in');
  final _passwordController = TextEditingController(text: 'cityslicka');

  final Color _primaryColor = const Color(0xFF6200EE);
  final Color _bgColor = const Color(0xFF121212);
  final Color _surfaceColor = const Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _showForm ? _buildLoginForm(authProvider) : _buildBiometricLanding(authProvider),
        ),
      ),
    );
  }

  Widget _buildBiometricLanding(AuthProvider auth) {
    return Column(
      key: const ValueKey('biometric'),
      children: [
        _buildHeader(),
        const Spacer(),
        const Text(
          'Sign in with',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 40),
        GestureDetector(
          onTap: () => auth.loginWithBiometrics(),
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12, width: 2),
            ),
            child: Center(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _surfaceColor,
                  border: Border.all(color: _primaryColor.withValues(alpha: 0.3), width: 8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fingerprint, size: 80, color: _primaryColor),
                    const SizedBox(height: 10),
                    const Text('Tap here', style: TextStyle(color: Colors.white, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: OutlinedButton.icon(
            onPressed: () => auth.loginWithGoogle(),
            icon: const FaIcon(FontAwesomeIcons.google, color: Colors.redAccent, size: 18),
            label: const Text('Sign in with Google', style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () => setState(() => _showForm = true),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _surfaceColor,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Login with Counter ID', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(AuthProvider auth) {
    return DefaultTabController(
      length: 2,
      child: Column(
        key: const ValueKey('form'),
        children: [
          _buildHeader(showClose: true),
          TabBar(
            indicatorColor: _primaryColor,
            labelColor: _primaryColor,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'Mobile Number'),
              Tab(text: 'Email Address'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildFormContent(auth, isMobile: true),
                _buildFormContent(auth, isMobile: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContent(AuthProvider auth, {required bool isMobile}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isMobile ? 'Mobile Number' : 'Email Address', style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 10),
          _buildInput(
            controller: _idController, 
            hint: isMobile ? '98XXXXXXXX' : 'example@mail.com',
            keyboardType: isMobile ? TextInputType.phone : TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),
          const Text('PIN/Password', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 10),
          _buildInput(controller: _passwordController, hint: 'Your PIN/Password', isPass: true),
          const SizedBox(height: 15),
          Row(
            children: [
              Checkbox(value: true, onChanged: (v) {}, activeColor: _primaryColor),
              const Text('Remember me', style: TextStyle(color: Colors.white70)),
              const Spacer(),
              const Text('Forgot PIN ?', style: TextStyle(color: Colors.white70)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => auth.login(_idController.text, _passwordController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: auth.status == AuthStatus.authenticating 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('LOGIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 15),
              GestureDetector(
                onTap: () => auth.loginWithBiometrics(),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _surfaceColor, borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.fingerprint, color: _primaryColor, size: 30),
                ),
              )
            ],
          ),
          if (auth.errorMessage != null) ...[
            const SizedBox(height: 20),
            Center(child: Text(auth.errorMessage!, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center)),
          ],
          const SizedBox(height: 20),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => auth.loginWithGoogle(),
              icon: const FaIcon(FontAwesomeIcons.google, color: Colors.redAccent, size: 16),
              label: const Text('Sign in with Google', style: TextStyle(color: Colors.white)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white12)),
            ),
          ),
          const SizedBox(height: 40),
          Center(
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: Text('Register', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader({bool showClose = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(backgroundColor: _primaryColor, radius: 15, child: const Text('C', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 8),
                  const Text('Counter', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
              if (showClose)
                IconButton(
                  onPressed: () => setState(() => _showForm = false),
                  icon: const Icon(Icons.close, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: _surfaceColor),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Welcome', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInput({required TextEditingController controller, required String hint, bool isPass = false, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      obscureText: isPass,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: _surfaceColor,
        suffixIcon: isPass ? const Icon(Icons.visibility_off, color: Colors.white24) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _primaryColor)),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final Color _primaryColor = const Color(0xFF6200EE);
  final Color _bgColor = const Color(0xFF121212);
  final Color _surfaceColor = const Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            const Icon(Icons.person_add_outlined, size: 80, color: Color(0xFF6200EE)),
            const SizedBox(height: 30),
            _buildInput(controller: _emailController, label: 'Email Address', hint: 'eve.holt@reqres.in'),
            const SizedBox(height: 20),
            _buildInput(controller: _passwordController, label: 'Password', hint: 'Choose a password', isPass: true),
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final auth = context.read<AuthProvider>();
                  await auth.register(_emailController.text, _passwordController.text);
                  if (!mounted) return;
                  if (auth.status == AuthStatus.unauthenticated) {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: authProvider.status == AuthStatus.authenticating 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('CREATE ACCOUNT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            
            const SizedBox(height: 20),
            
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.read<AuthProvider>().loginWithGoogle(),
                icon: const FaIcon(FontAwesomeIcons.google, color: Colors.redAccent, size: 18),
                label: const Text('Register with Google', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white12),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),

            if (authProvider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  authProvider.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput({required TextEditingController controller, required String label, required String hint, bool isPass = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          obscureText: isPass,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24),
            filled: true,
            fillColor: _surfaceColor,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: _primaryColor)),
          ),
        ),
      ],
    );
  }
}
