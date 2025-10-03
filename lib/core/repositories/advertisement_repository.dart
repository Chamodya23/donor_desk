import '../models/advertisement_model.dart';

abstract class AdvertisementRepository {
  Future<AdvertisementModel> createAdvertisement(
    AdvertisementModel advertisement,
  );
  Future<List<AdvertisementModel>> getActiveAdvertisements();
  Future<List<AdvertisementModel>> getDonorAdvertisements(String donorId);
  Future<AdvertisementModel?> getAdvertisementById(String id);
  Future<AdvertisementModel> updateAdvertisement(
    AdvertisementModel advertisement,
  );
  Future<void> deleteAdvertisement(String id);
  Future<void> incrementViewCount(String advertisementId);
  Future<void> incrementClickCount(String advertisementId);
  Future<List<AdvertisementModel>> getAdvertisementsByType(String type);
  Future<List<AdvertisementModel>> getAdvertisementsByStatus(String status);
}
