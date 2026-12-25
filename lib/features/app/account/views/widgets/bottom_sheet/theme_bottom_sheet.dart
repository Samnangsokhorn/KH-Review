import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:travel_project/core/theme/app_theme_controller.dart';
import 'package:travel_project/core/widgets/bottom_sheet/app_bottom_sheet.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';

class ThemeBottomSheet extends AppBottomSheet {
  ThemeBottomSheet() : super(child: _Child());
}

class _Child extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final systemIsDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;

    return GetBuilder<AppThemeController>(
      builder: (c) {
        return Padding(
          padding: const .fromLTRB(15, 5, 15, 15),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              const AppText(text: 'Appearance', fontWeight: .w600),
              const Gap(4),
              AppText(
                text: 'Choose how the app looks',
                color: Theme.of(
                  context,
                ).textTheme.displayMedium?.color?.withValues(alpha: 0.6),
                fontSize: 11,
              ),
              const Gap(16),
              _ThemeOption(
                icon: Icons.light_mode_rounded,
                title: 'Light',
                selected: c.themeMode == .light,
                onTap: () => _select(c, .light),
              ),
              const Gap(8),
              _ThemeOption(
                icon: Icons.dark_mode_rounded,
                title: 'Dark',
                selected: c.themeMode == .dark,
                onTap: () => _select(c, .dark),
              ),
              const Gap(8),
              _ThemeOption(
                icon: Icons.brightness_auto_rounded,
                title: 'Auto',
                subtitle:
                    'Currently ${systemIsDark ? 'dark' : 'light'} on this device',
                selected: c.themeMode == .system,
                onTap: () => _select(c, .system),
              ),
              const Gap(8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _select(AppThemeController c, ThemeMode mode) async {
    await c.setThemeMode(mode);
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Material(
      color: primaryColor.withValues(alpha: 0.05),
      borderRadius: .circular(16),
      child: InkWell(
        borderRadius: .circular(16),
        onTap: onTap,
        child: Container(
          height: 60,
          padding: const .symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: .circular(16),
            border: Border.all(
              color: selected ? primaryColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? primaryColor : null),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .center,
                  children: [
                    AppText(
                      text: title,
                      fontWeight: .w500,
                      fontSize: 15,
                      enableResponsive: false,
                    ),
                    if (subtitle != null)
                      AppText(
                        text: subtitle!,
                        fontSize: 11.5,
                        color: primaryColor,
                        enableResponsive: false,
                      ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        key: const ValueKey('on'),
                        color: primaryColor,
                      )
                    : const Icon(
                        Icons.circle_outlined,
                        key: ValueKey('off'),
                        color: null,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
