import 'package:flutter/material.dart';

// ✅ ПРАВИЛЬНИЙ ІМПОРТ ЛОКАЛІЗАЦІЙ
import '../l10n/app_localizations.dart';

class AboutMitsuri extends StatelessWidget {
  const AboutMitsuri({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.aboutApp),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),

            // ЛОГО
            CircleAvatar(
              radius: 48,
              backgroundColor: Colors.pink.shade100,
              child: Icon(
                Icons.favorite_rounded,
                size: 48,
                color: Colors.pink.shade600,
              ),
            ),

            const SizedBox(height: 20),

            // НАЗВА ЗАСТОСУНКУ
            Text(
              "Mitsuri Diary™",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.pink[200] : Colors.purple[800],
              ),
            ),

            const SizedBox(height: 8),

            // ОПИС
            Text(
              t.aboutDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),

            const SizedBox(height: 32),

            // РОЗРОБНИК
            Row(
              children: [
                Icon(Icons.person_rounded,
                    color: isDark ? Colors.pink[100] : Colors.purple),
                const SizedBox(width: 12),
                Text(
                  "${t.developer}: Vitalii Vasiurenko",
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.email_rounded,
                    color: isDark ? Colors.pink[100] : Colors.purple),
                const SizedBox(width: 12),
                Text(
                  "Email: asfinian.studio@gmail.com",
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.code_rounded,
                    color: isDark ? Colors.pink[100] : Colors.purple),
                const SizedBox(width: 12),
                Text(
                  "GitHub: github.com/Asfi-S",
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),

            const Spacer(),

            // ВЕРСІЯ
            Text(
              "${t.appVersion}: 1.0.0",
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "© 2025 Asfinian Studio™",
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
