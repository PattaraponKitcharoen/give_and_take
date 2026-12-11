import 'package:equatable/equatable.dart';

/// One photo of a draft. [path] is the full path of the file on this device.
class DraftImage extends Equatable {
  final String path;
  final bool isFromCamera;

  const DraftImage(this.path, {this.isFromCamera = false});

  @override
  List<Object?> get props => [path, isFromCamera];
}

/// A listing the owner started but has not posted yet. Drafts live only on
/// this device (see DraftRepository); nothing is written to Firestore.
class ListingDraft extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String condition;

  /// The coins field exactly as typed, so a half-filled form comes back as is.
  final String coins;
  final List<DraftImage> images;
  final DateTime updatedAt;

  const ListingDraft({
    required this.id,
    this.title = '',
    this.description = '',
    required this.category,
    required this.condition,
    this.coins = '',
    this.images = const [],
    required this.updatedAt,
  });

  String? get coverPath => images.isEmpty ? null : images.first.path;

  ListingDraft copyWith({List<DraftImage>? images, DateTime? updatedAt}) =>
      ListingDraft(
        id: id,
        title: title,
        description: description,
        category: category,
        condition: condition,
        coins: coins,
        images: images ?? this.images,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  /// Photos are stored by file name only: the app's folder path can change
  /// between app updates on iOS, so the full path is rebuilt on load.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'condition': condition,
        'coins': coins,
        'images': [
          for (final image in images)
            {
              'file': image.path.split('/').last,
              'isFromCamera': image.isFromCamera,
            }
        ],
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  /// [folder] is the draft's own photo folder.
  factory ListingDraft.fromJson(Map<String, dynamic> json, String folder) =>
      ListingDraft(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        condition: json['condition'] as String? ?? '',
        coins: json['coins'] as String? ?? '',
        images: [
          for (final raw in (json['images'] as List? ?? const []))
            DraftImage('$folder/${raw['file']}',
                isFromCamera: raw['isFromCamera'] == true),
        ],
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
            json['updatedAt'] as int? ?? 0),
      );

  @override
  List<Object?> get props =>
      [id, title, description, category, condition, coins, images, updatedAt];
}
