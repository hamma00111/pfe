// data/repositories/storage_repository.dart
import 'dart:io';
import 'package:cmandi/core/config/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  final SupabaseClient _supabaseClient = SupabaseConfig.client;

  Future<String> uploadProfileImage(String userId, File imageFile) async {
    try {
      // Chemin dans le storage : profile_images/user_id/xxx.jpg
      final filePath =
          'profile_images/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Téléverser l'image
      await _supabaseClient.storage
          .from(
            'profile_images',
          ) // Le nom de votre bucket dans Supabase Storage
          .upload(filePath, imageFile);

      // Récupérer l'URL publique
      final String publicUrl = _supabaseClient.storage
          .from('profile_images')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Erreur lors du téléversement de l\'image: $e');
    }
  }

  Future<void> deleteProfileImage(String imageUrl) async {
    try {
      // Extraire le chemin du fichier à partir de l'URL
      // Note: Supabase Storage ne fournit pas une méthode directe pour supprimer par URL publique.
      // Vous devrez peut-être stocker le chemin d'accès dans la table users en plus de l'URL.
      // Pour l'instant, nous allons simplement supposer que nous n'avons pas besoin de supprimer l'ancienne image.
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'image: $e');
    }
  }
}
