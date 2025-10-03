import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/request_repository.dart';
import 'request_event.dart';
import 'request_state.dart';

class RequestBloc extends Bloc<RequestEvent, RequestState> {
  final RequestRepository _requestRepository;

  RequestBloc({required RequestRepository requestRepository})
      : _requestRepository = requestRepository,
        super(const RequestInitial()) {
    on<CreateRequestRequested>(_onCreateRequestRequested);
    on<LoadRecipientRequestsRequested>(_onLoadRecipientRequestsRequested);
    on<LoadAllRequestsRequested>(_onLoadAllRequestsRequested);
    on<UpdateRequestStatusRequested>(_onUpdateRequestStatusRequested);
    on<DeleteRequestRequested>(_onDeleteRequestRequested);
    on<LoadRequestStatsRequested>(_onLoadRequestStatsRequested);
  }

  Future<void> _onCreateRequestRequested(
    CreateRequestRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(const RequestLoading());

    try {
      final request = await _requestRepository.createRequest(event.request);
      emit(RequestCreated(request: request));
    } catch (e) {
      emit(RequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRecipientRequestsRequested(
    LoadRecipientRequestsRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(const RequestLoading());

    try {
      final requests = await _requestRepository.getRecipientRequests(event.userId);
      emit(RequestsLoaded(requests: requests));
    } catch (e) {
      emit(RequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadAllRequestsRequested(
    LoadAllRequestsRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(const RequestLoading());

    try {
      final requests = await _requestRepository.getAllRequests();
      emit(RequestsLoaded(requests: requests));
    } catch (e) {
      emit(RequestFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateRequestStatusRequested(
    UpdateRequestStatusRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(const RequestLoading());

    try {
      await _requestRepository.updateRequestStatus(event.requestId, event.status);
      
      // Reload the request to get updated data
      final updatedRequest = await _requestRepository.getRequestById(event.requestId);
      if (updatedRequest != null) {
        emit(RequestUpdated(request: updatedRequest));
      }
    } catch (e) {
      emit(RequestFailure(message: e.toString()));
    }
  }

  Future<void> _onDeleteRequestRequested(
    DeleteRequestRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(const RequestLoading());

    try {
      await _requestRepository.deleteRequest(event.requestId);
      emit(RequestDeleted(requestId: event.requestId));
    } catch (e) {
      emit(RequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRequestStatsRequested(
    LoadRequestStatsRequested event,
    Emitter<RequestState> emit,
  ) async {
    emit(const RequestLoading());

    try {
      final stats = await _requestRepository.getRequestStats(event.userId);
      emit(RequestStatsLoaded(stats: stats));
    } catch (e) {
      emit(RequestFailure(message: e.toString()));
    }
  }
}
