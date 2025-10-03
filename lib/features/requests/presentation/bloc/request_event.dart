import 'package:equatable/equatable.dart';
import '../../../../core/models/request_model.dart';

abstract class RequestEvent extends Equatable {
  const RequestEvent();

  @override
  List<Object?> get props => [];
}

class CreateRequestRequested extends RequestEvent {
  final RequestModel request;

  const CreateRequestRequested({required this.request});

  @override
  List<Object?> get props => [request];
}

class LoadRecipientRequestsRequested extends RequestEvent {
  final String userId;

  const LoadRecipientRequestsRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadAllRequestsRequested extends RequestEvent {
  const LoadAllRequestsRequested();
}

class UpdateRequestStatusRequested extends RequestEvent {
  final String requestId;
  final String status;

  const UpdateRequestStatusRequested({
    required this.requestId,
    required this.status,
  });

  @override
  List<Object?> get props => [requestId, status];
}

class DeleteRequestRequested extends RequestEvent {
  final String requestId;

  const DeleteRequestRequested({required this.requestId});

  @override
  List<Object?> get props => [requestId];
}

class LoadRequestStatsRequested extends RequestEvent {
  final String userId;

  const LoadRequestStatsRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}
