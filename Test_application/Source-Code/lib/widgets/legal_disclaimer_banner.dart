import 'package:flutter/material.dart';

/// Subtle notice reminding users the app provides awareness, not legal advice.
class LegalDisclaimerBanner extends StatelessWidget {
  const LegalDisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withAlpha(110),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant.withAlpha(90)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.gavel_rounded,
            size: 18,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Educational awareness resource only (Breachly). Laws vary by '
              'region — consult qualified legal counsel for formal compliance advice.',
              style: TextStyle(
                fontSize: 12.2,
                height: 1.35,
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
