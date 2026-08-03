import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/config/dependencies.dart';
import 'package:weather_flutter/domain/models/location.dart';
import 'package:weather_flutter/l10n/generated/app_localizations.dart';
import 'package:weather_flutter/routing/routes.dart';
import 'package:weather_flutter/ui/core/breakpoints.dart';
import 'package:weather_flutter/ui/search/search_cubit.dart';
import 'package:weather_flutter/ui/search/search_state.dart';
import 'package:weather_flutter/ui/search/widgets/search_result_row.dart';
import 'package:weather_flutter/ui/search/widgets/search_top_bar.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktopWidth(context);

    return BlocProvider(
      create: (_) => getIt<SearchCubit>(),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (desktop) const _DesktopHeader() else const _MobileHeader(),
              Expanded(
                child: Padding(
                  // On wide layouts the page padding comes from AppShell.
                  padding: desktop
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(horizontal: RGSpacing.lg),
                  child: const _Body(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The field sits outside the [BlocBuilder] on both layouts, so what is being
/// typed never rebuilds with the results.
class _Field extends StatelessWidget {
  const _Field();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SearchCubit>();
    final language = Localizations.localeOf(context).languageCode;

    return RGTextField.outlined(
      hint: l10n.searchHint,
      autofocus: true,
      prefixIcon: Icons.search,
      textInputAction: TextInputAction.search,
      onChanged: (query) => cubit.search(query, language: language),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context) => const SearchTopBar(field: _Field());
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader();

  @override
  Widget build(BuildContext context) {
    // No back arrow: the sidebar is the way out.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RGText.h2(AppLocalizations.of(context).searchTitle),
        const SizedBox(height: RGSpacing.lg),
        const _Field(),
        const SizedBox(height: RGSpacing.lg),
      ],
    );
  }
}

/// Saving is the whole interaction: the mockup gives the row no add button, so
/// picking a city stores it and hands the list back with it already in place.
Future<void> _save(BuildContext context, Location location) async {
  await context.read<SearchCubit>().save(location);
  if (context.mounted) context.go(Routes.locations);
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;

    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) => switch (state) {
        SearchResults(:final locations) => ListView(
          padding: const EdgeInsets.only(top: RGSpacing.sm),
          children: [
            for (final location in locations)
              SearchResultRow(
                key: ValueKey(location),
                location: location,
                onTap: () => _save(context, location),
              ),
          ],
        ),
        SearchInitial() => Center(
          child: RGEmptyState(message: l10n.searchInitialMessage),
        ),
        SearchNoMatches(:final query) => Center(
          child: RGEmptyState(
            title: l10n.searchNoMatchesTitle,
            message: l10n.searchNoMatchesMessage(query),
          ),
        ),
        SearchFailure(:final query) => Center(
          child: RGEmptyState(
            title: l10n.locationsErrorTitle,
            message: l10n.locationsErrorMessage,
            action: RGButton.filled(
              l10n.locationsRetry,
              onPressed: () =>
                  context.read<SearchCubit>().search(query, language: language),
            ),
          ),
        ),
      },
    );
  }
}
