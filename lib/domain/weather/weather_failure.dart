/// A search that matched no city is not a failure: it succeeds with an empty
/// list. Only [network] drives the offline banner.
enum WeatherFailure { network, badResponse, unknown }
