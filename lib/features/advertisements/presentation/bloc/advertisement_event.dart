import 'package:equatable/equatable.dart';
import '../../../../core/models/advertisement_model.dart';

abstract class AdvertisementEvent extends Equatable {
  const AdvertisementEvent();

  @override
  List<Object?> get props => [];
}

class CreateAdvertisementRequested extends AdvertisementEvent {
  final AdvertisementModel advertisement;

  const CreateAdvertisementRequested(this.advertisement);

  @override
  List<Object?> get props => [advertisement];
}

class LoadActiveAdvertisementsRequested extends AdvertisementEvent {}

class LoadDonorAdvertisementsRequested extends AdvertisementEvent {
  final String donorId;

  const LoadDonorAdvertisementsRequested(this.donorId);

  @override
  List<Object?> get props => [donorId];
}

class LoadAdvertisementByIdRequested extends AdvertisementEvent {
  final String id;

  const LoadAdvertisementByIdRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class UpdateAdvertisementRequested extends AdvertisementEvent {
  final AdvertisementModel advertisement;

  const UpdateAdvertisementRequested(this.advertisement);

  @override
  List<Object?> get props => [advertisement];
}

class DeleteAdvertisementRequested extends AdvertisementEvent {
  final String id;

  const DeleteAdvertisementRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class IncrementViewCountRequested extends AdvertisementEvent {
  final String advertisementId;

  const IncrementViewCountRequested(this.advertisementId);

  @override
  List<Object?> get props => [advertisementId];
}

class IncrementClickCountRequested extends AdvertisementEvent {
  final String advertisementId;

  const IncrementClickCountRequested(this.advertisementId);

  @override
  List<Object?> get props => [advertisementId];
}

class LoadAdvertisementsByTypeRequested extends AdvertisementEvent {
  final String type;

  const LoadAdvertisementsByTypeRequested(this.type);

  @override
  List<Object?> get props => [type];
}

class LoadAdvertisementsByStatusRequested extends AdvertisementEvent {
  final String status;

  const LoadAdvertisementsByStatusRequested(this.status);

  @override
  List<Object?> get props => [status];
}
