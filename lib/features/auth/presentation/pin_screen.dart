import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/auth/data/pin_repository.dart';
import 'package:toy_depderi/features/auth/presentation/pin_provider.dart';

class PinScreen extends ConsumerStatefulWidget {
  final bool isSetupMode;

  const PinScreen({super.key, this.isSetupMode = false});

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen>
    with SingleTickerProviderStateMixin {
  static const _pinLength = 6;
  static const _lockDuration = PinRepository.lockDuration;

  String _entered = '';
  String _firstPin = '';
  bool _isConfirmStep = false;
  String? _errorMessage;
  bool _locked = false;
  Timer? _lockTimer;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    if (!widget.isSetupMode) _checkLockStatus();
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _checkLockStatus() async {
    final repo = ref.read(pinRepositoryProvider);
    final locked = await repo.isLocked();
    if (locked && mounted) {
      setState(() {
        _locked = true;
        _errorMessage = AppLocalizations.of(context)!.pinLocked;
      });
      _startLockTimer();
    }
  }

  void _startLockTimer() {
    _lockTimer = Timer(_lockDuration, () {
      if (mounted) setState(() => _locked = false);
    });
  }

  void _onKeyTap(String digit) {
    if (_locked || _entered.length >= _pinLength) return;
    setState(() {
      _entered += digit;
      _errorMessage = null;
    });
    if (_entered.length == _pinLength) _submit();
  }

  void _onDelete() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;

    if (widget.isSetupMode) {
      if (!_isConfirmStep) {
        setState(() {
          _firstPin = _entered;
          _entered = '';
          _isConfirmStep = true;
        });
        return;
      }
      if (_entered == _firstPin) {
        final repo = ref.read(pinRepositoryProvider);
        await repo.setPin(_entered);
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.pinSet)));
          context.pop(true);
        }
      } else {
        _shake();
        setState(() {
          _errorMessage = l10n.pinMismatch;
          _entered = '';
          _isConfirmStep = false;
          _firstPin = '';
        });
      }
      return;
    }

    final locked = await ref.read(pinRepositoryProvider).isLocked();
    if (locked) {
      setState(() {
        _locked = true;
        _errorMessage = l10n.pinLocked;
        _entered = '';
      });
      _startLockTimer();
      return;
    }

    final ok = await ref.read(pinProvider.notifier).verify(_entered);
    if (!ok) {
      _shake();
      final stillLocked = await ref.read(pinRepositoryProvider).isLocked();
      setState(() {
        _entered = '';
        _errorMessage = stillLocked ? l10n.pinLocked : l10n.pinIncorrect;
      });
      if (stillLocked) {
        _locked = true;
        _startLockTimer();
      }
    }
  }

  void _shake() {
    _shakeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.isSetupMode
        ? (_isConfirmStep ? l10n.confirmPinTitle : l10n.pinSetup)
        : l10n.pinEnter;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.lock_rounded,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 32),
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                final dx = _shakeController.isAnimating
                    ? (12 * (0.5 - _shakeAnimation.value)).abs() *
                        (_shakeAnimation.value > 0.5 ? 1 : -1)
                    : 0.0;
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: child,
                );
              },
              child: _PinDots(entered: _entered.length, total: _pinLength),
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.negative,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            const Spacer(flex: 2),
            _Keypad(
              onDigit: _locked ? (_) {} : _onKeyTap,
              onDelete: _locked ? () {} : _onDelete,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  final int entered;
  final int total;

  const _PinDots({required this.entered, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final filled = i < entered;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? AppColors.primary : Colors.transparent,
              border: Border.all(
                color: filled ? AppColors.primary : AppColors.divider,
                width: 2,
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _Keypad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;

  const _Keypad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    const digits = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          for (final row in digits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row
                    .map((d) => _RoundedKey(label: d, onTap: () => onDigit(d)))
                    .toList(),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 72, height: 72),
              _RoundedKey(label: '0', onTap: () => onDigit('0')),
              SizedBox(
                width: 72,
                height: 72,
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onDelete,
                    child: const Center(
                      child: Icon(
                        Icons.backspace_outlined,
                        size: 24,
                        color: AppColors.text2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundedKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RoundedKey({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: AppColors.surfaceSoft,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
