import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/wirra_card.dart';
import '../../../shared/widgets/wirra_status_pill.dart';
import '../../professional_profile/professional_profile_screen.dart';
import '../models.dart';

/// Reusable professional result list item — matches the website's
/// ProfessionalCard.tsx (name + verified badge, online/offline pill,
/// category tags, rating, location, distance). Used by the "Find
/// Professionals" results list and the locations browser. Tapping it opens
/// [ProfessionalProfileScreen] for that professional — unless
/// [onToggleSelect] is set, in which case the tile renders a checkbox and
/// tapping toggles selection instead (the "Hire Workers" recipient picker's
/// multi-select mode; see HireWorkersScreen).
class ProfessionalResultTile extends StatelessWidget {
  final ProfessionalSearchResult result;
  final bool? selected;
  final void Function(ProfessionalSearchResult result)? onToggleSelect;

  const ProfessionalResultTile({super.key, required this.result, this.selected, this.onToggleSelect});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final selectable = onToggleSelect != null;
    return WirraCard(
      padding: const EdgeInsets.all(14),
      onTap: selectable
          ? () => onToggleSelect!(result)
          : () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfessionalProfileScreen(professionalId: result.id)),
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (selectable) ...[
                Checkbox(value: selected ?? false, onChanged: (_) => onToggleSelect!(result)),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        result.name,
                        style: textTheme.titleMedium?.copyWith(fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (result.verified) const Padding(padding: EdgeInsets.only(left: 6), child: WirraVerifiedBadge()),
                  ],
                ),
              ),
              WirraStatusPill(isOnline: result.isOnline),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(LucideIcons.mapPin, size: 13, color: WirraColors.navyAlpha(0.45)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${result.county}${result.town != null ? ', ${result.town}' : ''}',
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (result.distanceKm != null) ...[
                const SizedBox(width: 6),
                Text('${result.distanceKm!.toStringAsFixed(1)} km', style: textTheme.bodySmall),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(LucideIcons.star, size: 13, color: WirraColors.gold),
              const SizedBox(width: 4),
              Text(
                result.verified
                    ? '5.0${result.ratingCount > 0 ? ' (${result.ratingCount})' : ''}'
                    : result.ratingCount > 0
                        ? '${result.ratingAvg.toStringAsFixed(1)} (${result.ratingCount})'
                        : 'No reviews yet',
                style: textTheme.bodySmall,
              ),
              if (result.experienceYears != null) ...[
                const SizedBox(width: 10),
                Text('${result.experienceYears} yr${result.experienceYears == 1 ? '' : 's'} exp', style: textTheme.bodySmall),
              ],
            ],
          ),
          if (result.bio != null && result.bio!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(result.bio!, style: textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
          if (result.categories.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: result.categories.take(4).map((c) => WirraTagChip(label: c)).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
