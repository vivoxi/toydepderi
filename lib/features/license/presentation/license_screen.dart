import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/distribution_channel.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/services/license_exceptions.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/license/presentation/license_provider.dart';

class LicenseScreen extends ConsumerStatefulWidget {
  const LicenseScreen({super.key});

  @override
  ConsumerState<LicenseScreen> createState() => _LicenseScreenState();
}

class _LicenseScreenState extends ConsumerState<LicenseScreen> {
  final _codeController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _activated = false;
  String _boundPhone = '';

  @override
  void dispose() {
    _codeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    final code = _codeController.text.trim();
    final phone = _phoneController.text.trim();
    if (code.isEmpty || phone.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final service = ref.read(licenseServiceProvider);
      final model = await service.activate(code, phone);
      ref.read(licenseProvider.notifier).setLicenseState(model);
      if (mounted) {
        // Show the success screen with the bound phone so the user records it
        // (it's their reinstall-recovery key) before continuing.
        setState(() {
          _activated = true;
          _loading = false;
          _boundPhone = phone;
        });
      }
    } on InvalidActivationCodeException {
      if (mounted) {
        setState(() {
          _error = AppLocalizations.of(context)!.invalidActivationCode;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.licenseActivation,
                      style: AppTextStyles.title,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    if (_activated)
                      _ActivatedBanner(
                        l10n: l10n,
                        phone: _boundPhone,
                        onContinue: () => context.go('/app/dashboard'),
                      )
                    else
                      _LicenseContent(
                        codeController: _codeController,
                        phoneController: _phoneController,
                        loading: _loading,
                        error: _error,
                        onActivate: _activate,
                        l10n: l10n,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Channel-aware license content widget that branches on [DistributionChannel].
class _LicenseContent extends ConsumerWidget {
  final TextEditingController codeController;
  final TextEditingController phoneController;
  final bool loading;
  final String? error;
  final VoidCallback onActivate;
  final AppLocalizations l10n;

  const _LicenseContent({
    required this.codeController,
    required this.phoneController,
    required this.loading,
    required this.error,
    required this.onActivate,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runtimeConfig = ref.watch(runtimeConfigProvider);
    final channel = runtimeConfig.distributionChannel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Channel-specific info text
        if (channel == DistributionChannel.directTm) ...[
          Text(
            l10n.licenseManualPaymentInfo,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
            ),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          // playTmConsumption & globalIap: neutral copy (no purchase CTAs)
          Text(
            l10n.licensePlayInfo,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 20),

        // Activation code input (in all channels)
        TextField(
          controller: codeController,
          decoration: InputDecoration(
            labelText: l10n.activationCode,
            suffixIcon: loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : null,
          ),
          textCapitalization: TextCapitalization.characters,
          onSubmitted: (_) => onActivate(),
        ),
        const SizedBox(height: 12),

        // Phone number: the reinstall-stable binding/recovery key. Re-entering
        // the same code + phone after a reinstall restores the same license.
        TextField(
          controller: phoneController,
          decoration: InputDecoration(
            labelText: l10n.phone,
            prefixText: '+993 ',
          ),
          keyboardType: TextInputType.phone,
          onSubmitted: (_) => onActivate(),
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(
            error!,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.negative,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: loading ? null : onActivate,
          child: Text(l10n.activate),
        ),

        // directTm: show support contact info
        if (channel == DistributionChannel.directTm) ...[
          const SizedBox(height: 20),
          Text(
            l10n.licenseSupportContact,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
            ),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          // playTmConsumption & globalIap: generic support line (no contact methods specified)
          const SizedBox(height: 16),
          Text(
            l10n.licenseSupportContact,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
            ),
            textAlign: TextAlign.center,
          ),
        ],

        // playTmConsumption & globalIap: "continue free" option
        if (channel != DistributionChannel.directTm) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/app/dashboard'),
            child: Text(l10n.upgradeContinueFree),
          ),
        ],
      ],
    );
  }
}

class _ActivatedBanner extends StatelessWidget {
  final AppLocalizations l10n;
  final String phone;
  final VoidCallback onContinue;

  const _ActivatedBanner({
    required this.l10n,
    required this.phone,
    required this.onContinue,
  });

  /// Canonical display form: digits without the +993 country code, re-prefixed
  /// — matches how the server normalizes the binding key.
  String get _phoneDisplay {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('993') ? digits.substring(3) : digits;
    if (local.length == 8) {
      final groups = <String>[
        local.substring(0, 2),
        local.substring(2, 4),
        local.substring(4, 6),
        local.substring(6, 8),
      ];
      return '+993 ${groups.join(' ')}';
    }
    return '+993 $local';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.primarySoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            size: 32,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.licenseActivated,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.featuresUnlocked,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _UnlockedLine(text: l10n.proFeatureUnlimited),
              _UnlockedLine(text: l10n.proFeatureExpenses),
              _UnlockedLine(text: l10n.proFeatureSharing),
              _UnlockedLine(text: l10n.proFeatureCloud),
              _UnlockedLine(text: l10n.proFeatureAi),
              _UnlockedLine(text: l10n.proFeatureAutoInsert),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 18, color: AppColors.text2),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.licensePhoneBound(_phoneDisplay),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text2,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: onContinue,
          child: Text(l10n.licenseContinue),
        ),
      ],
    );
  }
}

class _UnlockedLine extends StatelessWidget {
  final String text;
  const _UnlockedLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_rounded, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
