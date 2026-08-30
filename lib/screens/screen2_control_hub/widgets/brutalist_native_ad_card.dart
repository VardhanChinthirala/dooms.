import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/native_ad_campaign.dart';
import '../../../services/monetization_service.dart';
import '../../../state/dooms_app_state.dart';

/// Tier 3: Self-Aware Brutalist Native Ad Feed Placement Widget
/// Completely bans external ad networks and third-party tracking scripts.
/// 100% first-party direct brand slots with 1.5px hard borders, pitch-black canvas,
/// zero soft shadows, self-aware Gen Z copy, and real-time CPC & impression revenue reporting.
class BrutalistNativeAdCard extends StatefulWidget {
  final double safeRemaining;

  const BrutalistNativeAdCard({
    super.key,
    required this.safeRemaining,
  });

  @override
  State<BrutalistNativeAdCard> createState() => _BrutalistNativeAdCardState();
}

class _BrutalistNativeAdCardState extends State<BrutalistNativeAdCard> {
  NativeAdCampaign? _activeCampaign;
  bool _hasLoggedImpression = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAndTrackCampaign();
  }

  @override
  void didUpdateWidget(covariant BrutalistNativeAdCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.safeRemaining - widget.safeRemaining).abs() > 10) {
      _loadAndTrackCampaign();
    }
  }

  void _loadAndTrackCampaign() {
    final campaign = MonetizationService.getContextualNativeAd(widget.safeRemaining);
    if (_activeCampaign?.id != campaign.id) {
      _activeCampaign = campaign;
      _hasLoggedImpression = false;
    }

    if (!_hasLoggedImpression) {
      _hasLoggedImpression = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<DoomsAppState>().onNativeAdImpression(campaign);
        }
      });
    }
  }

  Future<void> _handleAdClick(NativeAdCampaign campaign, DoomsAppState state) async {
    HapticFeedback.heavyImpact();
    state.onNativeAdClicked(campaign);

    // Launch external partner portal
    final uri = Uri.parse(campaign.partnerUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _copyPromoCode(String promo) {
    Clipboard.setData(ClipboardData(text: promo));
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.pitchBlack,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.neonLime, width: 1.5),
        ),
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.neonLime, size: 16),
            const SizedBox(width: 8),
            Text('Copied promo code "$promo" to clipboard!', style: AppTypography.monoSmall.copyWith(color: AppColors.pureWhite)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final campaign = _activeCampaign ?? MonetizationService.getContextualNativeAd(widget.safeRemaining);
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.pitchBlack,
        border: Border.all(
          color: isDark ? AppColors.neonLime : AppColors.inkBlack,
          width: 1.5,
        ),
        boxShadow: AppColors.brutalistShadow(
          color: isDark ? AppColors.neonLime : AppColors.inkBlack,
          offset: 3.0,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Partner Header & Tier 3 Revenue Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: AppColors.neonLime,
                    child: Text(
                      'PARTNER FEED',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: AppColors.pitchBlack,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    campaign.brandName.toUpperCase(),
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.pureWhite,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: const Color(0xFF1C1C1C),
                child: Text(
                  campaign.categoryBadge,
                  style: GoogleFonts.spaceMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: AppColors.neonLime,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Self-Aware Gen Z Headline
          Text(
            campaign.headline,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.pureWhite,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),

          // Body Copy Matching Budget Reality
          Text(
            campaign.bodyCopy,
            style: AppTypography.monoSmall.copyWith(
              fontSize: 11,
              color: AppColors.mutedWhite,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),

          // Promo Code Tag + CTA Action Target
          Row(
            children: [
              if (campaign.promoCode != null) ...[
                InkWell(
                  onTap: () => _copyPromoCode(campaign.promoCode!),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      border: Border.all(color: AppColors.neonLime, width: 1.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.copy, color: AppColors.neonLime, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          campaign.promoCode!,
                          style: GoogleFonts.spaceMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: AppColors.neonLime,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Giant Action Button: Outbound Partner Link
              Expanded(
                child: InkWell(
                  onTap: () => _handleAdClick(campaign, state),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.neonLime,
                      border: Border.all(
                        color: AppColors.pitchBlack,
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        campaign.ctaLabel,
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppColors.pitchBlack,
                          letterSpacing: 0.5,
                        ),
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
