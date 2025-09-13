import 'dart:io';

import 'package:cmandi/core/config/supabase_config.dart';
import 'package:cmandi/data/model/user_model.dart';
import 'package:cmandi/data/repositories/storage_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserRepository {
  final SupabaseClient _supabaseClient = SupabaseConfig.client;

  // Récupérer un utilisateur par ID
  Future<UserModel> getUserById(String userId) async {
    final response = await _supabaseClient
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    return UserModel.fromJson(response);
  }

  // Mettre à jour un utilisateur
  Future<UserModel> updateUser({
    required String id,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    final response = await _supabaseClient
        .from('users')
        .update({
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
        })
        .eq('id', id)
        .select()
        .single();

    if (response == null) {
      throw Exception('Erreur lors de la mise à jour de l’utilisateur');
    }

    return UserModel.fromJson(response);
  }

  Future<UserModel> updateProfileImage(String userId, File imageFile) async {
    try {
      // Upload de l'image
      final StorageRepository storageRepository = StorageRepository();
      final String imageUrl = await storageRepository.uploadProfileImage(
        userId,
        imageFile,
      );

      // Mettre à jour l'URL de l'image de profil dans la table users
      final response = await _supabaseClient
          .from('users')
          .update({'profile_image_url': imageUrl})
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception(
        'Erreur lors de la mise à jour de l\'image de profil: ${e.message}',
      );
    } catch (e) {
      throw Exception('Erreur inattendue: $e');
    }
  }
}
