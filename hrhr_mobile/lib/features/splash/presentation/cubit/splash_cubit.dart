import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/storage_service.dart';
import 'splash_state.dart';

// Route constants are inlined here to avoid a circular import with app_router.dart
// (app_router.dart imports SplashCubit; SplashCubit must not import app_router).
const _kEmployeeHome = '/employee-home';
const _kLogin = '/login';
const _kOnboardingLanguage = '/onboarding/language';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  /// Called by [SplashScreen] when the entrance animation completes.
  /// Reads persisted state synchronously and emits the correct destination.
  void onAnimationComplete() {
    if (isClosed) return;
    final storage = StorageService();
    if (storage.hasSession) {
      emit(SplashNavigate(_kEmployeeHome));
    } else if (storage.isOnboardingDone) {
      emit(SplashNavigate(_kLogin));
    } else {
      emit(SplashNavigate(_kOnboardingLanguage));
    }
  }
}
