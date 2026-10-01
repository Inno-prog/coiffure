import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';

import '../../widgets/top_bar_actions.dart';

class BarberStylesScreen extends StatelessWidget {
  final VoidCallback? onNotificationTap;

  const BarberStylesScreen({
    super.key,
    this.onNotificationTap,
  });

  /// Hauteur de carte adaptée à la largeur de l'écran pour éviter
  /// les débordements sur petits écrans comme sur tablettes.
  static double _gridItemHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final itemWidth = (width - 32 /* padding */ - 16 /* spacing */) / 2;
    // Ratio largeur/hauteur de 0.68 : la zone image garde ~60% de la carte.
    return (itemWidth / 0.68).clamp(200.0, 320.0);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final styles = provider.stylesForBarber(provider.currentUser!.id);

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Mes Coiffures', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: [
          TopBarActions(
            onNotificationTap: onNotificationTap,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStyleDialog(context),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nouvelle coiffure',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: styles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_library_outlined, size: 64, color: kTextMutedColor),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucune coiffure publiée',
                    style: TextStyle(color: kTextSecondaryColor, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ajoutez vos premières créations',
                    style: TextStyle(color: kTextMutedColor, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddStyleDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter une coiffure'),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                // Hauteur fixe : la carte ne peut plus déborder, quelle que soit
                // la taille de l'image ou la longueur du texte.
                mainAxisExtent: _gridItemHeight(context),
              ),
              itemCount: styles.length,
              itemBuilder: (context, index) {
                final style = styles[index];
                return _StyleCard(style: style);
              },
            ),
    );
  }

  void _showAddStyleDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddStyleBottomSheet(),
    );
  }
}

class _StyleCard extends StatelessWidget {
  final HaircutStyle style;
  
