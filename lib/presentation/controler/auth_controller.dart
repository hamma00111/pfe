import 'dart:convert';
import 'package:cmandi/core/services/local_storage_service.dart';
import 'package:cmandi/data/model/user_model.dart';
import 'package:cmandi/data/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';

class AuthController with ChangeNotifier {
  final AuthRepository _authRepository;
  final CacheService _cacheService = CacheService();

  AuthController(this._authRepository);

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialisation: vérifie si un utilisateur est déjà en cache
  Future<void> initialize() async {
    _isLoading = true;
    await Future.delayed(Duration.zero);
    notifyListeners();

    try {
      await _cacheService.init();
      final userSession = _cacheService.getUserSession();

      if (userSession != null) {
        final userMap = json.decode(userSession);
        _currentUser = UserModel.fromJson(userMap);
      }
    } catch (e) {
      _errorMessage = "Erreur lors du chargement de la session";
      await _cacheService.clearUserSession();
    }

    _isLoading = false;
    notifyListeners();
  }

  // -------------------
  // SIGN UP
  // -------------------
  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String firstName,
    required String lastName,
    required String phone,
    required role,
    String? sex,
    DateTime? dateOfBirth,
  }) async {
    _isLoading = true;
    notifyListeners();

    _errorMessage = await _authRepository.signUp(
      email: email,
      password: password,
      username: username,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      role: role,
      sex: sex,
      dateOfBirth: dateOfBirth,
    );

    _isLoading = false;
    notifyListeners();

    return _errorMessage == null;
  }

  // -------------------
  // SIGN IN
  // -------------------
  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );

      _currentUser = user;

      // Sauvegarde de la session
      await _cacheService.saveUserSession(json.encode(user.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // -------------------
  // SIGN OUT
  // -------------------
  Future<void> signOut() async {
    await _authRepository.signOut();
    _currentUser = null;

    // Nettoyage de la session
    await _cacheService.clearUserSession();

    _isLoading = false;
    notifyListeners();
  }

  // -------------------
  // CLEAR ERROR
  // -------------------
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // -------------------
  // UPDATE PASSWORD
  // -------------------
  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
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
