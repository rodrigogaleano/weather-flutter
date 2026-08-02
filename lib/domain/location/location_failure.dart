/// Location services being off lands on [permissionDenied] too: the cause
/// differs but the recovery is the same, and the design draws one screen.
enum LocationFailure { permissionDenied, unavailable }
