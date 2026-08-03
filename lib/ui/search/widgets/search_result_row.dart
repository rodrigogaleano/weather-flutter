import 'package:flutter/material.dart';
import 'package:rg_design_system/rg_design_system.dart';
import 'package:weather_flutter/domain/models/location.dart';

class SearchResultRow extends StatelessWidget {
  const SearchResultRow({
    required this.location,
    required this.onTap,
    super.key,
  });

  final Location location;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Built here rather than in the ARB: the geocoder omits the region for some
    // places, and the separator is punctuation in every locale.
    final place = [
      location.region,
      location.country,
    ].whereType<String>().join(' · ');

    return RGListRow.secondary(
      title: location.name,
      subtitle: place.isEmpty ? null : place,
      onTap: onTap,
    );
  }
}
