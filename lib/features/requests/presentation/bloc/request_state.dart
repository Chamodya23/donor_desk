import 'package:equatable/equatable.dart';
import '../../../../core/models/request_model.dart';

abstract class RequestState extends Equatable {
  const RequestState();

  @override
  List<Object?> get props => [];
}

class RequestInitial extends RequestState {
  const RequestInitial();
}

class RequestLoading extends RequestState {
  const RequestLoading();
}

class RequestsLoaded extends RequestState {
  final List<RequestModel> requests;

  const RequestsLoaded({required this.requests});

  @override
  List<Object?> get props => [requests];
}

class RequestCreated extends RequestState {
  final RequestModel request;

  const RequestCreated({required this.request});

  @override
  List<Object?> get props => [request];
}

class RequestUpdated extends RequestState {
  final RequestModel request;

  const RequestUpdated({required this.request});

  @override
  List<Object?> get props => [request];
}

class RequestDeleted extends RequestState {
  final String requestId;

  const RequestDeleted({required this.requestId});

  @override
  List<Object?> get props => [requestId];
}

class RequestStatsLoaded extends RequestState {
  final Map<String, dynamic> stats;

  const RequestStatsLoaded({required this.stats});

  @override
  List<Object?> get props => [stats];
}

class RequestFailure extends RequestState {
  final String message;

  const RequestFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
