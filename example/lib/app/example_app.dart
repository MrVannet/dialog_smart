import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../screens/home_screen.dart';
import 'app_state.dart';

class ExampleApp extends StatelessWidget {
  const ExampleApp({
    super.key,
    required this.state,
    this.home,
    this.fontFamily,
  });

  final AppState state;

  /// First screen. Defaults to [HomeScreen].
  final Widget? home;

  /// For the screenshots, where the fonts of the platform are missing.
  final String? fontFamily;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: Builder(
      builder: (context) {
        final app = context.app;
        final scheme = ColorScheme.fromSeed(
          seedColor: app.seed,
          brightness: app.brightness,
        );
        return MaterialApp(
          title: 'Dialog Smart',
          debugShowCheckedModeBanner: false,
          locale: app.locale,
          supportedLocales: const [Locale('en'), Locale('km')],
          localizationsDelegates: const [
            SmartDialogLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: scheme,
            fontFamily: fontFamily,
            fontFamilyFallback: const ['NotoSansKhmer'],
            scaffoldBackgroundColor: scheme.surface,
            appBarTheme: AppBarTheme(
              backgroundColor: scheme.surface,
              scrolledUnderElevation: 0,
              centerTitle: false,
            ),
            extensions: [app.popupTheme],
          ),
          builder: (context, child) =>
              _PreviewFrame(window: app.window, child: child!),
          home: home ?? const HomeScreen(),
        );
      },
    ),
  );
}

/// Shows the app in a window of another size. Responsive components see that
/// size, because they read it from the [MediaQuery].
class _PreviewFrame extends StatelessWidget {
  const _PreviewFrame({required this.window, required this.child});

  final PreviewWindow window;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = window.size ?? media.size;
    final isFramed = window.size != null;
    final colors = Theme.of(context).colorScheme;
    // The structure stays the same, so that the app keeps its state.
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Padding(
        padding: isFramed
            ? media.padding + const EdgeInsets.all(16)
            : EdgeInsets.zero,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.fromSize(
            size: size,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(isFramed ? 28 : 0),
              child: MediaQuery(
                data: isFramed
                    ? media.copyWith(
                        size: size,
                        padding: EdgeInsets.zero,
                        viewPadding: EdgeInsets.zero,
                      )
                    : media,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
