import 'package:equatable/equatable.dart';
import '../../../../core/models/advertisement_model.dart';

abstract class AdvertisementState extends Equatable {
  const AdvertisementState();

  @override
  List<Object?> get props => [];
}

class AdvertisementInitial extends AdvertisementState {}

class AdvertisementLoading extends AdvertisementState {}

class ActiveAdvertisementsLoaded extends AdvertisementState {
  final List<AdvertisementModel> advertisements;

  const ActiveAdvertisementsLoaded(this.advertisements);

  @override
  List<Object?> get props => [advertisements];
}

class DonorAdvertisementsLoaded extends AdvertisementState {
  final List<AdvertisementModel> advertisements;

  const DonorAdvertisementsLoaded(this.advertisements);

  @override
  List<Object?> get props => [advertisements];
}

class AdvertisementCreated extends AdvertisementState {
  final AdvertisementModel advertisement;

  const AdvertisementCreated(this.advertisement);

  @override
  List<Object?> get props => [advertisement];
}

class AdvertisementUpdated extends AdvertisementState {
  final AdvertisementModel advertisement;

  const AdvertisementUpdated(this.advertisement);

  @override
  List<Object?> get props => [advertisement];
}

class AdvertisementDeleted extends AdvertisementState {
  final String advertisementId;

  const AdvertisementDeleted(this.advertisementId);

  @override
  List<Object?> get props => [advertisementId];
}

class AdvertisementLoaded extends AdvertisementState {
  final AdvertisementModel advertisement;

  const AdvertisementLoaded(this.advertisement);

  @override
  List<Object?> get props => [advertisement];
}

class ViewCountIncremented extends AdvertisementState {
  final String advertisementId;

  const ViewCountIncremented(this.advertisementId);

  @override
  List<Object?> get props => [advertisementId];
}

class ClickCountIncremented extends AdvertisementState {
  final String advertisementId;

  const ClickCountIncremented(this.advertisementId);

  @override
  List<Object?> get props => [advertisementId];
}

class AdvertisementFailure extends AdvertisementState {
  final String message;

  const AdvertisementFailure(this.message);

  @override
  List<Object?> get props => [message];
}
