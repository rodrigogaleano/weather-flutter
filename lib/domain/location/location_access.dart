/// [unknown] is only the value a caller holds before its first read: the
/// platform always answers one of the other two.
enum LocationAccess { unknown, granted, denied }
