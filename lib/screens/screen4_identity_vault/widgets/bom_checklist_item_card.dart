import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../models/launchpad_item.dart';
import '../../../../services/gemini_ai_service.dart';
import '../../../../state/dooms_app_state.dart';

/// Sanitized & High-Contrast BOM Checklist Item Card
/// Layered above a solid background plate to block underlying grid paths completely beneath text elements.
class BOMChecklistItemCard extends StatelessWidget {
  final LaunchpadItem item;
  final DoomsAppState state;
  final NumberFormat currencyFormatter;
  final AppPalette palette;
  final bool isDark;

  const BOMChecklistItemCard({
    super.key,
    required this.item,
    required this.state,
    required this.currencyFormatter,
    required this.palette,
    required this.isDark,
  });

  /// The Frontend String Purge Guard: Sanitizes prompt repetition and bloated titles
  static String cleanItemName(String input) {
    return GeminiAiService.cleanItemName(input);
  }

  Future<void> _launchAffiliateUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sanitizedTitle = cleanItemName(item.itemName);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        // Solid background plate layer to block canvas grid paths completely beneath text
        color: item.isChecked
            ? (isDark ? const Color(0xFF141F14) : const Color(0xFFEAF5EA))
            : (isDark ? const Color(0xFF161616) : AppColors.pureWhite),
        border: Border.all(
          color: item.isChecked
              ? (isDark ? AppColors.neonLime : AppColors.electricViolet)
              : (isDark ? AppColors.glassBorder : AppColors.charcoalDark.withOpacity(0.18)),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.4) : const Color(0x12000000),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 3D Mechanical Checkbox Toggle
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  state.toggleLaunchpadItem(item.id);
                },
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: item.isChecked
                        ? (isDark ? AppColors.neonLime : AppColors.electricViolet)
                        : (isDark ? Colors.transparent : const Color(0xFFF0F0F0)),
                    border: Border.all(
                      color: item.isChecked
                          ? (isDark ? AppColors.neonLime : AppColors.electricViolet)
                          : (isDark ? AppColors.pureWhite : AppColors.charcoalDark),
                      width: 1.5,
                    ),
                  ),
                  child: item.isChecked
                      ? Icon(
                          Icons.check,
                          size: 14,
                          color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 10),

              // Sanitized Concise Item Name
              Expanded(
                child: Text(
                  sanitizedTitle,
                  style: GoogleFonts.spaceMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: item.isChecked
                        ? (isDark ? AppColors.subtleGray : const Color(0xFF777777))
                        : (isDark ? AppColors.pureWhite : const Color(0xFF111111)),
                    decoration: item.isChecked ? TextDecoration.lineThrough : null,
                    decorationColor: isDark ? AppColors.neonLime : AppColors.electricViolet,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),

              // Estimated Cost
              Text(
                currencyFormatter.format(item.estimatedCost),
                style: GoogleFonts.spaceMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: item.isChecked
                      ? (isDark ? AppColors.subtleGray : const Color(0xFF777777))
                      : (isDark ? AppColors.pureWhite : const Color(0xFF111111)),
                ),
              ),
            ],
          ),

          // Platform / Affiliate Action Bar
          if (item.affiliateLink != null && item.affiliateLink!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFE8E8E8),
                  child: Text(
                    item.recommendedPlatform ?? 'VERIFIED PARTNER',
                    style: GoogleFonts.spaceMono(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.subtleGray : const Color(0xFF444444),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _launchAffiliateUrl(item.affiliateLink),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF162516) : const Color(0xFFE8F5E8),
                      border: Border.all(
                        color: isDark ? AppColors.neonLime : const Color(0xFF2E7D32),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ORDER GEAR ↗',
                          style: GoogleFonts.spaceMono(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.neonLime : const Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
