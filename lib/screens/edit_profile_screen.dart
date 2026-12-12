import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import '../repositories/user_repository.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/primary_button.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel currentUser;

  const EditProfileScreen({super.key, required this.currentUser});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _telController;
  late TextEditingController _bioController;
  String? _selectedFaculty;
  String? _selectedAcademicYear;
  bool _isLoading = false;

  // Profile photo: kept as separate local state from the rest of the form
  // because the upload persists to Firestore immediately on its own,
  // independent of the "Save Changes" button below.
  late String _profileImgUrl;
  bool _isUploadingPhoto = false;

  final Color tealColor =
      AppColors.primary; // ปรับสี Teal ให้ตรงกับหน้า Register
  final Color bgColor = AppColors.background;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentUser.name);
    _telController = TextEditingController(text: widget.currentUser.tel);
    _bioController = TextEditingController(text: widget.currentUser.bio);
    _selectedFaculty = widget.currentUser.faculty;
    _selectedAcademicYear = widget.currentUser.academicYear;
    _profileImgUrl = widget.currentUser.profileImgUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _telController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        // 🟢 Floating ทำให้ SnackBar ลอยเหนือเนื้อหาปกติ
        behavior: SnackBarBehavior.floating,
        // 🟢 margin คือหัวใจ: ตั้งค่าให้ลอยห่างจากขอบล่าง 100 pixels เพื่อไม่ให้ทับปุ่ม Save
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppColors.danger,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _pickAndUploadProfileImage() async {
    try {
      final XFile? pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (pickedFile == null) return; // User cancelled the picker.

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: L10n.t.cropProfilePhoto,
            toolbarColor: tealColor,
            toolbarWidgetColor: Colors.white,
            cropStyle: CropStyle.circle,
            initAspectRatio: CropAspectRatioPreset.square,
            aspectRatioPresets: const [CropAspectRatioPreset.square],
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: L10n.t.cropProfilePhoto,
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
            aspectRatioPresets: const [CropAspectRatioPreset.square],
            resetAspectRatioEnabled: false,
          ),
        ],
      );
      if (croppedFile == null) return; // User cancelled the cropper.

      if (!mounted) return;
      setState(() => _isUploadingPhoto = true);

      final downloadUrl = await context
          .read<UserRepository>()
          .uploadProfileImage(File(croppedFile.path), widget.currentUser.uid);
      if (!mounted) return;

      await context.read<UserRepository>().updateUser(
            widget.currentUser.copyWith(
              profileImgUrl: downloadUrl,
              updatedAt: DateTime.now(),
            ),
          );

      if (mounted) {
        setState(() {
          _profileImgUrl = downloadUrl;
          _isUploadingPhoto = false;
        });
        _showSuccessSnackBar(L10n.t.profilePhotoUpdated);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        _showErrorSnackBar(L10n.t.profilePhotoUploadFailed);
      }
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      bool isStudent = (_selectedFaculty != null &&
          _selectedFaculty!.isNotEmpty &&
          _selectedAcademicYear != null &&
          _selectedAcademicYear!.isNotEmpty);

      final updatedUser = widget.currentUser.copyWith(
        name: _nameController.text.trim(),
        tel: _telController.text.trim(),
        bio: _bioController.text.trim(),
        faculty: _selectedFaculty,
        academicYear: _selectedAcademicYear,
        isStudent: isStudent,
        profileImgUrl: _profileImgUrl,
        updatedAt: DateTime.now(),
      );

      await context.read<UserRepository>().updateUser(updatedUser);

      if (mounted) {
        _showSuccessSnackBar(L10n.t.profileSaved);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar(L10n.t.errorWithDetail('$e'));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 🟢 ฟังก์ชันสร้าง TextField ให้ตรงกับสไตล์ในรูป
  Widget _buildLabeledTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(label, style: AppText.overlineFor(context)),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.hairline),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType:
                maxLines > 1 ? TextInputType.multiline : TextInputType.text,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon, color: AppColors.inkSecondary, size: 20),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required String hintText,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(label, style: AppText.overlineFor(context)),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.hairline),
          ),
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: (value != null && items.contains(value)) ? value : null,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon, color: AppColors.inkSecondary, size: 20),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
            items: items.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(
                  optionLabel(context, item),
                  style: AppText.body,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: onChanged,
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: AppColors.inkTertiary),
            dropdownColor: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(context.l10n.editProfile),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            customBorder: const CircleBorder(),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.hairline),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppColors.ink, size: 18),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🟢 ส่วนรูปโปรไฟล์
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _isUploadingPhoto
                                ? null
                                : _pickAndUploadProfileImage,
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 4),
                                    boxShadow: AppShadows.lifted,
                                  ),
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: AppColors.primarySoft,
                                    backgroundImage: _profileImgUrl.isNotEmpty
                                        ? NetworkImage(_profileImgUrl)
                                        : null,
                                    child: _profileImgUrl.isEmpty
                                        ? Icon(Icons.person,
                                            size: 50, color: tealColor)
                                        : null,
                                  ),
                                ),
                                if (_isUploadingPhoto)
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.black.withValues(alpha: 0.4),
                                      ),
                                      child: const Center(
                                        child: SizedBox(
                                          width: 32,
                                          height: 32,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      gradient: AppGradients.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2.5),
                                      boxShadow:
                                          AppShadows.glow(AppColors.primary),
                                    ),
                                    child: const Icon(Icons.camera_alt_rounded,
                                        size: 15, color: Colors.white),
                                  ),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _nameController.text.isNotEmpty
                                ? _nameController.text
                                : context.l10n.yourName,
                            style: AppText.title,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 🟢 หัวข้อ Section
                    const Text(
                      'PERSONAL INFO',
                      style: AppText.label,
                    ),
                    const SizedBox(height: 16),

                    // 🟢 ฟอร์มกรอกข้อมูล
                    _buildLabeledTextField(
                      label: context.l10n.displayNameLabel,
                      controller: _nameController,
                      hintText: context.l10n.fullNameHint,
                      icon: Icons.person_outline,
                    ),

                    _buildLabeledTextField(
                      label: context.l10n.bioLabel,
                      controller: _bioController,
                      hintText:
                          context.l10n.bioHint,
                      icon: Icons.info_outline,
                      maxLines: 3,
                    ),

                    _buildLabeledTextField(
                      label: context.l10n.phoneLabel,
                      controller: _telController,
                      hintText: '08X-XXX-XXXX',
                      icon: Icons.phone_iphone_outlined,
                    ),

                    const SizedBox(height: 8),
                    const Text(
                      'STUDENT VERIFICATION',
                      style: AppText.label,
                    ),
                    const SizedBox(height: 16),

                    _buildDropdownField(
                      label: context.l10n.facultyLabel,
                      value: _selectedFaculty,
                      hintText: context.l10n.facultyHint,
                      icon: Icons.school_outlined,
                      items: const [
                        'วิศวกรรมศาสตร์',
                        'วิทยาศาสตร์',
                        'วิทยาการจัดการ',
                        'ศิลปศาสตร์',
                        'ทรัพยากรธรรมชาติ',
                        'เภสัชศาสตร์',
                        'แพทยศาสตร์',
                        'พยาบาลศาสตร์',
                        'ทันตแพทยศาสตร์',
                        'อื่นๆ'
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedFaculty = val),
                    ),

                    _buildDropdownField(
                      label: context.l10n.academicLevelLabel,
                      value: _selectedAcademicYear,
                      hintText: context.l10n.academicLevelHint,
                      icon: Icons.calendar_today_outlined,
                      items: const [
                        'ชั้นปีที่ 1',
                        'ชั้นปีที่ 2',
                        'ชั้นปีที่ 3',
                        'ชั้นปีที่ 4',
                        'ชั้นปีที่ 5+',
                        'ปริญญาโท',
                        'ปริญญาเอก',
                      ],
                      onChanged: (val) =>
                          setState(() => _selectedAcademicYear = val),
                    ),
                  ],
                ),
              ),
            ),

            // 🟢 ปุ่ม Save ที่ล็อคติดขอบล่างเสมอ
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: bgColor,
              ),
              child: PrimaryButton(
                onPressed: _saveProfile,
                isLoading: _isLoading,
                icon: Icons.check_rounded,
                height: 56,
                child: Text(context.l10n.saveChanges),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
