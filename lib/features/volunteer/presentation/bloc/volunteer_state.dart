import 'package:equatable/equatable.dart';
import '../../../../core/models/volunteer_model.dart';

abstract class VolunteerState extends Equatable {
  const VolunteerState();

  @override
  List<Object?> get props => [];
}

class VolunteerInitial extends VolunteerState {
  const VolunteerInitial();
}

class VolunteerLoading extends VolunteerState {
  const VolunteerLoading();
}

class VolunteerApplicationsLoaded extends VolunteerState {
  final List<VolunteerModel> applications;

  const VolunteerApplicationsLoaded({required this.applications});

  @override
  List<Object?> get props => [applications];
}

class VolunteerApplicationCreated extends VolunteerState {
  final String applicationId;
  final String message;

  const VolunteerApplicationCreated({
    required this.applicationId,
    required this.message,
  });

  @override
  List<Object?> get props => [applicationId, message];
}

class VolunteerApplicationUpdated extends VolunteerState {
  final String message;

  const VolunteerApplicationUpdated({required this.message});

  @override
  List<Object?> get props => [message];
}

class VolunteerStatsLoaded extends VolunteerState {
  final Map<String, dynamic> stats;

  const VolunteerStatsLoaded({required this.stats});

  @override
  List<Object?> get props => [stats];
}

class VolunteersByTypeLoaded extends VolunteerState {
  final List<VolunteerModel> volunteers;

  const VolunteersByTypeLoaded({required this.volunteers});

  @override
  List<Object?> get props => [volunteers];
}

class VolunteersByAreaLoaded extends VolunteerState {
  final List<VolunteerModel> volunteers;

  const VolunteersByAreaLoaded({required this.volunteers});

  @override
  List<Object?> get props => [volunteers];
}

class VolunteerFailure extends VolunteerState {
  final String message;

  const VolunteerFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
