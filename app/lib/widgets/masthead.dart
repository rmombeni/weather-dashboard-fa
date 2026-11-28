import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class Masthead extends StatelessWidget {
  const Masthead({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.onRefresh,
    required this.onLocate,
    required this.onToggleTheme,
    required this.isDark,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;
  final VoidCallback onRefresh;
  final VoidCallback onLocate;
  final VoidCallback onToggleTheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-0.4, -1),
          end: const Alignment(0.4, 1),
          colors: [palette.headerFrom, palette.headerTo],
        ),
      ),
      padding: EdgeInsets.fromLTRB(16, topPadding + 26, 16, 64),
      child: Column(
        children: [
          Text(
            'وضعیت آب و هوا',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: palette.headerText,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            jalaliTodayLabel(DateTime.now()),
            style: TextStyle(fontSize: 13, color: palette.headerMuted),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: palette.headerInputBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => onSearch(),
                    style: TextStyle(
                      fontSize: 14,
                      color: palette.headerInputText,
                    ),
                    cursorColor: palette.accent,
                    decoration: InputDecoration(
                      hintText: 'نام شهر را وارد کنید… مثلاً Isfahan',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: palette.headerPlaceholder,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 20,
                        color: palette.headerPlaceholder,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: palette.primary,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onSearch,
                  child: SizedBox(
                    height: 52,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Center(
                        child: Text(
                          'جستجو',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: palette.primaryInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _MastheadIconButton(
                tooltip: 'به‌روزرسانی',
                icon: Icons.refresh,
                onTap: onRefresh,
              ),
              const SizedBox(width: 8),
              _MastheadIconButton(
                tooltip: 'تغییر تم',
                icon: isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                onTap: onToggleTheme,
              ),
              const SizedBox(width: 8),
              _MastheadIconButton(
                tooltip: 'موقعیت من',
                icon: Icons.my_location,
                onTap: onLocate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MastheadIconButton extends StatelessWidget {
  const _MastheadIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.headerInput,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 19, color: palette.headerText),
          ),
        ),
      ),
    );
  }
}
