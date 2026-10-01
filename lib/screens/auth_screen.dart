import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  UserRole _role = UserRole.client;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();

    if (_isLogin) {
      final error =
          await provider.login(_emailCtrl.text.trim(), _passCtrl.text);
      if (error == null) {
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        if (!mounted) return;
        setState(() => _error = error);
      }
    } else {
      final error = await provider.register(
          _nameCtrl.text.trim(),
          _emailCtrl.text.trim(),
          _phoneCtrl.text.trim(),
          _passCtrl.text,
          _role);
      if (error == null) {
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        if (!mounted) return;
        setState(() => _error = error);
      }
    }
  }

  Future<void> _continueWithGoogle() async {
    final provider = context.read<AppProvider>();
    final error = await provider.signInWithGoogle(role: _role);

    if (error == null) {
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: kTextPrimaryColor),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(Icons.content_cut, size: 64, color: kPrimaryColor),
                const SizedBox(height: 8),
                const Text('CoiffPro',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor)),
                const SizedBox(height: 32),
                if (!_isLogin) _field(_nameCtrl, 'Nom complet', Icons.person),
                const SizedBox(height: 12),
                _field(_emailCtrl, 'Email', Icons.email, isEmail: true),
                const SizedBox(height: 12),
                if (!_isLogin)
                  _field(_phoneCtrl, 'Téléphone Orange Money', Icons.phone,
                      keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                _field(_passCtrl, 'Mot de passe', Icons.lock, isPassword: true),
                if (!_isLogin) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Je suis :',
                          style: TextStyle(color: kTextSecondaryColor)),
                      const SizedBox(width: 12),
                      Expanded(child: _roleChip('Client', UserRole.client)),
                      const SizedBox(width: 8),
                      Expanded(child: _roleChip('Coiffeur', UserRole.barber)),
                    ],
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(_isLogin ? 'Se connecter' : 'S\'inscrire',
                        style: const TextStyle(
                            fontSize: 16,
                            color: kPrimaryColor,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: Divider(color: kBorderColor)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child:
                          Text('ou', style: TextStyle(color: kTextSecondaryColor)),
                    ),
                    const Expanded(child: Divider(color: kBorderColor)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _continueWithGoogle,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kBorderColor),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.g_mobiledata,
                        color: kTextPrimaryColor, size: 24),
                    label: Text(
                      _isLogin
                          ? 'Continuer avec Google'
                          : 'S\'inscrire avec Google',
                      style: const TextStyle(fontSize: 16, color: kTextPrimaryColor),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isLogin = !_isLogin;
                    _error = null;
                  }),
                  child: Text(
                    _isLogin
                        ? 'Pas de compte ? S\'inscrire'
                        : 'Déjà un compte ? Se connecter',
                    style: const TextStyle(color: kPrimaryColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isPassword = false,
    bool isEmail = false,
    TextInputType? keyboardType,
  }) {
    return _PasswordField(
      controller: ctrl,
      label: label,
      icon: icon,
      isPassword: isPassword,
      isEmail: isEmail,
      keyboardType: keyboardType,
    );
  }

  Widget _roleChip(String label, UserRole role) {
    final selected = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kPrimaryColor : kCardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? kPrimaryColor : kBorderColor,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? kPrimaryColor : kTextPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isPassword;
  final bool isEmail;
  final TextInputType? keyboardType;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.isPassword,
    required this.isEmail,
    this.keyboardType,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword ? _obscureText : false,
      keyboardType: widget.keyboardType ??
          (widget.isEmail ? TextInputType.emailAddress : TextInputType.text),
      style: const TextStyle(color: kTextPrimaryColor),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(color: kTextSecondaryColor),
        prefixIcon: Icon(widget.icon, color: kPrimaryColor),
        filled: true,
        fillColor: kCardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _obscureText
                    ? 'Afficher le mot de passe'
                    : 'Masquer le mot de passe',
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: kPrimaryColor,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              )
            : null,
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
    );
  }
}
