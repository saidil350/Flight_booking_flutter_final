import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

/// Provider untuk mengelola data dan state pengguna
class UserProvider extends ChangeNotifier {
  UserModel _user = UserModel.defaultUser();
  bool _isLoggedIn = true; // Default login untuk demo

  /// Mendapatkan data user saat ini
  UserModel get user => _user;

  /// Status login
  bool get isLoggedIn => _isLoggedIn;

  /// Update data user
  void updateUser(UserModel newUser) {
    _user = newUser;
    notifyListeners();
  }

  /// Update nama user
  void updateName(String name) {
    _user = _user.copyWith(name: name);
    notifyListeners();
  }

  /// Update email user
  void updateEmail(String email) {
    _user = _user.copyWith(email: email);
    notifyListeners();
  }

  /// Update avatar user
  void updateAvatar(String avatarUrl) {
    _user = _user.copyWith(avatarUrl: avatarUrl);
    notifyListeners();
  }

  /// Login user
  void login(UserModel user) {
    _user = user;
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Logout user
  void logout() {
    _isLoggedIn = false;
    _user = UserModel.defaultUser();
    notifyListeners();
  }
}
