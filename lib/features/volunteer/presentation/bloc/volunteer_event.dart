import 'package:equatable/equatable.dart';
import '../../../../core/models/volunteer_model.dart';

abstract class VolunteerEvent extends Equatable {
  const VolunteerEvent();

  @override
  List<Object?> get props => [];
}

class CreateVolunteerApplicationRequested extends VolunteerEvent {
  final VolunteerModel volunteer;

  const CreateVolunteerApplicationRequested({required this.volunteer});

  @override
  List<Object?> get props => [volunteer];
}

class LoadVolunteerApplicationsRequested extends VolunteerEvent {
  final String userId;

  const LoadVolunteerApplicationsRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadAllVolunteerApplicationsRequested extends VolunteerEvent {
  const LoadAllVolunteerApplicationsRequested();
}

class UpdateVolunteerStatusRequested extends VolunteerEvent {
  final String applicationId;
  final String status;

  const UpdateVolunteerStatusRequested({
    required this.applicationId,
    required this.status,
  });

  @override
  List<Object?> get props => [applicationId, status];
}

class UpdateVolunteerApplicationRequested extends VolunteerEvent {
  final VolunteerModel volunteer;

  const UpdateVolunteerApplicationRequested({required this.volunteer});

  @override
  List<Object?> get props => [volunteer];
}

class DeleteVolunteerApplicationRequested extends VolunteerEvent {
  final String applicationId;

  const DeleteVolunteerApplicationRequested({required this.applicationId});

  @override
  List<Object?> get props => [applicationId];
}

class LoadVolunteerStatsRequested extends VolunteerEvent {
  final String userId;

  const LoadVolunteerStatsRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadVolunteersByTypeRequested extends VolunteerEvent {
  final String volunteerType;

  const LoadVolunteersByTypeRequested({required this.volunteerType});

  @override
  List<Object?> get props => [volunteerType];
}

class LoadVolunteersByAreaRequested extends VolunteerEvent {
  final String area;

  const LoadVolunteersByAreaRequested({required this.area});

  @override
  List<Object?> get props => [area];
}
