import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/storage_service.dart';
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(OnboardingInitial()) {
    // Pre-load any partially-saved onboarding selections from storage.
    _language = StorageService().language;
    _accountType = StorageService().accountType;
  }

  String? _language;
  String? _accountType;

  String? get language => _language;
  String? get accountType => _accountType;

  /// Record the selected language in memory (no I/O yet).
  void selectLanguage(String lang) => _language = lang;

  /// Record the selected account type in memory (no I/O yet).
  void selectAccountType(String type) => _accountType = type;

  /// Persist the selected language to local storage.
  Future<void> confirmLanguage() async {
    if (_language != null) {
      await StorageService().setLanguage(_language!);
    }
  }

  /// Persist account type + mark onboarding complete, then emit [OnboardingCompleted].
  Future<void> complete() async {
    if (_accountType != null) {
      await StorageService().setAccountType(_accountType!);
    }
    await StorageService().completeOnboarding();
    if (!isClosed) emit(OnboardingCompleted());
  }
}
