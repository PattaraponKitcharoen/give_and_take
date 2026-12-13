import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/edit_listing/edit_listing_cubit.dart';
import '../cubits/edit_listing/edit_listing_state.dart';
import '../cubits/location/location_cubit.dart';
import '../models/place_location.dart';
import '../widgets/pickup_location_tile.dart';
import '../repositories/listing_repository.dart';
import '../repositories/offer_repository.dart';
import '../widgets/listing_mode_toggle.dart';
import '../models/listing_model.dart';
import '../widgets/multi_image_picker.dart';
import '../widgets/ui/primary_button.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';

class EditListingScreen extends StatelessWidget {
  final ListingModel itemData;

  const EditListingScreen({
    super.key,
    required this.itemData,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditListingCubit(
        listingRepository: context.read<ListingRepository>(),
      ),
      child: _EditListingView(itemData: itemData),
    );
  }
}

class _EditListingView extends StatefulWidget {
  final ListingModel itemData;

  const _EditListingView({required this.itemData});

  @override
  State<_EditListingView> createState() => _EditListingViewState();
}

class _EditListingViewState extends State<_EditListingView> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _coinsController;

  // 🟢 เพิ่มตัวแปรสำหรับรับค่าอื่นๆ
  late String _selectedCategory;
  late String _selectedCondition;
  List<PickedImageEntry> _images = [];
  // Pickup point; only changes when the owner taps "ย้ายมาตำแหน่งปัจจุบัน".
  PlaceLocation? _pickup;
  bool _locating = false;
  late bool _isGiveaway;
  bool _checkingMode = false;

  final Color tealColor = AppColors.primary;

  // 🟢 รายการตัวเลือก (สามารถปรับเปลี่ยนให้ตรงกับหน้า Add Item ได้)
  final List<String> _categories = [
    'อุปกรณ์ไอที & แก็ดเจ็ต',
    'แฟชั่น & เครื่องแต่งกาย',
    'เกม & ของเล่น',
    'ของใช้ในบ้าน & เฟอร์นิเจอร์',
    'หนังสือ & เครื่องเขียน',
    'กีฬา & กิจกรรมกลางแจ้ง',
    'สุขภาพ & ความงาม',
    'ดนตรี & ศิลปะ',
    'อุปกรณ์สัตว์เลี้ยง',
    'ยานพาหนะ & อะไหล่',
    'อื่นๆ (Miscellaneous)',
    'ทั่วไป'
  ];

  final List<String> _conditions = [
    'มือหนึ่ง',
    'มือสองสภาพนางฟ้า',
    'มือสองสภาพดี',
    'มือสองเสียหายเล็กน้อย'
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.itemData.title);
    _descController = TextEditingController(text: widget.itemData.description);
    _coinsController = TextEditingController(
        text: widget.itemData.estimatedCoins > 0
            ? widget.itemData.estimatedCoins.toString()
            : '');

    _pickup = widget.itemData.location;
    _isGiveaway = widget.itemData.isGiveaway;
    _selectedCategory = widget.itemData.category;
    if (!_categories.contains(_selectedCategory)) {
      _categories.add(_selectedCategory);
    }

    _selectedCondition = widget.itemData.condition;
    if (!_conditions.contains(_selectedCondition)) {
      _conditions.add(_selectedCondition);
    }

    // Prefer the full images array; fall back to the legacy single
    // thumbnailUrl for listings saved before multi-image upload existed
    // (no camera metadata available for that legacy path).
    _images = widget.itemData.images.isNotEmpty
        ? widget.itemData.images
            .map<PickedImageEntry>((img) =>
                NetworkPickedImage(img.url, isFromCamera: img.isFromCamera))
            .toList()
        : (widget.itemData.thumbnailUrl.isNotEmpty
            ? [NetworkPickedImage(widget.itemData.thumbnailUrl)]
            : []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _coinsController.dispose();
    super.dispose();
  }

  Future<void> _moveToCurrentLocation() async {
    final cubit = context.read<LocationCubit>();
    setState(() => _locating = true);
    await cubit.refresh(askPermission: true);
    if (!mounted) return;
    final here = cubit.state.location;
    setState(() {
      _locating = false;
      if (here != null) _pickup = here;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(here != null
          ? context.l10n.pickupMoved(here.displayName.isNotEmpty
              ? here.displayName
              : context.l10n.currentLocation)
          : context.l10n.locationFailedCheckGps),
      behavior: SnackBarBehavior.floating,
    ));
  }

  /// Switching between trade and giveaway is refused while anyone is
  /// still waiting on this item (an open offer or request), so nobody is
  /// left with a deal for an item that changed under them.
  Future<bool> _canSwitchMode() async {
    try {
      final busy = await context.read<OfferRepository>().hasOpenRequestsOrOffers(
          widget.itemData.listingId, widget.itemData.ownerId);
      if (busy && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.switchModeBlocked),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.danger,
        ));
      }
      return !busy;
    } catch (_) {
      return false;
    }
  }

  Future<void> _onModeChanged(bool giveaway) async {
    if (giveaway == _isGiveaway || _checkingMode) return;
    // Going back to how it was saved needs no check.
    if (giveaway != widget.itemData.isGiveaway) {
      setState(() => _checkingMode = true);
      final ok = await _canSwitchMode();
      if (!mounted) return;
      setState(() => _checkingMode = false);
      if (!ok) return;
    }
    setState(() => _isGiveaway = giveaway);
  }

  Future<void> _updateListing() async {
    final coins = int.tryParse(_coinsController.text.trim()) ?? 0;
    if (!_isGiveaway && coins <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.valueMustBeNumber),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.danger,
      ));
      return;
    }
    // Checked again on save: an offer may have arrived since the toggle.
    if (_isGiveaway != widget.itemData.isGiveaway && !await _canSwitchMode()) {
      return;
    }
    if (!mounted) return;
    final imageInputs = _images
        .map<ListingImageInput>((entry) => switch (entry) {
              LocalPickedImage(:final file, :final isFromCamera) =>
                NewListingImage(file, isFromCamera: isFromCamera),
              NetworkPickedImage(:final url, :final isFromCamera) =>
                ExistingListingImage(url, isFromCamera: isFromCamera),
            })
        .toList();

    context.read<EditListingCubit>().updateListing(
          originalListing: widget.itemData,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _selectedCategory,
          condition: _selectedCondition,
          estimatedCoins: coins,
          isGiveaway: _isGiveaway,
          images: imageInputs,
          location: _pickup,
        );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          FocusScope.of(context).unfocus(), // พับคีย์บอร์ดเมื่อกดพื้นที่ว่าง
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.editItem),
          centerTitle: true,
        ),
        body: BlocListener<EditListingCubit, EditListingState>(
          listener: (context, state) {
            if (state is EditListingSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(context.l10n.savedSuccess),
                behavior: SnackBarBehavior.floating, // สั่งให้ลอยทับ UI
                margin: const EdgeInsets.only(
                    bottom: 20,
                    left: 20,
                    right: 20), // เพิ่มระยะห่างขอบให้ดูสวยขึ้น
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)), // ลบมุมขอบให้มนๆ
                backgroundColor: tealColor,
              ));
              Navigator.pop(context);
            } else if (state is EditListingError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(context.l10n.errorWithDetail(state.message)),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                backgroundColor: AppColors.danger,
              ));
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🟢 SECTION: จัดการรูปภาพ
                Text(context.l10n.photos,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 12),
                MultiImagePickerWidget(
                  images: _images,
                  onChanged: (updated) => setState(() => _images = updated),
                  primaryColor: tealColor,
                ),
                const SizedBox(height: 24),

                // 🟢 SECTION: ข้อมูลพื้นฐาน
                Text(context.l10n.itemName,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  style: AppText.body,
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: 20),

                Text(context.l10n.details,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 8),
                TextField(
                  controller: _descController,
                  maxLines: 4,
                  style: AppText.body,
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: 20),

                // 🟢 SECTION: หมวดหมู่และสภาพ
                Text(context.l10n.category,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.inkTertiary),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      dropdownColor: AppColors.surface,
                      items: _categories.map((String cat) {
                        return DropdownMenuItem<String>(
                            value: cat, child: Text(optionLabel(context, cat), style: AppText.body));
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          setState(() => _selectedCategory = newValue);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Text(context.l10n.condition,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _conditions.map((condition) {
                    bool isSelected = _selectedCondition == condition;
                    return ChoiceChip(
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
                          color: isSelected
                              ? Colors.white
                              : AppColors.inkSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500),
                      showCheckmark: false,
                      shape: StadiumBorder(
                          side: BorderSide(
                              color: isSelected
                                  ? AppColors.ink
                                  : AppColors.hairline)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                Text(context.l10n.postMode,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 8),
                ListingModeToggle(
                  isGiveaway: _isGiveaway,
                  onChanged: _onModeChanged,
                ),
                const SizedBox(height: 20),

                // 🟢 SECTION: ราคา
                if (!_isGiveaway) ...[
                  Text(context.l10n.estimatedValueCoins,
                      style: AppText.label
                          .copyWith(color: AppColors.inkSecondary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _coinsController,
                    keyboardType: TextInputType.number,
                    style: AppText.body,
                    decoration: const InputDecoration(
                      prefixIcon:
                          Icon(Icons.toll_rounded, color: AppColors.gold),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                Text(context.l10n.pickupLocation,
                    style:
                        AppText.label.copyWith(color: AppColors.inkSecondary)),
                const SizedBox(height: 8),
                PickupLocationTile(
                  location: _pickup,
                  loading: _locating,
                  actionLabel: context.l10n.moveToCurrentLocation,
                  onUseCurrent: _moveToCurrentLocation,
                ),
                const SizedBox(height: 40),

                BlocBuilder<EditListingCubit, EditListingState>(
                  builder: (context, state) {
                    final isSubmitting = state is EditListingSubmitting;
                    return PrimaryButton(
                      onPressed: _updateListing,
                      isLoading: isSubmitting,
                      height: 56,
                      child: Text(context.l10n.saveChanges),
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
