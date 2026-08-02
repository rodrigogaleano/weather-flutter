enum TemperatureUnit {
  celsius('°C'),
  fahrenheit('°F');

  const TemperatureUnit(this.symbol);

  final String symbol;

  double fromCelsius(double value) => switch (this) {
    TemperatureUnit.celsius => value,
    TemperatureUnit.fahrenheit => value * 9 / 5 + 32,
  };
}
