enum EnvVar {
  databaseKey,
  databaseUrl,
  twitchClientId,
  twitchClientSecret,
  pathEtl,
  pathForgottenLandApi,
  pathTibiaArchive,
  pathTibiaArchiveApi,
  pathTibiaDataApi,
  pathTibiaDataApiSelfHosted,
}

/// Thrown when a required environment variable is missing (or blank).
/// A proper [Exception], so it is caught by `on Exception` handlers and
/// carries a stack trace — unlike throwing a raw [String].
class MissingEnvException implements Exception {
  final EnvVar variable;

  const MissingEnvException(this.variable);

  @override
  String toString() => 'Missing required environment variable: ${variable.name}';
}

class Env {
  final Map<String, String?> _map = <String, String?>{};

  String? operator [](EnvVar key) => _map[key.name];

  Env({
    required Map<String, String> env,
    required List<EnvVar> required,
  }) {
    _map.addAll(env);

    if (required.isNotEmpty) {
      for (final EnvVar v in required) {
        final String? value = _map[v.name];
        if (value == null || value.trim().isEmpty) throw MissingEnvException(v);
      }
    }
  }
}
