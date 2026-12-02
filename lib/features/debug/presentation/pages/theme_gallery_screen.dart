import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/ar_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';

/// Debug-only gallery for Gentle Sky components (light/dark preview).
class ThemeGalleryScreen extends StatefulWidget {
  const ThemeGalleryScreen({super.key});

  @override
  State<ThemeGalleryScreen> createState() => _ThemeGalleryScreenState();
}

class _ThemeGalleryScreenState extends State<ThemeGalleryScreen> {
  var _dark = false;

  @override
  Widget build(BuildContext context) {
    assert(kDebugMode, 'ThemeGalleryScreen is debug-only');
    final theme = _dark ? AppTheme.darkTheme : AppTheme.lightTheme;

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final tokens = context.tokens;
          return Scaffold(
            backgroundColor: tokens.background,
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: GradientHeader(
                    title: ArStrings.themeGallery,
                    subtitle: ArStrings.themeGalleryHint,
                    actions: [
                      IconButton(
                        tooltip: _dark ? 'فاتح' : 'داكن',
                        onPressed: () => setState(() => _dark = !_dark),
                        icon: Icon(_dark ? Icons.light_mode : Icons.dark_mode),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.all(tokens.spacingL),
                  sliver: SliverList.list(
                    children: [
                      const SectionTitle(title: 'أزرار'),
                      GradientButton(label: ArStrings.save, onPressed: () {}),
                      SizedBox(height: tokens.spacingM),
                      const GradientButton(label: 'تحميل', isLoading: true),
                      SizedBox(height: tokens.spacingM),
                      const GradientButton(label: 'معطّل'),
                      SizedBox(height: tokens.spacingM),
                      OutlinedButton(onPressed: () {}, child: const Text(ArStrings.cancel)),
                      SizedBox(height: tokens.spacingXL),
                      const SectionTitle(title: 'الحالات'),
                      Wrap(
                        spacing: tokens.spacingS,
                        runSpacing: tokens.spacingS,
                        children: [for (final kind in AppStatusKind.values) StatusChip(kind: kind)],
                      ),
                      SizedBox(height: tokens.spacingXL),
                      const SectionTitle(title: 'بطاقات وإحصاءات'),
                      SoftCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SoftCard', style: Theme.of(context).textTheme.titleLarge),
                            SizedBox(height: tokens.spacingS),
                            Text('بطاقة بظل ناعم', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      SizedBox(height: tokens.spacingM),
                      SoftCard(
                        elevated: false,
                        child: Text(
                          'SoftCard بدون ظل (للقوائم)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      SizedBox(height: tokens.spacingM),
                      Row(
                        children: [
                          const Expanded(
                            child: StatTile(
                              value: '12',
                              label: ArStrings.today,
                              icon: Icons.today_outlined,
                            ),
                          ),
                          SizedBox(width: tokens.spacingM),
                          const Expanded(
                            child: StatTile(
                              value: '4',
                              label: ArStrings.inventory,
                              icon: Icons.inventory_2_outlined,
                              elevated: false,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: tokens.spacingXL),
                      const SectionTitle(title: 'حقول ومكوّنات'),
                      const AppTextField(label: ArStrings.name, hint: ArStrings.searchHint),
                      SizedBox(height: tokens.spacingM),
                      Row(
                        children: [
                          const SpeciesAvatar(speciesName: 'قط'),
                          SizedBox(width: tokens.spacingS),
                          const SpeciesAvatar(speciesName: 'كلب'),
                          SizedBox(width: tokens.spacingS),
                          const SpeciesAvatar(isEquine: true),
                        ],
                      ),
                      SizedBox(height: tokens.spacingM),
                      SkeletonBox(
                        width: double.infinity,
                        height: 48,
                        borderRadius: tokens.radiusField,
                      ),
                      SizedBox(height: tokens.spacingS),
                      Row(
                        children: [
                          SkeletonBox(width: 80, height: 16, borderRadius: tokens.radiusS),
                          SizedBox(width: tokens.spacingS),
                          Expanded(child: SkeletonBox(height: 16, borderRadius: tokens.radiusS)),
                        ],
                      ),
                      SizedBox(height: tokens.spacingXL),
                      const SectionTitle(title: 'فراغ'),
                      SoftCard(
                        elevated: false,
                        child: EmptyState(
                          title: ArStrings.emptyAppointments,
                          message: ArStrings.themeGalleryHint,
                          actionLabel: ArStrings.addAppointment,
                          onAction: () {},
                        ),
                      ),
                      SizedBox(height: tokens.spacingXL),
                      GradientButton(
                        label: 'ورقة سفلية',
                        onPressed: () {
                          AppBottomSheet.show(
                            context: context,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(ArStrings.more, style: Theme.of(context).textTheme.titleLarge),
                                SizedBox(height: tokens.spacingL),
                                const Text(ArStrings.themeGalleryHint),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: tokens.spacingXXXL),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
