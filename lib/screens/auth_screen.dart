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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();
    String? error;
    
    if (_isLogin) {
      error = provider.login(_emailCtrl.text.trim(), _passCtrl.text);
    } else {
      error = provider.register(
        _nameCtrl.text.trim(), 
        _emailCtrl.text.trim(), 
        _phoneCtrl.text.trim(),
        _passCtrl.text, 
        _role
      );
    }
    
    if (error == null) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() => _error = error);
    }
  }

  void _continueWithGoogle() {
    // Simulation de connexion Google
    final provider = context.read<AppProvider>();
    final error = provider.register(
      'Utilisateur Google', 
      'user@gmail.com', 
      '',
      'google_auth', 
      _isLogin ? UserRole.client : _role
    );
    
    if (error == null) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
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
                icon: const Icon(Icons.arrow_back, color: Colors.white70),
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
                const Icon(Icons.content_cut, size: 64, color: kGoldColor),
                const SizedBox(height: 8),
                const Text(
                  'CoiffPro',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kGoldColor
                  )
                ),
                const SizedBox(height: 32),
                
                if (!_isLogin)
                  _field(_nameCtrl, 'Nom complet', Icons.person),
                const SizedBox(height: 12),
                _field(_emailCtrl, 'Email', Icons.email, isEmail: true),
                const SizedBox(height: 12),
                if (!_isLogin)
                  _field(_phoneCtrl, 'Téléphone Orange Money', Icons.phone, keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                _field(_passCtrl, 'Mot de passe', Icons.lock, isPassword: true),
                
                if (!_isLogin) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('Je suis :', style: TextStyle(color: Colors.white70)),
                      const SizedBox(width: 16),
                      _roleChip('Client', UserRole.client),
                      const SizedBox(width: 8),
                      _roleChip('Coiffeur', UserRole.barber),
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
                      backgroundColor: kGoldColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _isLogin ? 'Se connecter' : 'S\'inscrire',
                      style: const TextStyle(
                        fontSize: 16,
                        color: kPrimaryColor,
                        fontWeight: FontWeight.bold
                      )
                    ),
                  ),
                ),
                
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Colors.white24)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('ou', style: TextStyle(color: Colors.white54)),
                    ),
                    const Expanded(child: Divider(color: Colors.white24)),
                  ],
                ),
                
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _continueWithGoogle,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.g_mobiledata, color: Colors.white, size: 24),
                    label: Text(
                      _isLogin ? 'Continuer avec Google' : 'S\'inscrire avec Google',
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                
                TextButton(
                  onPressed: () => setState(() { 
                    _isLogin = !_isLogin; 
                    _error = null; 
                  }),
                  child: Text(
                    _isLogin ? 'Pas de compte ? S\'inscrire' : 'Déjà un compte ? Se connecter',
                    style: const TextStyle(color: kGoldColor),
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
    IconData icon,
    {bool isPassword = false, bool isEmail = false, TextInputType? keyboardType}
  ) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPassword,
      keyboardType: keyboardType ?? (isEmail ? TextInputType.emailAddress : TextInputType.text),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: kGoldColor),
        filled: true,
        fillColor: kCardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none
        ),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
    );
  }

  Widget _roleChip(String label, UserRole role) {
    final selected = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kGoldColor : kCardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? kPrimaryColor : Colors.white,
            fontWeight: FontWeight.bold
          )
        ),
      ),
    );
  }
}