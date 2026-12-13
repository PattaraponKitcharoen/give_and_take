import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/location/location_cubit.dart';
import '../widgets/pickup_location_tile.dart';
import '../cubits/add_post/add_post_cubit.dart';
import '../cubits/add_post/add_post_state.dart';
import '../cubits/listing_estimate/listing_estimate_cubit.dart';
import '../widgets/listing_mode_toggle.dart';
import '../cubits/listing_estimate/listing_estimate_state.dart';
import '../models/listing_estimate.dart';
import '../repositories/ai_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/listing_repository.dart';
import '../cubits/drafts/drafts_cubit.dart';
import '../models/listing_draft.dart';
import '../widgets/multi_image_picker.dart';
import '../widgets/email_verification_dialog.dart';
import '../widgets/ui/primary_button.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_sheet.dart';
import '../widgets/ui/app_dialog.dart';
import '../widgets/ui/coach_tour.dart';
import '../onboarding/tours.dart';
import '../cubits/onboarding/onboarding_cubit.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';

class AddPostScreen extends StatelessWidget {
  /// The draft to continue, or null for a new listing.
  final ListingDraft? draft;

  const AddPostScreen({super.key, this.draft});

  /// Pushes the page, handing over the [DraftsCubit] from [context] (the
  /// pushed route sits outside MainLayout, where that cubit lives).
  static Future<void> open(BuildContext context, {ListingDraft? draft}) {
    final drafts = context.read<DraftsCubit>();
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: drafts,
          child: AddPostScreen(draft: draft),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddPostCubit(
            listingRepository: context.read<ListingRepository>(),
            userRepository: context.read<UserRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => ListingEstimateCubit(
            aiRepository: context.read<AiRepository>(),
          ),
        ),
      ],
      child: _AddPostView(draft: draft),
    );
  }
}

class _AddPostView extends StatefulWidget {
  final ListingDraft? draft;
  const _AddPostView({this.draft});

  @override
  State<_AddPostView> createState() => _AddPostViewState();
}

class _AddPostViewState extends State<_AddPostView> {
  final Color primaryTeal = AppColors.primary;
  final Color bgColor = AppColors.background;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _coinsController = TextEditingController();

  // Empty until the user picks one, so items don't land in a default
  // category by accident.
  String _selectedCategory = '';
  final List<Map<String, dynamic>> _categories = [
    {'name': 'อุปกรณ์ไอที & แก็ดเจ็ต', 'icon': Icons.devices_rounded},
    {'name': 'แฟชั่น & เครื่องแต่งกาย', 'icon': Icons.checkroom_rounded},
    {'name': 'เกม & ของเล่น', 'icon': Icons.sports_esports_rounded},
    {'name': 'ของใช้ในบ้าน & เฟอร์นิเจอร์', 'icon': Icons.chair_rounded},
    {'name': 'หนังสือ & เครื่องเขียน', 'icon': Icons.menu_book_rounded},
    {'name': 'กีฬา & กิจกรรมกลางแจ้ง', 'icon': Icons.sports_basketball_rounded},
    {'name': 'สุขภาพ & ความงาม', 'icon': Icons.health_and_safety_rounded},
    {'name': 'ดนตรี & ศิลปะ', 'icon': Icons.music_note_rounded},
    {'name': 'อุปกรณ์สัตว์เลี้ยง', 'icon': Icons.pets_rounded},
    {'name': 'ยานพาหนะ & อะไหล่', 'icon': Icons.two_wheeler_rounded},
    {'name': 'อื่นๆ (Miscellaneous)', 'icon': Icons.category_rounded},
  ];

  // Empty until the owner picks one (or the AI suggests one).
  String _selectedCondition = '';
  final List<String> _conditions = [
    'มือหนึ่ง',
    'มือสองสภาพนางฟ้า',
    'มือสองสภาพดี',
    'มือสองเสียหายเล็กน้อย'
  ];

  List<PickedImageEntry> _pickedImages = [];

  // "ให้ฟรี": no coin value; people request it and the owner picks.
  bool _isGiveaway = false;

