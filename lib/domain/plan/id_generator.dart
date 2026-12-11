/// Creates ids for new records. The app uses UUID v4 strings (the
/// implementation lives in `lib/data`); tests inject predictable ids.
abstract interface class IdGenerator {
  String newId();
}
