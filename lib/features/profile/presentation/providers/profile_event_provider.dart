import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/profile.dart';

part 'profile_event_provider.g.dart';

@riverpod
class ProfileUpdatedEvent extends _$ProfileUpdatedEvent {
  @override
  Profile? build() {
    return null;
  }

  void notify(Profile updatedProfile) {
    state = updatedProfile;
  }
}
