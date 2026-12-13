import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/place_location.dart';
import '../../models/listing_model.dart';
import '../../repositories/listing_repository.dart';
import 'edit_listing_state.dart';

class EditListingCubit extends Cubit<EditListingState> {
  final ListingRepository _listingRepository;

  EditListingCubit({required ListingRepository listingRepository})
      : _listingRepository = listingRepository,
        super(EditListingInitial());

  Future<void> updateListing({
    required ListingModel originalListing,
    required String title,
    required String description,
    required String category,
    required String condition,
    required int estimatedCoins,
    bool? isGiveaway,
    required List<ListingImageInput> images,
    PlaceLocation? location,
  }) async {
    emit(EditListingSubmitting());
    try {
      final giveaway = isGiveaway ?? originalListing.isGiveaway;
      final updated = originalListing.copyWith(
        type: giveaway ? kListingTypeGiveaway : kListingTypeItem,
        title: title,
        description: description,
        category: category,
        condition: condition,
        estimatedCoins: giveaway ? 0 : estimatedCoins,
        updatedAt: DateTime.now(),
        location: location,
      );

      await _listingRepository.updateListing(updated, images: images);
      emit(EditListingSuccess());
    } catch (e) {
      emit(EditListingError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
