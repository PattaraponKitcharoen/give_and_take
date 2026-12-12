import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../theme/app_theme.dart';
import 'ui/app_dialog.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';

class StudentVerificationDialog extends StatefulWidget {
  final UserModel user;

  const StudentVerificationDialog({super.key, required this.user});

  @override
  State<StudentVerificationDialog> createState() =>
      _StudentVerificationDialogState();
}

class _StudentVerificationDialogState extends State<StudentVerificationDialog> {
  final Color tealColor = AppColors.primary;
  String? _selectedFaculty;
  String? _selectedAcademicYear;
  bool _isLoading = false;

  final List<String> _faculties = const [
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
  ];

  final List<String> _academicYears = const [
    'ชั้นปีที่ 1',
    'ชั้นปีที่ 2',
    'ชั้นปีที่ 3',
    'ชั้นปีที่ 4',
    'ชั้นปีที่ 5+',
    'ปริญญาโท',
    'ปริญญาเอก',
  ];

  @override
  void initState() {
    super.initState();
    _selectedFaculty = widget.user.faculty;
    _selectedAcademicYear = widget.user.academicYear;
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      bool isStudent = (_selectedFaculty != null &&
          _selectedFaculty!.isNotEmpty &&
          _selectedAcademicYear != null &&
          _selectedAcademicYear!.isNotEmpty);

      final updatedUser = widget.user.copyWith(
        faculty: _selectedFaculty,
        academicYear: _selectedAcademicYear,
        isStudent: isStudent,
        updatedAt: DateTime.now(),
      );

      await context.read<UserRepository>().updateUser(updatedUser);
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.t.profileUpdateFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
            initialValue:
                (value != null && items.contains(value)) ? value : null,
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
    return AppDialog(
      icon: Icons.school_rounded,
      color: AppColors.student,
      title: context.l10n.studentDialogTitle,
      message: context.l10n.studentDialogMessage,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDropdownField(
            label: context.l10n.facultyLabel,
            value: _selectedFaculty,
            hintText: context.l10n.facultyHint,
            icon: Icons.school_outlined,
            items: _faculties,
            onChanged: (val) => setState(() => _selectedFaculty = val),
          ),
          _buildDropdownField(
            label: context.l10n.academicLevelLabel,
            value: _selectedAcademicYear,
            hintText: context.l10n.academicLevelHint,
            icon: Icons.calendar_today_outlined,
            items: _academicYears,
            onChanged: (val) => setState(() => _selectedAcademicYear = val),
          ),
        ],
      ),
      actions: [
        AppDialogButton.primary(
          label: context.l10n.save,
          color: AppColors.primary,
          onPressed: _isLoading ? null : _save,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : Text(context.l10n.save),
        ),
        AppDialogButton.quiet(
          label: context.l10n.skipForNow,
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
