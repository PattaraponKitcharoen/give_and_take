import 'package:equatable/equatable.dart';

import '../../models/listing_draft.dart';

class DraftsState extends Equatable {
  /// Newest first.
  final List<ListingDraft> drafts;
  final bool loaded;

  const DraftsState({this.drafts = const [], this.loaded = false});

  @override
  List<Object?> get props => [drafts, loaded];
}
