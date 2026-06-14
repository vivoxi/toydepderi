import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';

class AddEditContactScreen extends ConsumerStatefulWidget {
  final String? contactId;

  /// When true (used by the action-first add flow), saving a *new* contact pops
  /// this screen with the created [Contact] as the result, so the caller can
  /// continue the flow with that contact instead of dropping back to the
  /// dashboard. Has no effect when editing an existing contact.
  final bool returnOnSave;

  const AddEditContactScreen({
    super.key,
    this.contactId,
    this.returnOnSave = false,
  });

  @override
  ConsumerState<AddEditContactScreen> createState() =>
      _AddEditContactScreenState();
}

class _AddEditContactScreenState extends ConsumerState<AddEditContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  ContactType _type = ContactType.customer;
  bool _isFavorite = false;
  bool _isSaving = false;

  /// Loaded when editing an existing contact.
  Contact? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.contactId != null) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    final contacts = await ref.read(allContactsWatchProvider.future);
    final match = contacts.where((c) => c.id == widget.contactId).firstOrNull;
    if (match != null && mounted) {
      setState(() {
        _existing = match;
        _nameController.text = match.name;
        _phoneController.text = match.phone ?? '';
        _noteController.text = match.note ?? '';
        _type = match.type;
        _isFavorite = match.isFavorite;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_existing == null && !ref.read(canAddContactProvider)) {
      await showUpgradeSheet(
        context,
        ref,
        reason: AppLocalizations.of(context)!.upgradeFreeLimitReached,
      );
      return;
    }

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final contact = Contact(
      id: _existing?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      type: _type,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      isFavorite: _isFavorite,
      createdAt: _existing?.createdAt ?? now,
      updatedAt: now,
    );

    await ref.read(contactSaveProvider.notifier).save(contact);

    if (mounted) {
      setState(() => _isSaving = false);
      // In the add flow, hand the created contact back to the caller so it can
      // resume; otherwise just close. A direct Navigator.pop is used (not
      // maybePop), so the canPop:false PopScope guard doesn't intercept it.
      if (widget.returnOnSave && _existing == null) {
        Navigator.of(context).pop(contact);
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _goBack() async {
    if (!await _confirmDiscardIfDirty()) return;
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscardIfDirty() async {
    if (_isSaving || !_hasUnsavedChanges) return true;
    final l = AppLocalizations.of(context)!;
    return ConfirmationDialog.show(
      context,
      title: l.discardTitle,
      body: l.discardBody,
      confirmLabel: l.discardConfirm,
      cancelLabel: l.discardCancel,
    );
  }

  bool get _hasUnsavedChanges {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final note = _noteController.text.trim();
    final existing = _existing;
    if (existing == null) {
      return name.isNotEmpty ||
          phone.isNotEmpty ||
          note.isNotEmpty ||
          _type != ContactType.customer ||
          _isFavorite;
    }

    return name != existing.name ||
        phone != (existing.phone ?? '') ||
        note != (existing.note ?? '') ||
        _type != existing.type ||
        _isFavorite != existing.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isEditing = widget.contactId != null;
    final displayName = _nameController.text.trim();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _goBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                // ── App bar ──────────────────────────────────────────────
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: AppColors.text),
                        tooltip: l.back,
                        onPressed: _goBack,
                      ),
                      Text(
                        isEditing ? l.editContact : l.addContact,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const Spacer(),
                      // Save icon button in header
                      IconButton(
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : const Icon(Icons.check_rounded,
                                color: AppColors.primary),
                        tooltip: l.save,
                        onPressed: _isSaving ? null : _save,
                      ),
                    ],
                  ),
                ),

                // ── Scrollable content ──────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    children: [
                      // ── Avatar ────────────────────────────────────────
                      Center(
                        child: Stack(
                          children: [
                            HspAvatar(
                              name: displayName.isEmpty ? '?' : displayName,
                              size: HspAvatarSize.xl,
                              tone: (_existing?.id ?? 'new').hashCode,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.surfaceSoft,
                                    width: 3,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Name + Phone card ─────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: AppColors.divider, width: 1),
                        ),
                        child: Column(
                          children: [
                            _FieldInput(
                              label: l.fieldLabelFullName,
                              placeholder: 'Ahmet Ataýew',
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? l.fieldRequired
                                  : null,
                              onChanged: (_) => setState(() {}),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Divider(
                                height: 1,
                                color: AppColors.divider,
                              ),
                            ),
                            _FieldInput(
                              label: l.phone.toUpperCase(),
                              placeholder: '+993 6X XX XX XX',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              trailing: const Icon(
                                Icons.contacts_rounded,
                                size: 16,
                                color: AppColors.text3,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Type section ──────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.only(left: 6, bottom: 8),
                        child: Text(
                          l.typeLabel.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text3,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _TypeCard(
                            icon: Icons.person_rounded,
                            label: l.customer,
                            color: AppColors.primary,
                            isSelected: _type == ContactType.customer,
                            onTap: () =>
                                setState(() => _type = ContactType.customer),
                          ),
                          const SizedBox(width: 8),
                          _TypeCard(
                            icon: Icons.account_balance_rounded,
                            label: l.supplier,
                            color: AppColors.info,
                            isSelected: _type == ContactType.supplier,
                            onTap: () =>
                                setState(() => _type = ContactType.supplier),
                          ),
                          const SizedBox(width: 8),
                          _TypeCard(
                            icon: Icons.swap_horiz_rounded,
                            label: l.both,
                            color: AppColors.warningOn,
                            isSelected: _type == ContactType.both,
                            onTap: () =>
                                setState(() => _type = ContactType.both),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ── Favorite toggle card ──────────────────────────
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: AppColors.divider, width: 1),
                        ),
                        child: Row(
                          children: [
                            const HspIconBox(
                              icon: Icons.star_rounded,
                              variant: HspIconBoxVariant.warning,
                              size: 36,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.favorite,
                                    style: AppTextStyles.bodyStrong,
                                  ),
                                  Text(
                                    l.favoriteSubtitle,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _isFavorite = !_isFavorite),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 44,
                                height: 26,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  color: _isFavorite
                                      ? AppColors.primary
                                      : AppColors.divider,
                                ),
                                child: AnimatedAlign(
                                  duration: const Duration(milliseconds: 200),
                                  alignment: _isFavorite
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    margin: const EdgeInsets.all(3),
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(51),
                                          blurRadius: 3,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Note card ─────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: AppColors.divider, width: 1),
                        ),
                        child: _FieldInput(
                          label: l.note.toUpperCase(),
                          placeholder: l.notePlaceholder,
                          controller: _noteController,
                          maxLines: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Sticky save button ──────────────────────────────────────────
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.surfaceSoft.withAlpha(0),
                AppColors.surfaceSoft,
              ],
              stops: const [0.0, 0.2],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withAlpha(120),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l.save,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Field input widget ──────────────────────────────────────────────────────

class _FieldInput extends StatelessWidget {
  final String label;
  final String placeholder;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final Widget? trailing;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const _FieldInput({
    required this.label,
    required this.placeholder,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.trailing,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text3,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                TextFormField(
                  controller: controller,
                  keyboardType: keyboardType,
                  textCapitalization: textCapitalization,
                  maxLines: maxLines,
                  validator: validator,
                  onChanged: onChanged,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text3,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

// ── Type selection card ─────────────────────────────────────────────────────

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surface : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(20),
            border: isSelected ? Border.all(color: color, width: 2) : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withAlpha(25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? color : AppColors.surface,
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: isSelected ? Colors.white : AppColors.text2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.text : AppColors.text2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
