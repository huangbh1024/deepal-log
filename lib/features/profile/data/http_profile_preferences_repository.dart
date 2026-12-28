import '../../../core/network/api_client.dart';
import '../domain/profile_models.dart';
import 'http_profile_repository.dart';
import 'profile_preferences_repository.dart';

/// deepal-log-api 实现：`PATCH /api/profile/preferences`。
class HttpProfilePreferencesRepository implements ProfilePreferencesRepository {
  HttpProfilePreferencesRepository(this._client);

  final ApiClient _client;

  @override
  Future<ProfilePreferences> updatePreferences(PreferencesPatch patch) async {
    final json = await _client.patchJson(
      '/api/profile/preferences',
      patch.toJson(),
    );
    return decodeResponse(() => parseProfilePreferences(json));
  }
}
