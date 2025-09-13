import 'dart:io';
import 'package:cmandi/data/model/user_model.dart';
import 'package:cmandi/data/repositories/user_repository.dart';
import 'package:flutter/foundation.dart';

class UserController with ChangeNotifier {
  final UserRepository _userRepository;

  UserController(this._userRepository);

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // -------------------
  // Charger l'utilisateur courant
  // -------------------
  Future<void> loadCurrentUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.getUserById(userId);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // -------------------
  // Mettre à jour le profil
  // -------------------
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.updateUser(
        id: _currentUser!.id,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfileImage(File imageFile) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.updateProfileImage(
        _currentUser!.id,
        imageFile,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
