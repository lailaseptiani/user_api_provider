import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user.
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;

  UserProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  // State
  List<User> _users = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _query = '';
  bool _isDataLoaded = false; // flag cache

  // Getter
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _users.isEmpty && !_isLoading && !hasError;
  bool get isDataLoaded => _isDataLoaded;
  String get query => _query;

  List<User> get filteredUsers {
    if (_query.isEmpty) return _users;
    return _users
        .where(
          (u) =>
              u.name.toLowerCase().contains(_query) ||
              u.email.toLowerCase().contains(_query),
        )
        .toList();
  }

  void setQuery(String value) {
    _query = value.toLowerCase();
    notifyListeners();
  }

  /// Memuat daftar user. Jika data sudah ada dan [force] false,
  /// tidak ada request ke API (memakai cache).
  Future<void> fetchUsers({bool force = false}) async {
    if (_isDataLoaded && !force) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _isDataLoaded = true;
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
      _isDataLoaded = false; // agar "Coba Lagi" bisa fetch ulang
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh paksa: selalu mengambil data baru dari API.
  Future<void> refresh() => fetchUsers(force: true);

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
