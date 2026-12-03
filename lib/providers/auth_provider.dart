import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/session_storage.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(),
);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.read(apiClientProvider)),
);

class AuthState {
  final User? user;
  final String? selectedLanguage;
  final bool onboardingDone;
  final bool isInitialized;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.selectedLanguage,
    this.onboardingDone = false,
    this.isInitialized = false,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    User? user,
    bool clearUser = false,
    String? selectedLanguage,
    bool? onboardingDone,
    bool? isInitialized,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authService, this._storage) : super(const AuthState());

  final AuthService _authService;
  final SessionStorage _storage;

  Future<void> init() async {
    final user = await _storage.getUser();
    final language = await _storage.getLanguage();
    final onboardingDone = await _storage.isOnboardingDone();
    state = state.copyWith(
      user: user,
      selectedLanguage: language,
      onboardingDone: onboardingDone,
      isInitialized: true,
    );
  }

  Future<void> selectLanguage(String language) async {
    await _storage.saveLanguage(language);
    state = state.copyWith(selectedLanguage: language);
  }

  Future<bool> registerAndSendOtp({
    required String username,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.register(
        username: username,
        email: email,
        password: password,
      );
      await _authService.sendOtp(email: email);
      state = state.copyWith(isLoading: false);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to complete registration. Please try again.',
      );
      return false;
    }
  }

  Future<String?> resendOtp(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final msg = await _authService.sendOtp(email: email);
      state = state.copyWith(isLoading: false);
      return msg;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    }
  }

  Future<bool> verifyOtp({
    required String email,
    required String otp,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authService.verifyOtp(email: email, otp: otp);
      state = state.copyWith(isLoading: false);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _authService.login(email: email, password: password);
      await _storage.saveUser(user);
      state = state.copyWith(user: user, isLoading: false);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  /// Signs in with a local demo user when the mock server is offline/404.
  Future<void> loginDemo({String name = 'Swati', String email = 'swati@cstech.in'}) async {
    final demoUser = User(
      id: '68626f9497757cb741f449b0',
      username: name,
      email: email,
      phone: '9871125588',
    );
    await _storage.saveUser(demoUser);
    state = state.copyWith(user: demoUser, clearError: true, isLoading: false);
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingDone(true);
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> logout() async {
    await _storage.clearUser();
    state = state.copyWith(
      clearUser: true,
      onboardingDone: false,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(authServiceProvider),
    ref.read(sessionStorageProvider),
  );
});