  /// The form as it was when the page opened; leaving with anything
  /// different asks whether to keep it as a draft.
  late String _initialSignature;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    if (draft != null) {
      _titleController.text = draft.title;
      _descriptionController.text = draft.description;
      _coinsController.text = draft.coins;
      if (_categories.any((cat) => cat['name'] == draft.category)) {
        _selectedCategory = draft.category;
      }
      if (_conditions.contains(draft.condition)) {
        _selectedCondition = draft.condition;
      }
      _pickedImages = [
        for (final image in draft.images)
          LocalPickedImage(File(image.path), isFromCamera: image.isFromCamera),
      ];
    }
    _initialSignature = _signature();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Past the page transition.
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (mounted) await maybeRunTour(context, Guide.tourAddPost);
    });
  }

  String _signature() => [
        _titleController.text.trim(),
        _descriptionController.text.trim(),
        _coinsController.text.trim(),
        _selectedCategory,
        _selectedCondition,
        '$_isGiveaway',
        ..._localImageFiles.map((f) => f.path),
      ].join('\u0000');

  bool get _isDirty => _signature() != _initialSignature;

  ListingDraft _currentDraft() => ListingDraft(
        id: widget.draft?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        condition: _selectedCondition,
        coins: _coinsController.text.trim(),
        images: [
          for (final entry in _pickedImages.whereType<LocalPickedImage>())
            DraftImage(entry.file.path, isFromCamera: entry.isFromCamera),
        ],
        updatedAt: DateTime.now(),
      );

  /// Saves the form as a draft and leaves the page.
  Future<void> _saveDraftAndLeave() async {
    FocusScope.of(context).unfocus();
    if (!_isDirty) {
      // Nothing new: an untouched draft is already saved as it is.
      if (widget.draft != null) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(context.l10n.nothingToSave),
            backgroundColor: AppColors.inkSecondary,
            behavior: SnackBarBehavior.floating));
      }
      return;
    }
    final ok = await context.read<DraftsCubit>().save(_currentDraft());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? L10n.t.draftSaved : L10n.t.draftSaveFailed),
        backgroundColor: ok ? primaryTeal : AppColors.danger,
        behavior: SnackBarBehavior.floating));
    if (ok) Navigator.pop(context);
  }

  /// Back pressed with unsaved changes: keep as a draft, throw away, or stay.
  Future<void> _confirmLeave() async {
    FocusScope.of(context).unfocus();
    final editingDraft = widget.draft != null;
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AppDialog(
        icon: Icons.edit_note_rounded,
        title: editingDraft
            ? context.l10n.saveDraftChangesTitle
            : context.l10n.keepAsDraftTitle,
        message: editingDraft
            ? context.l10n.saveDraftChangesMessage
            : context.l10n.keepAsDraftMessage,
        actions: [
          AppDialogButton.primary(
            key: const Key('draft-save'),
            label: editingDraft
                ? context.l10n.saveChanges
                : context.l10n.saveDraft,
            onPressed: () => Navigator.pop(dialogContext, 'save'),
          ),
          AppDialogButton.secondary(
            key: const Key('draft-keep-editing'),
            label: context.l10n.keepEditing,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppDialogButton.quiet(
            key: const Key('draft-discard'),
            label: editingDraft
                ? context.l10n.discardChanges
                : context.l10n.discard,
            color: AppColors.danger,
            onPressed: () => Navigator.pop(dialogContext, 'discard'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'save') {
      await _saveDraftAndLeave();
    } else if (choice == 'discard') {
      Navigator.pop(context);
    }
  }

  void _onBack() {
    if (context.read<AddPostCubit>().state is AddPostSubmitting) return;
    if (_isDirty) {
      _confirmLeave();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _coinsController.dispose();
    super.dispose();
  }

  void _showCategoryPicker() {
    showAppSheet(
      context,
      builder: (context) => SheetFrame(
        title: context.l10n.chooseCategory,
        maxHeightFactor: 0.75,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final cat = _categories[index];
            return SheetOption(
              icon: cat['icon'],
              label: optionLabel(context, cat['name']),
              selected: _selectedCategory == cat['name'],
              onTap: () {
                setState(() => _selectedCategory = cat['name']);
                Navigator.pop(context);
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _submitPost() async {
    bool isVerified = await context.read<AuthRepository>().isEmailVerified();
    if (!mounted) return;

    if (!isVerified) {
      showEmailVerificationDialog(
        context,
        message: context.l10n.verifyEmailToPost,
        themeColor: primaryTeal,
      );
      return;
    }

    // Every listing needs at least one photo.
    if (_pickedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          key: const Key('need-photo-snackbar'),
          content: Text(context.l10n.addPhotoFirst),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating));
      return;
    }

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final coinsText = _coinsController.text.trim();

    if (title.isEmpty ||
        description.isEmpty ||
        (!_isGiveaway && coinsText.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.fillAllInfo),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating));
      return;
    }

    if (_selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.chooseCategoryFirst),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating));
      return;
    }

    if (_selectedCondition.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          key: const Key('need-condition-snackbar'),
          content: Text(context.l10n.chooseConditionFirst),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating));
      return;
    }

    final int? coins = _isGiveaway ? 0 : int.tryParse(coinsText);
    if (coins == null || (!_isGiveaway && coins <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.valueMustBeNumber),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating));
      return;
    }

    final User? firebaseUser = context.read<AuthRepository>().currentUser;
    if (firebaseUser == null) return;

    // All post images are freshly picked here (never an existing Storage
    // URL), so every entry maps to a NewListingImage — order preserved, so
    // index 0 stays the cover photo.
    final imageInputs = _pickedImages
        .whereType<LocalPickedImage>()
        .map<ListingImageInput>((entry) =>
            NewListingImage(entry.file, isFromCamera: entry.isFromCamera))
        .toList();

    context.read<AddPostCubit>().submitPost(
          ownerId: firebaseUser.uid,
          category: _selectedCategory,
          title: title,
          description: description,
          condition: _selectedCondition,
          estimatedCoins: coins,
          isGiveaway: _isGiveaway,
          images: imageInputs,
          // Pickup point = where the user is now (already ~1 km coarse).
          location: context.read<LocationCubit>().state.location,
        );
  }

  List<File> get _localImageFiles => _pickedImages
      .whereType<LocalPickedImage>()
      .map((entry) => entry.file)
      .toList();

  void _requestEstimate() {
    FocusScope.of(context).unfocus();
    // Whatever the owner already typed (brand, age, defects) helps the AI.
    final hint = [
      _titleController.text.trim(),
      _descriptionController.text.trim()
    ].where((t) => t.isNotEmpty).join(' — ');
    context.read<ListingEstimateCubit>().estimate(_localImageFiles, hint: hint);
  }

  /// Fill the form from the AI suggestion. Text the owner already typed is
  /// kept; everything stays editable before posting.
  void _applyEstimate(ListingEstimate estimate) {
    if (_titleController.text.trim().isEmpty && estimate.title.isNotEmpty) {
      _titleController.text = estimate.title;
    }
    if (_descriptionController.text.trim().isEmpty &&
        estimate.description.isNotEmpty) {
      _descriptionController.text = estimate.description;
    }
    if (estimate.hasPrice) {
      _coinsController.text = estimate.coinsSuggested.toString();
    }
    setState(() {
      if (_categories.any((cat) => cat['name'] == estimate.category)) {
        _selectedCategory = estimate.category;
      }
      if (_conditions.contains(estimate.condition)) {
        _selectedCondition = estimate.condition;
      }
    });
  }

  Widget _buildAiAssist() {
    return BlocConsumer<ListingEstimateCubit, ListingEstimateState>(
      listener: (context, state) {
        if (state is ListingEstimateSuccess) {
          _applyEstimate(state.estimate);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(context.l10n.aiFilled),
              backgroundColor: primaryTeal,
              behavior: SnackBarBehavior.floating));
        } else if (state is ListingEstimateError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating));
        }
      },
      builder: (context, state) {
        const aiColor = AppColors.student;
        final aiDecoration = BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F0FB), Color(0xFFE9F5F3)],
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Colors.white),
          boxShadow: AppShadows.raised,
        );
        if (state is ListingEstimateLoading) {
          return Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(16),
            decoration: aiDecoration,
            child: Row(children: [
              const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: aiColor)),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(context.l10n.aiWorking,
                      style: const TextStyle(
                          color: aiColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500))),
            ]),
          );
        }
        if (state is ListingEstimateSuccess) {
          final e = state.estimate;
          final confidence = switch (e.confidence) {
            'high' => context.l10n.confidenceHigh,
            'medium' => context.l10n.confidenceMedium,
            _ => context.l10n.confidenceLow,
          };
          return Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(16),
            decoration: aiDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: AppGradients.of(aiColor),
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.glow(aiColor),
                    ),
                    child: const Icon(Icons.auto_awesome,
                        color: Colors.white, size: 14),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        e.hasPrice
                            ? context.l10n.aiSuggests(
                                e.coinsSuggested, e.coinsMin, e.coinsMax)
                            : context.l10n.aiNoEstimate,
                        style: AppText.label
                            .copyWith(color: aiColor, fontSize: 14.5)),
                  ),
                ]),
                if (e.reason.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(e.reason,
                      style: AppText.caption.copyWith(
                          color: AppColors.inkSecondary, fontSize: 12.5)),
                ],
                const SizedBox(height: 8),
                Row(children: [
                  Text(confidence,
                      style: AppText.caption.copyWith(
                          color: AppColors.inkTertiary, fontSize: 11.5)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _requestEstimate,
                    icon: const Icon(Icons.refresh, size: 16, color: aiColor),
                    label: Text(context.l10n.reEstimate,
                        style: const TextStyle(color: aiColor, fontSize: 12)),
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32)),
                  ),
                ]),
              ],
            ),
          );
        }
        final hasImages = _localImageFiles.isNotEmpty;
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: OutlinedButton.icon(
            onPressed: hasImages ? _requestEstimate : null,
            icon: Icon(Icons.auto_awesome,
                size: 18, color: hasImages ? aiColor : AppColors.inkTertiary),
            label: Text(
                hasImages
                    ? context.l10n.aiHelpFill
                    : context.l10n.addPhotoForAi,
                style: AppText.label.copyWith(
                    fontSize: 14,
                    color: hasImages ? aiColor : AppColors.inkTertiary)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              backgroundColor:
                  hasImages ? AppColors.studentSoft : AppColors.surface,
              side: BorderSide(
                  color: hasImages
                      ? aiColor.withValues(alpha: 0.35)
                      : AppColors.hairline),
            ),
          ),
        );
      },
    );
  }

  void _resetForm() {
    _titleController.clear();
    _descriptionController.clear();
    _coinsController.clear();
    setState(() {
      _selectedCategory = '';
      _selectedCondition = '';
      _pickedImages = [];
    });
    context.read<ListingEstimateCubit>().reset();
  }

  InputDecoration _buildInputDecoration(String hintText, IconData icon) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(icon, color: AppColors.inkSecondary, size: 20),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 24),
      child: Text(
        title.toUpperCase(),
        style: AppText.overlineFor(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // System back and swipe-back go through _onBack as well, so nothing
    // typed is lost without asking.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    // 🟢 3. ครอบ Scaffold ด้วย GestureDetector เพื่อดักจับการแตะพื้นที่ว่าง
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        // เมื่อแตะพื้นที่ว่าง ให้ยกเลิกการโฟกัส (ปิดคีย์บอร์ด)
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.hairline),
              ),
              child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 16, color: AppColors.ink),
                  onPressed: _onBack),
            ),
          ),
          title: Text(
              widget.draft != null ? context.l10n.draft : context.l10n.addItem,
              style: AppText.subtitle),
          actions: [
            TextButton(
              key: const Key('draft-save-action'),
              onPressed: _saveDraftAndLeave,
              child: Text(context.l10n.saveDraftShort,
                  style: AppText.label.copyWith(color: primaryTeal)),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle(context.l10n.photos),
              CoachTarget(
                id: 'post.photos',
                child: MultiImagePickerWidget(
                  images: _pickedImages,
                  onChanged: (updated) {
                    setState(() => _pickedImages = updated);
                    context.read<ListingEstimateCubit>().reset();
                  },
                  primaryColor: primaryTeal,
                ),
              ),
              CoachTarget(id: 'post.ai', child: _buildAiAssist()),
              _buildSectionTitle(context.l10n.postMode),
              ListingModeToggle(
                isGiveaway: _isGiveaway,
                onChanged: (value) => setState(() => _isGiveaway = value),
              ),
              _buildSectionTitle(context.l10n.itemDetails),
              TextField(
                  controller: _titleController,
                  decoration: _buildInputDecoration(
                      context.l10n.itemName, Icons.edit_outlined)),
              const SizedBox(height: 12),
              TextField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: _buildInputDecoration(
                      context.l10n.describeItemHint,
                      Icons.description_outlined)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _showCategoryPicker,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: Row(
                    children: [
                      Icon(
                          _categories.firstWhere(
                              (cat) => cat['name'] == _selectedCategory,
                              orElse: () =>
                                  {'icon': Icons.category_outlined})['icon'],
                          color: _selectedCategory.isEmpty
                              ? AppColors.inkTertiary
                              : primaryTeal,
                          size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(
                        _selectedCategory.isEmpty
                            ? context.l10n.chooseCategory
                            : optionLabel(context, _selectedCategory),
                        key: const Key('category-field'),
                        style: _selectedCategory.isEmpty
                            ? AppText.body
                                .copyWith(color: AppColors.inkTertiary)
                            : AppText.body,
                      )),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.inkTertiary),
                    ],
                  ),
                ),
              ),
              _buildSectionTitle(context.l10n.condition),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _conditions.map((condition) {
                  bool isSelected = _selectedCondition == condition;
                  return ChoiceChip(
                    key: Key('condition-$condition'),
                    label: Text(optionLabel(context, condition)),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCondition = condition);
                      }
                    },
                    selectedColor: AppColors.ink,
                    backgroundColor: AppColors.surface,
                    labelStyle: AppText.label.copyWith(
                        color:
                            isSelected ? Colors.white : AppColors.inkSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500),
                    showCheckmark: false,
                    // 🟢 2. เอา avatar: ที่วาดรูปติ๊กถูกออกไปแล้ว Layout จะได้ไม่ยืดหด
                    shape: StadiumBorder(
                        side: BorderSide(
                            color: isSelected
                                ? AppColors.ink
                                : AppColors.hairline)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 16, color: primaryTeal),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(context.l10n.conditionTip,
                            style: AppText.caption
                                .copyWith(color: AppColors.primaryDark))),
                  ],
                ),
              ),
              if (!_isGiveaway) ...[
                _buildSectionTitle(context.l10n.estimatedValue),
                CoachTarget(
                  id: 'post.value',
                  child: TextField(
                    controller: _coinsController,
                    keyboardType: TextInputType.number,
                    decoration: _buildInputDecoration(
                        context.l10n.estimatedValueCoins,
                        Icons.monetization_on_outlined),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(context.l10n.estimatedValueHint,
                      style: AppText.caption),
                ),
              ],
              _buildSectionTitle(context.l10n.pickupLocation),
              BlocBuilder<LocationCubit, LocationState>(
                builder: (context, loc) => PickupLocationTile(
                  location: loc.location,
                  loading: loc.loading,
                  actionLabel: loc.location == null
                      ? context.l10n.useLocation
                      : context.l10n.update,
                  onUseCurrent: () => context
                      .read<LocationCubit>()
                      .refresh(askPermission: true),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.only(left: 20, right: 20, bottom: 16, top: 8),
            child: BlocConsumer<AddPostCubit, AddPostState>(
              listener: (context, state) {
                if (state is AddPostSuccess) {
                  final draft = widget.draft;
                  if (draft != null) {
                    context.read<DraftsCubit>().delete(draft.id);
                  }
                  _resetForm();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(context.l10n.postedSuccess),
                      backgroundColor: primaryTeal,
                      behavior: SnackBarBehavior.floating));
                  Navigator.pop(context);
                } else if (state is AddPostError) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.danger,
                      behavior: SnackBarBehavior.floating));
                }
              },
              builder: (context, state) {
                final isSubmitting = state is AddPostSubmitting;
                return PrimaryButton(
                  onPressed: _submitPost,
                  isLoading: isSubmitting,
                  icon: Icons.send_rounded,
                  height: 56,
                  child: Text(context.l10n.postItemButton),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
