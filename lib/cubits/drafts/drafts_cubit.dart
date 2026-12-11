import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/listing_draft.dart';
import '../../repositories/draft_repository.dart';
import 'drafts_state.dart';

/// The signed-in user's unposted listings, kept on this device.
class DraftsCubit extends Cubit<DraftsState> {
  DraftsCubit({
    required DraftRepository draftRepository,
    required String userId,
  })  : _repository = draftRepository,
        _userId = userId,
        super(const DraftsState());

  final DraftRepository _repository;
  final String _userId;

  Future<void> load() async {
    try {
      final drafts = await _repository.loadDrafts(_userId);
      if (!isClosed) emit(DraftsState(drafts: drafts, loaded: true));
    } catch (_) {
      if (!isClosed) emit(const DraftsState(loaded: true));
    }
  }

  /// Returns false if the draft could not be written (e.g. disk full).
  Future<bool> save(ListingDraft draft) async {
    try {
      final saved = await _repository.saveDraft(_userId, draft);
      final drafts = [
        saved,
        ...state.drafts.where((d) => d.id != draft.id),
      ];
      if (!isClosed) emit(DraftsState(drafts: drafts, loaded: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> delete(String draftId) async {
    if (!isClosed) {
      emit(DraftsState(
          drafts: state.drafts.where((d) => d.id != draftId).toList(),
          loaded: true));
    }
    try {
      await _repository.deleteDraft(_userId, draftId);
    } catch (_) {
      // Already gone from the list; a stray file is harmless.
    }
  }
}
