import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/advertisement_repository.dart';
import 'advertisement_event.dart';
import 'advertisement_state.dart';

class AdvertisementBloc extends Bloc<AdvertisementEvent, AdvertisementState> {
  final AdvertisementRepository _advertisementRepository;

  AdvertisementBloc({required AdvertisementRepository advertisementRepository})
    : _advertisementRepository = advertisementRepository,
      super(AdvertisementInitial()) {
    on<CreateAdvertisementRequested>(_onCreateAdvertisementRequested);
    on<LoadActiveAdvertisementsRequested>(_onLoadActiveAdvertisementsRequested);
    on<LoadDonorAdvertisementsRequested>(_onLoadDonorAdvertisementsRequested);
    on<LoadAdvertisementByIdRequested>(_onLoadAdvertisementByIdRequested);
    on<UpdateAdvertisementRequested>(_onUpdateAdvertisementRequested);
    on<DeleteAdvertisementRequested>(_onDeleteAdvertisementRequested);
    on<IncrementViewCountRequested>(_onIncrementViewCountRequested);
    on<IncrementClickCountRequested>(_onIncrementClickCountRequested);
    on<LoadAdvertisementsByTypeRequested>(_onLoadAdvertisementsByTypeRequested);
    on<LoadAdvertisementsByStatusRequested>(
      _onLoadAdvertisementsByStatusRequested,
    );
  }

  Future<void> _onCreateAdvertisementRequested(
    CreateAdvertisementRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisement = await _advertisementRepository.createAdvertisement(
        event.advertisement,
      );
      emit(AdvertisementCreated(advertisement));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onLoadActiveAdvertisementsRequested(
    LoadActiveAdvertisementsRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisements = await _advertisementRepository
          .getActiveAdvertisements();
      emit(ActiveAdvertisementsLoaded(advertisements));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onLoadDonorAdvertisementsRequested(
    LoadDonorAdvertisementsRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisements = await _advertisementRepository
          .getDonorAdvertisements(event.donorId);
      emit(DonorAdvertisementsLoaded(advertisements));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onLoadAdvertisementByIdRequested(
    LoadAdvertisementByIdRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisement = await _advertisementRepository.getAdvertisementById(
        event.id,
      );
      if (advertisement != null) {
        emit(AdvertisementLoaded(advertisement));
      } else {
        emit(const AdvertisementFailure('Advertisement not found'));
      }
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onUpdateAdvertisementRequested(
    UpdateAdvertisementRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisement = await _advertisementRepository.updateAdvertisement(
        event.advertisement,
      );
      emit(AdvertisementUpdated(advertisement));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onDeleteAdvertisementRequested(
    DeleteAdvertisementRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      await _advertisementRepository.deleteAdvertisement(event.id);
      emit(AdvertisementDeleted(event.id));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onIncrementViewCountRequested(
    IncrementViewCountRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      await _advertisementRepository.incrementViewCount(event.advertisementId);
      emit(ViewCountIncremented(event.advertisementId));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onIncrementClickCountRequested(
    IncrementClickCountRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      await _advertisementRepository.incrementClickCount(event.advertisementId);
      emit(ClickCountIncremented(event.advertisementId));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onLoadAdvertisementsByTypeRequested(
    LoadAdvertisementsByTypeRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisements = await _advertisementRepository
          .getAdvertisementsByType(event.type);
      emit(ActiveAdvertisementsLoaded(advertisements));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }

  Future<void> _onLoadAdvertisementsByStatusRequested(
    LoadAdvertisementsByStatusRequested event,
    Emitter<AdvertisementState> emit,
  ) async {
    try {
      emit(AdvertisementLoading());
      final advertisements = await _advertisementRepository
          .getAdvertisementsByStatus(event.status);
      emit(DonorAdvertisementsLoaded(advertisements));
    } catch (e) {
      emit(AdvertisementFailure(e.toString()));
    }
  }
}
