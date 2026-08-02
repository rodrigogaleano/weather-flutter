import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/router.dart';
import 'package:weather_flutter/ui/settings/settings_cubit.dart';
import 'package:weather_flutter/ui/settings/settings_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const WeatherApp());
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  // Built once. MaterialApp rebuilds on every settings change, and a fresh
  // router would reset the navigation stack while RGTheme's getters rebuild
  // their ThemeData on each read.
  final GoRouter _router = createRouter();
  late final ThemeData _light = RGTheme.light;
  late final ThemeData _dark = RGTheme.dark;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettingsCubit>()..load(),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) => MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          themeMode: state.themeMode,
          theme: _light,
          darkTheme: _dark,
          locale: state.language?.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
        ),
      ),
    );
  }
}
