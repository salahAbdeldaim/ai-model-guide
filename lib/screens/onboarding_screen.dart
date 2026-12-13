import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/profile_provider.dart';
import '../widgets/profile_form.dart';

/// First screen shown until a student profile is saved.
///
/// The layout is sized from the available height so the whole screen,
/// including the start button, fits without scrolling on typical phones.
/// Scrolling only kicks in on very short screens (or with the keyboard
/// open) as a last resort.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final compact = height < 720;
            // Hero shrinks on short screens instead of pushing the form
            // and button off the bottom.
            final heroHeight = math.min(190.0, math.max(104.0, height * 0.21));
            final gap = compact ? 14.0 : 22.0;
            final horizontalPadding = constraints.maxWidth < 400 ? 18.0 : 24.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: compact ? 14 : 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: height - (compact ? 28 : 40),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Image.asset(
                            'assets/images/hero.png',
                            height: heroHeight,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(height: gap),
                        Text(
                          'دليل نماذج AI',
                          textAlign: TextAlign.center,
                          style: compact
                              ? Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800)
                              : Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'قولنا عاوز تبني إيه، وهنساعدك توصل لنموذج ذكاء اصطناعي مناسب من غير ما تضيع في أسماء تقنية معقدة.',
                          textAlign: TextAlign.center,
                          style:
                              (compact
                                      ? Theme.of(context).textTheme.bodyMedium
                                      : Theme.of(context).textTheme.bodyLarge)
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                        ),
                        SizedBox(height: gap),
                        Card(
                          child: Padding(
                            padding: EdgeInsets.all(compact ? 16 : 20),
                            child: ProfileForm(
                              compact: compact,
                              submitLabel: 'ابدأ الاكتشاف',
                              onSubmit: (profile) async {
                                await ref
                                    .read(profileProvider.notifier)
                                    .save(profile);
                                if (context.mounted) context.go('/home');
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
