import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/profile_models.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Events
// ─────────────────────────────────────────────────────────────────────────────

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested(this.userId, {this.isOwnProfile = false});

  final String userId;
  final bool isOwnProfile;

  @override
  List<Object?> get props => [userId, isOwnProfile];
}

class ProfileMyProfileLoadRequested extends ProfileEvent {
  const ProfileMyProfileLoadRequested();
}

class ProfileTabChanged extends ProfileEvent {
  const ProfileTabChanged(this.tabIndex);

  final int tabIndex;

  @override
  List<Object?> get props => [tabIndex];
}

class ProfileFollowToggled extends ProfileEvent {
  const ProfileFollowToggled();
}

class ProfileExperienceAdded extends ProfileEvent {
  const ProfileExperienceAdded(this.experience);

  final ExperienceModel experience;

  @override
  List<Object?> get props => [experience];
}

class ProfileEducationAdded extends ProfileEvent {
  const ProfileEducationAdded(this.education);

  final EducationModel education;

  @override
  List<Object?> get props => [education];
}

class ProfileSkillAdded extends ProfileEvent {
  const ProfileSkillAdded(this.skill);

  final SkillModel skill;

  @override
  List<Object?> get props => [skill];
}

class ProfileUpdateSaved extends ProfileEvent {
  const ProfileUpdateSaved(this.updatedProfile);

  final ProfileModel updatedProfile;

  @override
  List<Object?> get props => [updatedProfile];
}

// ─────────────────────────────────────────────────────────────────────────────
// States
// ─────────────────────────────────────────────────────────────────────────────

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.profile,
    required this.isOwnProfile,
    this.activeTab = 0,
    this.isSaving = false,
    this.saveSuccess = false,
  });

  final ProfileModel profile;
  final bool isOwnProfile;
  final int activeTab;
  final bool isSaving;
  final bool saveSuccess;

  ProfileLoaded copyWith({
    ProfileModel? profile,
    bool? isOwnProfile,
    int? activeTab,
    bool? isSaving,
    bool? saveSuccess,
  }) =>
      ProfileLoaded(
        profile: profile ?? this.profile,
        isOwnProfile: isOwnProfile ?? this.isOwnProfile,
        activeTab: activeTab ?? this.activeTab,
        isSaving: isSaving ?? this.isSaving,
        saveSuccess: saveSuccess ?? this.saveSuccess,
      );

  @override
  List<Object?> get props => [
        profile,
        isOwnProfile,
        activeTab,
        isSaving,
        saveSuccess,
      ];
}

class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

// ─────────────────────────────────────────────────────────────────────────────
// Bloc
// ─────────────────────────────────────────────────────────────────────────────

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepositoryImpl(),
        super(const ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileMyProfileLoadRequested>(_onMyProfile);
    on<ProfileTabChanged>(_onTabChanged);
    on<ProfileFollowToggled>(_onFollowToggled);
    on<ProfileExperienceAdded>(_onExperienceAdded);
    on<ProfileEducationAdded>(_onEducationAdded);
    on<ProfileSkillAdded>(_onSkillAdded);
    on<ProfileUpdateSaved>(_onUpdateSaved);
  }

  final ProfileRepository _repository;
  String? _currentUserId;

  Future<void> _onLoad(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    try {
      _currentUserId = event.userId;
      final profile = await _repository.getProfile(event.userId);
      emit(ProfileLoaded(profile: profile, isOwnProfile: event.isOwnProfile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onMyProfile(
    ProfileMyProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    try {
      _currentUserId = 'user_mark';
      final profile = await _repository.getMyProfile();
      emit(ProfileLoaded(profile: profile, isOwnProfile: true));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  void _onTabChanged(ProfileTabChanged event, Emitter<ProfileState> emit) {
    final current = state;
    if (current is ProfileLoaded) {
      emit(current.copyWith(activeTab: event.tabIndex));
    }
  }

  Future<void> _onFollowToggled(
    ProfileFollowToggled event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded || _currentUserId == null) return;

    // Optimistic update.
    emit(current.copyWith(
      profile: current.profile.copyWith(
        isFollowing: !current.profile.isFollowing,
      ),
    ));
    try {
      final updated = await _repository.toggleFollow(_currentUserId!);
      emit(current.copyWith(
        profile: updated,
        activeTab: current.activeTab,
      ));
    } catch (_) {
      // Revert on failure.
      emit(current);
    }
  }

  Future<void> _onExperienceAdded(
    ProfileExperienceAdded event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded || _currentUserId == null) return;
    emit(current.copyWith(isSaving: true, saveSuccess: false));
    try {
      final updated =
          await _repository.addExperience(_currentUserId!, event.experience);
      emit(current.copyWith(
        profile: updated,
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (_) {
      emit(current.copyWith(isSaving: false));
    }
  }

  Future<void> _onEducationAdded(
    ProfileEducationAdded event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded || _currentUserId == null) return;
    emit(current.copyWith(isSaving: true, saveSuccess: false));
    try {
      final updated =
          await _repository.addEducation(_currentUserId!, event.education);
      emit(current.copyWith(
        profile: updated,
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (_) {
      emit(current.copyWith(isSaving: false));
    }
  }

  Future<void> _onSkillAdded(
    ProfileSkillAdded event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded || _currentUserId == null) return;
    emit(current.copyWith(isSaving: true, saveSuccess: false));
    try {
      final updated =
          await _repository.addSkill(_currentUserId!, event.skill);
      emit(current.copyWith(
        profile: updated,
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (_) {
      emit(current.copyWith(isSaving: false));
    }
  }

  Future<void> _onUpdateSaved(
    ProfileUpdateSaved event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    emit(current.copyWith(isSaving: true, saveSuccess: false));
    try {
      final updated = await _repository.updateMyProfile(event.updatedProfile);
      emit(current.copyWith(
        profile: updated,
        isSaving: false,
        saveSuccess: true,
      ));
    } catch (_) {
      emit(current.copyWith(isSaving: false));
    }
  }
}
