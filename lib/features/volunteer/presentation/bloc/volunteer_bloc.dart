import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/volunteer_repository.dart';
import 'volunteer_event.dart';
import 'volunteer_state.dart';

class VolunteerBloc extends Bloc<VolunteerEvent, VolunteerState> {
  final VolunteerRepository _volunteerRepository = VolunteerRepository();

  VolunteerBloc() : super(const VolunteerInitial()) {
    on<CreateVolunteerApplicationRequested>(_onCreateVolunteerApplicationRequested);
    on<LoadVolunteerApplicationsRequested>(_onLoadVolunteerApplicationsRequested);
    on<LoadAllVolunteerApplicationsRequested>(_onLoadAllVolunteerApplicationsRequested);
    on<UpdateVolunteerStatusRequested>(_onUpdateVolunteerStatusRequested);
    on<UpdateVolunteerApplicationRequested>(_onUpdateVolunteerApplicationRequested);
    on<DeleteVolunteerApplicationRequested>(_onDeleteVolunteerApplicationRequested);
    on<LoadVolunteerStatsRequested>(_onLoadVolunteerStatsRequested);
    on<LoadVolunteersByTypeRequested>(_onLoadVolunteersByTypeRequested);
    on<LoadVolunteersByAreaRequested>(_onLoadVolunteersByAreaRequested);
  }

  Future<void> _onCreateVolunteerApplicationRequested(
    CreateVolunteerApplicationRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      final applicationId = await _volunteerRepository.createVolunteerApplication(event.volunteer);
      emit(VolunteerApplicationCreated(
        applicationId: applicationId,
        message: 'Volunteer application submitted successfully!',
      ));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerApplicationsRequested(
    LoadVolunteerApplicationsRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      final applications = await _volunteerRepository.getVolunteerApplicationsByUser(event.userId);
      emit(VolunteerApplicationsLoaded(applications: applications));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadAllVolunteerApplicationsRequested(
    LoadAllVolunteerApplicationsRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      final applications = await _volunteerRepository.getAllVolunteerApplications();
      emit(VolunteerApplicationsLoaded(applications: applications));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateVolunteerStatusRequested(
    UpdateVolunteerStatusRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      await _volunteerRepository.updateVolunteerStatus(
        event.applicationId,
        event.status,
      );
      emit(const VolunteerApplicationUpdated(message: 'Volunteer status updated successfully!'));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateVolunteerApplicationRequested(
    UpdateVolunteerApplicationRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      await _volunteerRepository.updateVolunteerApplication(event.volunteer);
      emit(const VolunteerApplicationUpdated(message: 'Volunteer application updated successfully!'));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onDeleteVolunteerApplicationRequested(
    DeleteVolunteerApplicationRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      await _volunteerRepository.deleteVolunteerApplication(event.applicationId);
      emit(const VolunteerApplicationUpdated(message: 'Volunteer application deleted successfully!'));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerStatsRequested(
    LoadVolunteerStatsRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      final stats = await _volunteerRepository.getVolunteerStats(event.userId);
      emit(VolunteerStatsLoaded(stats: stats));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteersByTypeRequested(
    LoadVolunteersByTypeRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      final volunteers = await _volunteerRepository.getVolunteersByType(event.volunteerType);
      emit(VolunteersByTypeLoaded(volunteers: volunteers));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteersByAreaRequested(
    LoadVolunteersByAreaRequested event,
    Emitter<VolunteerState> emit,
  ) async {
    emit(const VolunteerLoading());
    
    try {
      final volunteers = await _volunteerRepository.getVolunteersByArea(event.area);
      emit(VolunteersByAreaLoaded(volunteers: volunteers));
    } catch (e) {
      emit(VolunteerFailure(message: e.toString()));
    }
  }
}
