import 'dart:math' as math;

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

class _French extends SmartDialogLocalizations {
  const _French();
  @override
  String get ok => 'D’accord';
}

void main() {
  group('colours have enough contrast', () {
    for (final brightness in Brightness.values) {
      test('on opaque surfaces, ${brightness.name}', () {
        final c = SmartColorTokens.fromScheme(
          ColorScheme.fromSeed(seedColor: Colors.teal, brightness: brightness),
        );
        expect(contrast(c.onSurface, c.surface), greaterThan(4.5));
        expect(contrast(c.onSurfaceMuted, c.surface), greaterThan(4.5));
        for (final tone in SmartTone.values) {
          expect(contrast(c.onTone(tone), c.forTone(tone)), greaterThan(4.5));
          expect(contrast(c.forTone(tone), c.surface), greaterThan(4.5));
        }
      });

      test('in the iOS style, ${brightness.name}', () {
        final c = SmartColorTokens.ios(brightness);
        final dark = brightness == Brightness.dark;
        final tint = dark ? const Color(0xFF17171C) : Colors.white;
        const backdrop = SmartBackdrop();
        final surfaces = [
          c.surface,
          for (final page in [Colors.white, Colors.black])
            Color.alphaBlend(
              // The opacity of the iOS glass at the default intensity.
              tint.withValues(alpha: 0.87),
              Color.alphaBlend(
                backdrop.color.withValues(alpha: backdrop.opacity),
                page,
              ),
            ),
        ];
        for (final surface in surfaces) {
          for (final below in [surface, Color.alphaBlend(c.fill, surface)]) {
            expect(contrast(c.onSurface, below), greaterThan(4.5));
            expect(contrast(c.onSurfaceMuted, below), greaterThan(4.5));
          }
        }
        for (final tone in SmartTone.values) {
          expect(contrast(c.onTone(tone), c.forTone(tone)), greaterThan(4.5));
          expect(contrast(c.forTone(tone), c.surface), greaterThan(4.5));
        }
        // The blue button in the dark.
        expect(
          contrast(Colors.white, const Color(0xFF0A66E0)),
          greaterThan(4.5),
        );
      });

      test('on glass up to the default intensity, ${brightness.name}', () {
        final c = SmartColorTokens.fromScheme(
          ColorScheme.fromSeed(seedColor: Colors.teal, brightness: brightness),
        );
        final tint = brightness == Brightness.dark
            ? const Color(0xFF17171C)
            : Colors.white;
        const backdrop = SmartBackdrop();
        for (final (page, intensity) in [
          for (final page in [Colors.white, Colors.black])
            for (final intensity in [0.0, 0.25, 0.5]) (page, intensity),
        ]) {
          final glass = SmartGlassTheme(intensity: intensity);
          final behind = Color.alphaBlend(
            backdrop.color.withValues(alpha: backdrop.opacity),
            page,
          );
          final surface = Color.alphaBlend(
            tint.withValues(alpha: glass.effectiveTintOpacity),
            behind,
          );
          expect(
            contrast(c.onSurface, surface),
            greaterThan(4.5),
            reason: 'text, $page, $intensity',
          );
          expect(
            contrast(c.onSurfaceMuted, surface),
            greaterThan(4.5),
            reason: 'muted text, $page, $intensity',
          );
        }
      });
    }
  });

  testWidgets('scope and extension provide the theme', (tester) async {
    late SmartResolvedTheme outer, inner;
    await tester.pumpWidget(
      testApp(
        theme: const SmartPopupTheme(spacing: SmartSpacingTokens(lg: 20)),
        Builder(
          builder: (context) {
            outer = SmartPopupTheme.of(context);
            return SmartPopupScope(
              theme: const SmartPopupTheme(
                typography: SmartTypographyTokens(fontFamily: 'Brand'),
              ),
              child: Builder(
                builder: (context) {
                  inner = SmartPopupTheme.of(context);
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      ),
    );
    expect(outer.spacing.lg, 20);
    expect(inner.spacing.lg, 16);
    expect(inner.title.fontFamily, 'Brand');
  });

  test('theme lerp', () {
    const a = SmartPopupTheme(radius: SmartRadiusTokens(popup: 10));
    const b = SmartPopupTheme(
      radius: SmartRadiusTokens(popup: 20),
      style: SmartPopupStyle.minimal,
    );
    final middle = a.lerp(b, 0.5);
    expect(middle.radius.popup, 15);
    expect(middle.style, SmartPopupStyle.minimal);
    expect(a.lerp(null, 0.5), a);
  });

  Future<BuildContext> contextFor(WidgetTester tester, String language) =>
      pumpHost(tester, locale: Locale(language));

  testWidgets('English and Khmer texts', (tester) async {
    var texts = SmartDialogLocalizations.of(await contextFor(tester, 'en'));
    expect(texts.addToCart, 'Add to cart');
    expect(texts.itemCount(1), '1 item');
    texts = SmartDialogLocalizations.of(await contextFor(tester, 'km'));
    expect(texts.addToCart, 'ដាក់ចូលកន្ត្រក');
    expect(texts.lowStock(3), contains('3'));
  });

  testWidgets('works without the delegate, and with own texts', (tester) async {
    late BuildContext context;
    Widget app(List<LocalizationsDelegate<Object?>> delegates, String code) =>
        testApp(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
          locale: Locale(code),
          delegates: delegates,
        );
    await tester.pumpWidget(app(const [], 'km'));
    await tester.pump();
    expect(SmartDialogLocalizations.of(context).ok, 'យល់ព្រម');
    await tester.pumpWidget(
      app(const [
        SmartDialogLocalizationsDelegate(translations: {'fr': _French()}),
      ], 'fr'),
    );
    await tester.pump();
    expect(SmartDialogLocalizations.of(context).ok, 'D’accord');
    expect(SmartDialogLocalizations.of(context).cancel, 'Cancel');
  });

  testWidgets('prices, numbers and dates', (tester) async {
    final en = SmartFormat.of(await contextFor(tester, 'en'));
    expect(en.price(1234.5, 'USD'), r'$1,234.50');
    expect(en.price(1234.5, null), '1,234.5');
    expect(en.price(4000, 'KHR'), contains('4,000'));
    expect(en.percent(0.25), '25%');
    expect(en.date(DateTime(2026, 3, 12)), contains('Mar 12'));
    final de = SmartFormat.of(await contextFor(tester, 'de'));
    expect(de.price(1234.5, 'EUR'), contains('1.234,50'));
    final km = SmartFormat.of(await contextFor(tester, 'km'));
    expect(km.price(5, 'USD'), contains('5'));
  });

  testWidgets('the price format can be replaced', (tester) async {
    final context = await pumpHost(
      tester,
      theme: SmartPopupTheme(
        priceFormatter: (_, amount, code) => '$code!$amount',
      ),
    );
    expect(SmartFormat.of(context).price(3, 'USD'), 'USD!3');
  });

  test('spring and presets settle at the end', () {
    for (final animation in SmartAnimation.presets.values) {
      final curve = animation.curve ?? Curves.linear;
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);
    }
    const spring = SmartSpringCurve(bounce: 0.45);
    expect(
      [for (var t = 0.0; t < 1; t += 0.02) spring.transform(t)]
          .reduce(math.max),
      greaterThan(1),
    );
    expect(spring.transform(0.999), closeTo(1, 0.02));
  });

  test('snap points are checked', () {
    expect(const SmartSnapPoints([0.5, 0.4]).isValid, isFalse);
    expect(const SmartSnapPoints([]).isValid, isFalse);
    expect(const SmartSnapPoints([0.5], initialIndex: 1).isValid, isFalse);
    expect(SmartSnapPoints.standard.isValid, isTrue);
  });
}