  const _StyleCard({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: kShadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // mainAxisSize.min : la zone texte prend uniquement la place
        // nécessaire, l'image occupe le reste. Aucun débordement possible.
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox.expand(
                    child: StyleImage(
                      imageUrl: style.imageUrl,
                      isLocalPath: style.isLocalPath,
                    ),
                  ),
                ),
                // Actions
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: kShadowColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _showEditDialog(context, style),
                          icon: const Icon(Icons.edit, color: kPrimaryColor, size: 18),
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                        IconButton(
                          onPressed: () => _showDeleteDialog(context, style),
                          icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Détails
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  style.name,
                  style: const TextStyle(
                    color: kTextPrimaryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  style.description,
                  style: const TextStyle(
                    color: kTextSecondaryColor,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Le prix peut être très long (ex: 1 500 000 FCFA) :
                // FittedBox le réduit au lieu de déborder.
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${style.price.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, HaircutStyle style) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddStyleBottomSheet(existingStyle: style),
    );
  }

  void _showDeleteDialog(BuildContext context, HaircutStyle style) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('Supprimer la coiffure', style: TextStyle(color: kTextPrimaryColor)),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer "${style.name}" ?',
          style: const TextStyle(color: kTextSecondaryColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: kTextSecondaryColor)),
          ),
          TextButton(
            onPressed: () {
              context.read<AppProvider>().deleteHaircutStyle(style.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Coiffure supprimée'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AddStyleBottomSheet extends StatefulWidget {
  final HaircutStyle? existingStyle;
  
  const _AddStyleBottomSheet({this.existingStyle});

  @override
  State<_AddStyleBottomSheet> createState() => _AddStyleBottomSheetState();
}

class _AddStyleBottomSheetState extends State<_AddStyleBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _selectedImagePath;
  bool _isLocalImage = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingStyle != null) {
      _nameController.text = widget.existingStyle!.name;
      _descriptionController.text = widget.existingStyle!.description;
      _priceController.text = widget.existingStyle!.price.toStringAsFixed(0);
      _imageController.text = widget.existingStyle!.imageUrl;
      _selectedImagePath = widget.existingStyle!.imageUrl;
      _isLocalImage = widget.existingStyle!.isLocalPath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  void _saveStyle() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AppProvider>();
    final price = double.tryParse(_priceController.text) ?? 0;
    final imageUrl = _selectedImagePath ?? _imageController.text.trim();

    if (widget.existingStyle != null) {
      // Modification
      final updatedStyle = widget.existingStyle!.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        imageUrl: imageUrl,
        isLocalPath: _isLocalImage,
      );
      provider.updateHaircutStyle(updatedStyle);
    } else {
      // Création
      final style = HaircutStyle(
        id: 'style_${DateTime.now().millisecondsSinceEpoch}',
        barberId: provider.currentUser!.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        imageUrl: imageUrl,
        isLocalPath: _isLocalImage,
      );
      provider.addHaircutStyle(style);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.existingStyle != null ? 'Coiffure modifiée' : 'Coiffure ajoutée'),
        backgroundColor: kPrimaryColor,
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
        _isLocalImage = true;
        _imageController.clear();
      });
    }
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImagePath = image.path;
        _isLocalImage = true;
        _imageController.clear();
      });
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('Sélectionner une image', style: TextStyle(color: kTextPrimaryColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: kPrimaryColor),
              title: const Text('Galerie', style: TextStyle(color: kTextPrimaryColor)),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: kPrimaryColor),
              title: const Text('Caméra', style: TextStyle(color: kTextPrimaryColor)),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromCamera();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Padding(
      // Laisse la place au clavier virtuel sans rogner la feuille.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: media.size.height * 0.92,
        ),
        decoration: const BoxDecoration(
          color: kCardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                media.size.width < 360 ? 16 : 20,
                16,
                media.size.width < 360 ? 16 : 20,
                20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kBorderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              Text(
                widget.existingStyle != null ? 'Modifier la coiffure' : 'Ajouter une coiffure',
                style: const TextStyle(
                  color: kTextPrimaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              
                  _buildField(
                    'Nom de la coiffure',
                    _nameController,
                    Icons.content_cut,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    'Description',
                    _descriptionController,
                    Icons.description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    'Prix (FCFA)',
                    _priceController,
                    Icons.attach_money,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
              
              // Section image
                  const Text(
                    'Photo de la coiffure',
                    style: TextStyle(
                      color: kTextPrimaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Aperçu de l'image (ratio fixe, jamais de hauteur figée)
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Container(
                      width: double.infinity,
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kBorderColor),
                ),
                child: _selectedImagePath != null
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox.expand(
                              child: StyleImage(
                                imageUrl: _selectedImagePath!,
                                isLocalPath: _isLocalImage,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _selectedImagePath = null;
                                _isLocalImage = false;
                              }),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: kTextPrimaryColor, size: 16),
                              ),
                            ),
                          ),
                        ],
                      )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.photo_library_outlined,
                              size: 40,
                              color: kTextMutedColor,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Aucune image sélectionnée',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: kTextSecondaryColor),
                            ),
                          ],
                        ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Boutons de sélection d'image
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _showImageSourceDialog,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: kPrimaryColor),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.add_a_photo, color: kPrimaryColor, size: 18),
                      label: const Text(
                        'Sélectionner',
                        style: TextStyle(color: kPrimaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // URL alternative
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: const Text(
                      'Ou utiliser une URL',
                      style: TextStyle(color: kTextSecondaryColor, fontSize: 14),
                    ),
                    iconColor: kTextSecondaryColor,
                    collapsedIconColor: kTextSecondaryColor,
                    children: [
                      _buildField('URL de l\'image', _imageController, Icons.link),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: kTextMutedColor),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'Annuler',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: kTextSecondaryColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveStyle,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            widget.existingStyle != null ? 'Modifier' : 'Ajouter',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kPrimaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: kTextPrimaryColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kTextSecondaryColor),
        prefixIcon: Icon(icon, color: kPrimaryColor),
        filled: true,
        fillColor: kPrimaryColor.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimaryColor),
        ),
      ),
      validator: (v) {
        if (label == 'URL de l\'image') {
          // L'URL n'est pas requise si une image locale est sélectionnée
          return null;
        }
        return (v == null || v.trim().isEmpty) ? 'Champ requis' : null;
      },
      onChanged: (value) {
        if (label == 'URL de l\'image' && value.isNotEmpty) {
          setState(() {
            _selectedImagePath = value;
            _isLocalImage = false;
          });
        }
      },
    );
  }
}