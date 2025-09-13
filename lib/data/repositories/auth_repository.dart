import 'package:cmandi/core/config/supabase_config.dart';
import 'package:cmandi/core/constants/user_role.dart';
import 'package:cmandi/data/model/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabaseClient = SupabaseConfig.client;

  Future<String?> signUp({
    required String email,
    required String password,
    required String username,
    required String firstName,
    required String lastName,
    required String phone,
    required UserRole role, // Changé de String à UserRole
    DateTime? dateOfBirth,
    String? sex,
  }) async {
    try {
      final AuthResponse response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
          'phone': phone,
          'role': role.toString(), // Conversion en String
        },
      );

      if (response.user != null) {
        await _supabaseClient.from('users').insert({
          'id': response.user!.id,
          'email': email,
          'username': username,
          'phone': phone,
          'role': role.toString(), // Conversion en String
          'first_name': firstName,
          'last_name': lastName,
          'date_of_birth': dateOfBirth?.toIso8601String(),
          'sex': sex,
          'order_ids': [],
          'created_at': DateTime.now().toIso8601String(),
        });

        return null;
      }
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Une erreur inattendue s\'est produite0';
    }
    return 'Une erreur inattendue s\'est produite1';
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabaseClient.auth
          .signInWithPassword(email: email, password: password);

      final user = response.user;
      if (user == null) {
        throw 'Impossible de se connecter';
      }

      // Récupérer les infos complètes depuis la table 'users'
      final data = await _supabaseClient
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        throw 'Utilisateur non trouvé dans la table users';
      }

      return UserModel.fromJson(data);
    } on AuthException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Une erreur inattendue s\'est produite';
    }
  }

  Future<void> signOut() async {
    await _supabaseClient.auth.signOut();
  }

  UserModel? getCurrentUser() {
    final User? user = _supabaseClient.auth.currentUser;
    if (user != null) {
      // Note: Vous devrez peut-être récupérer les données supplémentaires de l'utilisateur depuis la table 'users'
      // Pour l'instant, on retourne un UserModel avec les données de base
      return UserModel(
        id: user.id,
        email: user.email ?? '',
        username:
            '', // Vous devrez récupérer ces données depuis la table 'users'
        phone: '',
        role: UserRole.client,
        firstName: '',
        lastName: '',
      );
    }
    return null;
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // D'abord, vérifier le mot de passe actuel en se reconnectant
      final response = await _supabaseClient.auth.signInWithPassword(
        email: _supabaseClient.auth.currentUser!.email!,
        password: currentPassword,
      );

      if (response.user != null) {
        // Si le mot de passe actuel est correct, mettre à jour vers le nouveau mot de passe
        await _supabaseClient.auth.updateUser(
          UserAttributes(password: newPassword),
        );
      } else {
        throw Exception('Le mot de passe actuel est incorrect');
      }
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du mot de passe');
    }
  }
}
