import '../../../core/network/api_client.dart';
import '../../../core/network/json_decode.dart';
import '../domain/profile_models.dart';
import 'profile_repository.dart';

/// deepal-log-api 实现：`GET /api/profile/overview`。
class HttpProfileRepository implements ProfileRepository {
  HttpProfileRepository(this._client);

  final ApiClient _client;

  @override
  Future<ProfileOverview> fetchOverview() async {
    final json = await _client.getJson('/api/profile/overview');
    return decodeResponse(() => parseProfileOverview(json));
  }
}

/// 接口 JSON → [ProfileOverview]；字段缺失或类型不符时抛 [FormatException]。
ProfileOverview parseProfileOverview(Map<String, dynamic> json) {
  final owner = jsonObject(json['owner'], 'owner');
  final calibration = jsonObject(json['calibration'], 'calibration');
  final budget = jsonObject(json['budget'], 'budget');
  final appIdentity = jsonObject(json['appIdentity'], 'appIdentity');
  return ProfileOverview(
    vehicleStatusLabel: jsonString(
      json['vehicleStatusLabel'],
      'vehicleStatusLabel',
    ),
    unreadNotifications: jsonInt(
      json['unreadNotifications'],
      'unreadNotifications',
    ),
    owner: OwnerProfile(
      name: jsonString(owner['name'], 'owner.name'),
      streakDays: jsonInt(owner['streakDays'], 'owner.streakDays'),
      vehicleName: jsonString(owner['vehicleName'], 'owner.vehicleName'),
      energyType: jsonString(owner['energyType'], 'owner.energyType'),
      plate: jsonString(owner['plate'], 'owner.plate'),
      totalKm: jsonInt(owner['totalKm'], 'owner.totalKm'),
      savedCents: jsonInt(owner['savedCents'], 'owner.savedCents'),
      carbonReducedKg: jsonInt(
        owner['carbonReducedKg'],
        'owner.carbonReducedKg',
      ),
    ),
    calibration: VehicleCalibration(
      batteryKwh: jsonDouble(
        calibration['batteryKwh'],
        'calibration.batteryKwh',
      ),
      officialKwhPer100Km: jsonDouble(
        calibration['officialKwhPer100Km'],
        'calibration.officialKwhPer100Km',
      ),
    ),
    budget: MonthlyBudget(
      spentCents: jsonInt(budget['spentCents'], 'budget.spentCents'),
      budgetCents: jsonInt(budget['budgetCents'], 'budget.budgetCents'),
    ),
    rates: [
      for (final item in jsonArray(json['rates'], 'rates')) _parseRate(item),
    ],
    preferences: parseProfilePreferences(
      jsonObject(json['preferences'], 'preferences'),
    ),
    managementItems: [
      for (final item in jsonArray(json['managementItems'], 'managementItems'))
        _parseManagementItem(item),
    ],
    appIdentity: AppIdentity(
      name: jsonString(appIdentity['name'], 'appIdentity.name'),
      version: jsonString(appIdentity['version'], 'appIdentity.version'),
      syncNote: jsonString(appIdentity['syncNote'], 'appIdentity.syncNote'),
      badge: jsonString(appIdentity['badge'], 'appIdentity.badge'),
    ),
  );
}

/// 接口 JSON → [ProfilePreferences]（`GET overview` 与 `PATCH preferences` 共用）。
ProfilePreferences parseProfilePreferences(Map<String, dynamic> json) {
  return ProfilePreferences(
    autoValleyRecognition: jsonBool(
      json['autoValleyRecognition'],
      'preferences.autoValleyRecognition',
    ),
    highPriceAlert: jsonBool(
      json['highPriceAlert'],
      'preferences.highPriceAlert',
    ),
    ocrAutoClassify: jsonBool(
      json['ocrAutoClassify'],
      'preferences.ocrAutoClassify',
    ),
  );
}

ElectricityRate _parseRate(Object? raw) {
  final json = jsonObject(raw, 'rates[]');
  return ElectricityRate(
    kind: jsonEnum(ElectricityRateKind.values, json['kind'], 'rates[].kind'),
    label: jsonString(json['label'], 'rates[].label'),
    priceCentsPerKwh: jsonInt(
      json['priceCentsPerKwh'],
      'rates[].priceCentsPerKwh',
    ),
    windowLabel: jsonString(json['windowLabel'], 'rates[].windowLabel'),
  );
}

ManagementItem _parseManagementItem(Object? raw) {
  final json = jsonObject(raw, 'managementItems[]');
  return ManagementItem(
    kind: jsonEnum(
      ManagementItemKind.values,
      json['kind'],
      'managementItems[].kind',
    ),
    title: jsonString(json['title'], 'managementItems[].title'),
    subtitle: jsonString(json['subtitle'], 'managementItems[].subtitle'),
  );
}
