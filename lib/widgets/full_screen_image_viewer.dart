import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import '../l10n/l10n.dart';

/// Full-screen photo viewer: pinch or double-tap to zoom, swipe between
/// images, close with the X or back. Works for both posted listing photos
/// (NetworkImage) and photos being picked for a new post (FileImage).
class FullScreenImageViewer extends StatefulWidget {
  final List<ImageProvider> images;
  final int initialIndex;

  const FullScreenImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  /// Opens the viewer; returns the index the user was looking at when it
  /// closed, so a carousel behind it can follow along.
  static Future<int> show(
    BuildContext context, {
    required List<ImageProvider> images,
    int initialIndex = 0,
  }) async {
    if (images.isEmpty) return initialIndex;
    final index = await Navigator.of(context).push<int>(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => FullScreenImageViewer(
          images: images,
          initialIndex: initialIndex.clamp(0, images.length - 1),
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    return index ?? initialIndex;
  }

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late final PageController _pageController =
      PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop(_index);

  @override
  Widget build(BuildContext context) {
    final count = widget.images.length;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              PhotoViewGallery.builder(
                key: const Key('image-viewer-gallery'),
                pageController: _pageController,
                itemCount: count,
                onPageChanged: (i) => setState(() => _index = i),
                backgroundDecoration: const BoxDecoration(color: Colors.black),
                loadingBuilder: (_, __) => const Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white70),
                ),
                builder: (_, i) => PhotoViewGalleryPageOptions(
                  imageProvider: widget.images[i],
                  minScale: PhotoViewComputedScale.contained,
                  initialScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 4,
                  heroAttributes: null,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_outlined,
                        size: 64, color: Colors.white38),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      IconButton(
                        key: const Key('image-viewer-close'),
                        onPressed: _close,
                        tooltip: context.l10n.close,
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.white, size: 28),
                        style: IconButton.styleFrom(
                            backgroundColor: Colors.black38),
                      ),
                      const Spacer(),
                      if (count > 1)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_index + 1} / $count',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
