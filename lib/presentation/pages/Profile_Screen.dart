import 'dart:io';

import 'package:cmandi/data/model/user_model.dart';
import 'package:cmandi/presentation/controler/auth_controller.dart';
import 'package:cmandi/presentation/controler/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isInit = true;
  final _formKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  TextEditingController _firstNameController = TextEditingController();
  TextEditingController _lastNameController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _currentPasswordController = TextEditingController();
  TextEditingController _newPasswordController = TextEditingController();
  TextEditingController _confirmPasswordController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final userController = Provider.of<UserController>(
        context,
        listen: false,
      );
      final authController = Provider.of<AuthController>(
        context,
        listen: false,
      );

      // Charger l'utilisateur connecté après la première frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final userId = authController.currentUser?.id;
        if (userId != null) {
          userController.loadCurrentUser(userId);
        }
      });

      _isInit = false;
    }
  }

  // Méthode pour choisir une image depuis la galerie
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });

      // Mettre à jour la photo de profil
      final userController = Provider.of<UserController>(
        context,
        listen: false,
      );
      final success = await userController.updateProfileImage(_selectedImage!);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil mise à jour avec succès'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userController.errorMessage ?? 'Erreur')),
        );
      }
    }
  }

  // Méthode pour prendre une photo avec la caméra
  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });

      // Mettre à jour la photo de profil
      final userController = Provider.of<UserController>(
        context,
        listen: false,
      );
      final success = await userController.updateProfileImage(_selectedImage!);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo de profil mise à jour avec succès'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userController.errorMessage ?? 'Erreur')),
        );
      }
    }
  }

  // Afficher le dialogue de choix de photo
  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Changer la photo de profil'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choisir depuis la galerie'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Prendre une photo'),
                onTap: () {
                  Navigator.of(context).pop();
                  _takePhoto();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Non renseignée';
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showEditProfileDialog(UserModel user) {
    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    _phoneController.text = user.phone ?? '';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier le profil'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(labelText: 'Prénom'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre prénom';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre nom';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final userController = Provider.of<UserController>(
                    context,
                    listen: false,
                  );

                  final success = await userController.updateProfile(
                    firstName: _firstNameController.text,
                    lastName: _lastNameController.text,
                    phone: _phoneController.text.isEmpty
                        ? null
                        : _phoneController.text,
                  );

                  if (success && context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profil mis à jour avec succès'),
                      ),
                    );
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          userController.errorMessage ??
                              'Erreur lors de la mise à jour',
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Changer le mot de passe'),
          content: Form(
            key: _passwordFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _currentPasswordController,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe actuel',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre mot de passe actuel';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _newPasswordController,
                    decoration: const InputDecoration(
                      labelText: 'Nouveau mot de passe',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer un nouveau mot de passe';
                      }
                      if (value.length < 6) {
                        return 'Le mot de passe doit contenir au moins 6 caractères';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: const InputDecoration(
                      labelText: 'Confirmer le nouveau mot de passe',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez confirmer votre mot de passe';
                      }
                      if (value != _newPasswordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_passwordFormKey.currentState!.validate()) {
                  final authController = Provider.of<AuthController>(
                    context,
                    listen: false,
                  );

                  final success = await authController.updatePassword(
                    currentPassword: _currentPasswordController.text,
                    newPassword: _newPasswordController.text,
                  );

                  if (success && context.mounted) {
                    Navigator.of(context).pop();
                    _currentPasswordController.clear();
                    _newPasswordController.clear();
                    _confirmPasswordController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Mot de passe mis à jour avec succès'),
                      ),
                    );
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          authController.errorMessage ??
                              'Erreur lors de la mise à jour',
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userController = Provider.of<UserController>(context);
    final authController = Provider.of<AuthController>(context, listen: false);
    final user = userController.currentUser;

    if (userController.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (userController.errorMessage != null) {
      return Scaffold(body: Center(child: Text(userController.errorMessage!)));
    }

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Utilisateur non trouvé', style: TextStyle(fontSize: 18)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profils'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authController.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/auth');
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Partie supérieure avec les informations utilisateur
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Photo de profil avec option de modification
                  GestureDetector(
                    onTap: _showImagePickerDialog,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: user.profileImageUrl != null
                              ? NetworkImage(user.profileImageUrl!)
                              : const AssetImage('assets/default_avatar.png')
                                    as ImageProvider,
                          child: user.profileImageUrl == null
                              ? const Icon(Icons.person, size: 50)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '${user.firstName} ${user.lastName}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Rôle: ${user.role.toString()}',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 30),

                  // Carte d'informations
                  Card(
                    elevation: 4,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            'Nom complet',
                            '${user.firstName} ${user.lastName}',
                            Icons.person,
                          ),
                          const Divider(),
                          _buildInfoRow('Email', user.email, Icons.email),
                          const Divider(),
                          _buildInfoRow(
                            'Nom d\'utilisateur',
                            user.username,
                            Icons.tag,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            'Téléphone',
                            user.phone ?? 'Non renseigné',
                            Icons.phone,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            'Date de naissance',
                            _formatDate(user.dateOfBirth),
                            Icons.cake,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            'Sexe',
                            user.sex ?? 'Non renseigné',
                            Icons.person_outline,
                          ),
                          const Divider(),
                          _buildInfoRow(
                            'Membre depuis',
                            _formatDate(user.createdAt),
                            Icons.calendar_today,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Boutons
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Modifier le profil'),
                  onPressed: () => _showEditProfileDialog(user),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.lock),
                  label: const Text('Changer le mot de passe'),
                  onPressed: _showChangePasswordDialog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
    );
  }
}/*
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cmandi/data/model/user_model.dart';
import 'package:cmandi/presentation/controler/auth_controller.dart';
import 'package:cmandi/presentation/controler/user_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final userController = Provider.of<UserController>(
        context,
        listen: false,
      );
      final authController = Provider.of<AuthController>(
        context,
        listen: false,
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final userId = authController.currentUser?.id;
        if (userId != null) {
          userController.loadCurrentUser(userId);
        }
      });

      _isInit = false;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Non renseignée';
    return '${date.day}/${date.month}/${date.year}';
  }

  /// --- BottomSheet pour éditer un attribut simple ---
  void _editField(
    BuildContext context,
    String label,
    String currentValue,
    Future<bool> Function(String newValue) onSave,
  ) {
    final controller = TextEditingController(text: currentValue);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Modifier $label",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () async {
                final success = await onSave(controller.text);
                if (success && context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("$label mis à jour avec succès")),
                  );
                }
              },
              child: const Text("Enregistrer"),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  /// --- BottomSheet pour modifier le mot de passe ---
  void _changePassword(BuildContext context) {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final authController = Provider.of<AuthController>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Changer le mot de passe",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: currentPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Mot de passe actuel",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Nouveau mot de passe",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Confirmer le mot de passe",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () async {
                if (newPassCtrl.text != confirmPassCtrl.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Les mots de passe ne correspondent pas"),
                    ),
                  );
                  return;
                }

                final success = await authController.updatePassword(
                  currentPassword: currentPassCtrl.text,
                  newPassword: newPassCtrl.text,
                );

                if (success && context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Mot de passe mis à jour avec succès"),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        authController.errorMessage ??
                            "Erreur lors du changement de mot de passe",
                      ),
                    ),
                  );
                }
              },
              child: const Text("Enregistrer"),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userController = Provider.of<UserController>(context);
    final authController = Provider.of<AuthController>(context, listen: false);
    final user = userController.currentUser;

    if (userController.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (userController.errorMessage != null) {
      return Scaffold(body: Center(child: Text(userController.errorMessage!)));
    }

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Utilisateur non trouvé")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authController.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/auth');
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.person,
                  label: "Nom complet",
                  value: "${user.firstName} ${user.lastName}",
                  onEdit: () => _editField(
                    context,
                    "Nom complet",
                    "${user.firstName} ${user.lastName}",
                    (newValue) => userController.updateProfile(
                      firstName: newValue.split(" ").first,
                      lastName: newValue.split(" ").last,
                    ),
                  ),
                ),
                _buildInfoRow(
                  icon: Icons.email,
                  label: "Email",
                  value: user.email,
                  onEdit: () => _editField(
                    context,
                    "Email",
                    user.email,
                    (newValue) => userController.updateProfile(email: newValue),
                  ),
                ),
                _buildInfoRow(
                  icon: Icons.phone,
                  label: "Téléphone",
                  value: user.phone ?? "Non renseigné",
                  onEdit: () => _editField(
                    context,
                    "Téléphone",
                    user.phone ?? "",
                    (newValue) => userController.updateProfile(phone: newValue),
                  ),
                ),
                _buildInfoRow(
                  icon: Icons.cake,
                  label: "Date de naissance",
                  value: _formatDate(user.dateOfBirth),
                  onEdit: () {
                    // Ici tu pourrais ouvrir un DatePicker
                  },
                ),
                _buildInfoRow(
                  icon: Icons.person_outline,
                  label: "Sexe",
                  value: user.sex ?? "Non renseigné",
                  onEdit: () => _editField(
                    context,
                    "Sexe",
                    user.sex ?? "",
                    (newValue) => userController.updateProfile(sex: newValue),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.lock, color: Colors.white),
                  label: const Text(
                    "Changer le mot de passe",
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () => _changePassword(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onEdit,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      leading: CircleAvatar(
        backgroundColor: Colors.blue.shade50,
        child: Icon(icon, color: Colors.blue.shade700),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(value),
      trailing: IconButton(
        icon: const Icon(Icons.edit, color: Colors.blue),
        onPressed: onEdit,
      ),
    );
  }
}
*/