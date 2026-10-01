import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

import '../../widgets/top_bar_actions.dart';

class BarberProfileScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;

  const BarberProfileScreen({
    super.key,
    this.onNotificationTap,
  });

  @override
  State<BarberProfileScreen> createState() => _BarberProfileScreenState();
}

class _BarberProfileScreenState extends State<BarberProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isEditing = false;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser!;
    _nameController.text = user.name;
    _emailController.text = user.email;
    _phoneController.text = user.phone ?? '';
    _addressController.text = user.address ?? '';
    _loadStats();
  }

  Future<void> _loadStats() async {
    final provider = context.read<AppProvider>();
    final stats = await provider.getBarberStats();
    if (mounted) {
      setState(() {
        _stats = stats;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AppProvider>();
    final currentUser = provider.currentUser!;
    
    final updatedUser = currentUser.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
    );

    provider.updateProfile(updatedUser);
    setState(() => _isEditing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil mis à jour avec succès'),
        backgroundColor: kPrimaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser!;
    final styles = provider.stylesForBarber(user.id);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Mon Profil', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: [
          TopBarActions(
            onNotificationTap: widget.onNotificationTap,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête profil coiffeur
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [kPrimaryColor, kPrimaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        user.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Coiffeur Professionnel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                   // Statistiques du coiffeur
                   Row(
                     children: [
                       Expanded(
                         child: _buildStat(
                             'Coiffures', '${styles.length}', Colors.white),
                       ),
                       Container(
                           width: 1,
                           height: 40,
                           color: kBorderColor),
                       Expanded(
                         child: _buildStat(
                           'Rendez-vous',
                           '${_stats['totalAppointments'] ?? 0}',
                           Colors.white,
                         ),
                       ),
                       Container(
                           width: 1,
                           height: 40,
                           color: kBorderColor),
                       Expanded(
                         child: _buildStat(
                           'Gains mois',
                           '${(_stats['monthlyEarnings'] ?? 0.0).toStringAsFixed(0)}',
                           Colors.white,
                         ),
                       ),
                     ],
                   ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Informations salon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.store, color: kPrimaryColor, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Informations du salon',
                        style: TextStyle(
                          color: kTextPrimaryColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  _buildInfoTile(
                    'Adresse du salon',
                    user.address ?? 'Non renseignée',
                    Icons.location_on,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoTile(
                    'Téléphone',
                    user.phone ?? 'Non renseigné',
                    Icons.phone,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoTile(
                    'Email',
                    user.email,
                    Icons.email,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Formulaire profil
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Modifier les informations',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: kTextPrimaryColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            if (_isEditing) {
                              _saveProfile();
                            } else {
                              setState(() => _isEditing = true);
                            }
                          },
                          icon: Icon(
                            _isEditing ? Icons.save : Icons.edit,
                            color: kPrimaryColor,
                            size: 18,
                          ),
                          label: Text(
                            _isEditing ? 'Sauvegarder' : 'Modifier',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: kPrimaryColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    _buildField('Nom du salon', _nameController, Icons.store),
                    const SizedBox(height: 16),
                    _buildField('Email', _emailController, Icons.email, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    _buildField('Téléphone', _phoneController, Icons.phone, keyboardType: TextInputType.phone, required: false),
                    const SizedBox(height: 16),
                    _buildField('Adresse du salon', _addressController, Icons.location_on, required: false),
                    
                    if (_isEditing) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() => _isEditing = false);
                                // Réinitialiser les champs
                                _nameController.text = user.name;
                                _emailController.text = user.email;
                                _phoneController.text = user.phone ?? '';
                                _addressController.text = user.address ?? '';
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: kTextMutedColor),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text(
                                'Annuler',
                                style: TextStyle(color: kTextSecondaryColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text(
                                'Sauvegarder',
                                style: TextStyle(
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Actions rapides
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Actions rapides',
                    style: TextStyle(
                      color: kTextPrimaryColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildActionTile(
                    'Ajouter une coiffure',
                    'Publiez une nouvelle création',
                    Icons.add_photo_alternate,
                    () {
                      // Navigation vers ajout coiffure
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fonctionnalité à venir')),
                      );
                    },
                  ),
                  
                  _buildActionTile(
                    'Gérer mes créneaux',
                    'Modifier vos disponibilités',
                    Icons.schedule,
                    () {
                      // Navigation vers gestion créneaux
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fonctionnalité à venir')),
                      );
                    },
                  ),
                  
                  _buildActionTile(
                    'Partager mon profil',
                    'Invitez des clients',
                    Icons.share,
                    () {
                      // Partage profil
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lien de partage copié')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: kPrimaryColor, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kTextSecondaryColor, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kTextPrimaryColor, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: kPrimaryColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: kPrimaryColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(color: kTextPrimaryColor, fontSize: 16),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: kTextSecondaryColor, fontSize: 12),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, color: kTextMutedColor, size: 16),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
      keyboardType: keyboardType,
      style: TextStyle(
        color: _isEditing ? kTextPrimaryColor : kTextSecondaryColor,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: _isEditing ? kTextSecondaryColor : kTextMutedColor,
        ),
        prefixIcon: Icon(
          icon,
          color: _isEditing ? kPrimaryColor : kTextMutedColor,
        ),
        filled: true,
        fillColor: _isEditing ? kPrimaryColor.withOpacity(0.3) : Colors.transparent,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _isEditing ? kBorderColor : Colors.transparent,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor),
        ),
      ),
      validator: required 
          ? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null 
          : null,
    );
  }
}