import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../core/services/purchase_service.dart';
import '../core/theme/app_colors.dart';
import '../providers/app_state_provider.dart';

class PaywallDialog extends ConsumerStatefulWidget {
  const PaywallDialog({super.key});

  @override
  ConsumerState<PaywallDialog> createState() => _PaywallDialogState();
}

class _PaywallDialogState extends ConsumerState<PaywallDialog> {
  ProductDetails? _product;
  bool _isBusy = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _initStore();
  }

  Future<void> _initStore() async {
    PurchaseService.instance.startListening(
      onVerifiedEntitlement: () {
        ref.read(appStateProvider.notifier).setPremium(true);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 Speak Life Patron Pass verified & unlocked!'),
              backgroundColor: AppColors.bgCard,
            ),
          );
        }
      },
      onStatusChanged: (status) {
        if (!mounted) return;
        setState(() {
          _isBusy = false;
          _statusMessage = status;
        });
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _isBusy = false;
          _statusMessage = err;
        });
      },
    );

    final product = await PurchaseService.instance.queryProProduct();
    if (mounted) {
      setState(() => _product = product);
    }
  }

  @override
  void dispose() {
    PurchaseService.instance.dispose();
    super.dispose();
  }

  Future<void> _handleSubscribe() async {
    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });
    final err = await PurchaseService.instance.buyProSubscription(_product);
    if (err != null && mounted) {
      setState(() {
        _isBusy = false;
        _statusMessage = err;
      });
    }
  }

  Future<void> _handleRestore() async {
    setState(() {
      _isBusy = true;
      _statusMessage = 'Checking store for previous purchases...';
    });
    final err = await PurchaseService.instance.restorePurchases();
    if (err != null && mounted) {
      setState(() {
        _isBusy = false;
        _statusMessage = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceLabel = _product?.price ?? '\$4.99';

    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.borderGold, width: 1.2),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Header
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  tooltip: 'Close upgrade dialog',
                  icon: const Icon(
                    Icons.close,
                    size: 20,
                    color: AppColors.textTertiary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withAlpha(25),
                  border: Border.all(color: AppColors.gold.withAlpha(120)),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.gold,
                  size: 36,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                "Speak Life Patron Pass",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.goldLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                "Deepen your daily walk with studio audio, guided contemplation & all sacred themes.",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),

              // Benefits List
              Expanded(
                child: ListView(
                  children: [
                    _buildPerk(
                      context,
                      Icons.headphones_rounded,
                      "Spoken Audio & Ambient Soundscapes",
                      "Full access to studio narrations and relaxing audio generators",
                    ),
                    _buildPerk(
                      context,
                      Icons.menu_book_rounded,
                      "Complete Devotional & Study Tools",
                      "Unlock Hebrew & Greek word studies, Lectio Divina, and curated packs",
                    ),
                    _buildPerk(
                      context,
                      Icons.palette_rounded,
                      "Sacred Visual Themes",
                      "Unlock Celestial Midnight, Olive Grove, Royal Amethyst, and Desert Solitude",
                    ),
                    _buildPerk(
                      context,
                      Icons.cloud_download_rounded,
                      "Full Offline Sanctuary",
                      "Carry your devotionals and prayers anywhere without internet",
                    ),
                  ],
                ),
              ),

              if (_statusMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _statusMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.goldLight,
                  ),
                ),
              ],

              const SizedBox(height: 12),
              // Pricing Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.gold.withAlpha(40),
                      AppColors.gold.withAlpha(15),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.gold, width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Monthly Patron",
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                ),
                          ),
                          Text(
                            "Subscription · ${PurchaseService.proMonthlyProductId}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "$priceLabel / mo",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Store Purchase CTA
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: const Color(0xFF0C0A1A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 6,
                  ),
                  onPressed: _isBusy ? null : _handleSubscribe,
                  child: _isBusy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0C0A1A),
                          ),
                        )
                      : Text(
                          "Subscribe Now",
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0C0A1A),
                              ),
                        ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: _isBusy ? null : _handleRestore,
                child: Text(
                  "Restore Purchases",
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.goldLight,
                  ),
                ),
              ),
              Text(
                "Managed securely through your device's App Store / Google Play.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPerk(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
