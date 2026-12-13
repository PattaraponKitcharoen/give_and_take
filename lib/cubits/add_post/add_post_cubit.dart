import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/place_location.dart';
import '../../models/listing_model.dart';
import '../../repositories/listing_repository.dart';
import '../../repositories/user_repository.dart';
import 'add_post_state.dart';

class AddPostCubit extends Cubit<AddPostState> {
  final ListingRepository _listingRepository;
  final UserRepository _userRepository;

  AddPostCubit({
    required ListingRepository listingRepository,
    required UserRepository userRepository,
  })  : _listingRepository = listingRepository,
        _userRepository = userRepository,
        super(AddPostInitial());

  Future<void> submitPost({
    required String ownerId,
    required String category,
    required String title,
    required String description,
    required String condition,
    required int estimatedCoins,
    bool isGiveaway = false,
    List<ListingImageInput> images = const [],
    PlaceLocation? location,
  }) async {
    emit(AddPostSubmitting());
    try {
      final owner = await _userRepository.getUser(ownerId);

      final listing = ListingModel(
        listingId: '',
        type: isGiveaway ? kListingTypeGiveaway : kListingTypeItem,
        status: 'active',
        category: category,
        ownerId: owner.uid,
        ownerName: owner.name,
        ownerProfileImg: owner.profileImgUrl,
        ownerRatingScores: owner.rating,
        title: title,
        description: description,
        condition: condition,
        // A giveaway has no coin value.
        estimatedCoins: isGiveaway ? 0 : estimatedCoins,
        thumbnailUrl: '',
        images: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        location: location,
      );

      await _listingRepository.createListing(listing, images: images);
      emit(AddPostSuccess());
    } catch (e) {
      emit(AddPostError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
