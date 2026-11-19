import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/watch_profile.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

/// Reading the database, show nothing yet.
class SessionLoading extends SessionState {
  const SessionLoading();
}

/// First launch: no profile, show onboarding.
class SessionNeedsOnboarding extends SessionState {
  const SessionNeedsOnboarding();
}

class SessionReady extends SessionState {
  final UserProfile profile;

  const SessionReady(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Decides between onboarding and Home, and switches by itself as soon as
/// onboarding saves the profile.
class SessionCubit extends Cubit<SessionState> {
  final WatchProfile watchProfile;
  StreamSubscription<UserProfile?>? _subscription;

  SessionCubit({required this.watchProfile}) : super(const SessionLoading());

  void start() {
    _subscription?.cancel();
    _subscription = watchProfile().listen((profile) {
      emit(
        profile == null
            ? const SessionNeedsOnboarding()
            : SessionReady(profile),
      );
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
