import 'dart:convert';

import 'package:deepal_log/features/bills/data/bill_repository.dart';
import 'package:deepal_log/features/bills/data/mock_bill_repository.dart';
import 'package:deepal_log/features/bills/domain/providers.dart';
import 'package:deepal_log/features/energy/data/energy_repository.dart';
import 'package:deepal_log/features/energy/data/mock_energy_repository.dart';
import 'package:deepal_log/features/energy/data/ocr_demo_receipts.dart';
import 'package:deepal_log/features/energy/data/record_repository.dart';
import 'package:deepal_log/features/energy/domain/providers.dart';
import 'package:deepal_log/features/energy/domain/record_energy_models.dart';
import 'package:deepal_log/features/profile/data/mock_profile_repository.dart';
import 'package:deepal_log/features/profile/data/profile_preferences_repository.dart';
import 'package:deepal_log/features/profile/data/profile_repository.dart';
import 'package:deepal_log/features/profile/domain/profile_models.dart';
import 'package:deepal_log/features/profile/domain/providers.dart';
import 'package:deepal_log/features/stats/data/mock_stats_repository.dart';
import 'package:deepal_log/features/stats/data/stats_repository.dart';
import 'package:deepal_log/features/stats/domain/providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'auth_session.dart';

/// 页面测试的默认依赖：四份总览走零延迟 Mock，写入走内存假实现。
///
/// App 的 IndexedStack 会同时构建四个 Tab，所以每个页面测试都得覆盖全部仓库，
/// 否则未覆盖的那几个会真的去请求 deepal-log-api。
/// 默认已登录（直接进主壳）；登录页测试传 `signedIn: false` 从登录页开始。
List<Override> appOverrides({
  EnergyRepository? energy,
  BillRepository? bill,
  StatsRepository? stats,
  ProfileRepository? profile,
  RecordRepository? record,
  ProfilePreferencesRepository? preferences,
  bool signedIn = true,
}) => [
  if (signedIn) signedInAuthOverride(),
  energyRepositoryProvider.overrideWithValue(
    energy ?? MockEnergyRepository(delay: Duration.zero),
  ),
  billRepositoryProvider.overrideWithValue(
    bill ?? MockBillRepository(delay: Duration.zero),
  ),
  statsRepositoryProvider.overrideWithValue(
    stats ?? MockStatsRepository(delay: Duration.zero),
  ),
  profileRepositoryProvider.overrideWithValue(
    profile ?? MockProfileRepository(delay: Duration.zero),
  ),
  recordRepositoryProvider.overrideWithValue(record ?? FakeRecordRepository()),
  profilePreferencesRepositoryProvider.overrideWithValue(
    preferences ?? FakeProfilePreferencesRepository(),
  ),
];

/// 记一笔 / OCR 的假仓库：不发请求，只记下调用并返回示例票据。
class FakeRecordRepository implements RecordRepository {
  final List<RecordEnergyDraft> created = [];
  int ocrCalls = 0;

  /// 非空时 [createRecord] / [recognizeReceipt] 直接抛出，用来验证失败提示。
  Object? createError;
  Object? recognizeError;

  @override
  Future<void> createRecord(RecordEnergyDraft draft) async {
    final error = createError;
    if (error != null) {
      throw error;
    }
    created.add(draft);
  }

  @override
  Future<OcrReceiptSample> recognizeReceipt({
    required List<int> bytes,
    required String filename,
  }) async {
    final error = recognizeError;
    if (error != null) {
      throw error;
    }
    ocrCalls++;
    // 与后端 DemoRecognizer 一致：按上传图片内容哈希命中三张示例票据，
    // 这里简化为按下标比对内置示例图片。
    for (var i = 0; i < ocrDemoReceipts.length; i++) {
      if (_sameBytes(bytes, base64Decode(ocrDemoReceipts[i].base64Png))) {
        return OcrReceiptSample.samples[i];
      }
    }
    return OcrReceiptSample.samples.first;
  }

  bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}

/// 偏好开关的假仓库：在内存里应用 PATCH 并返回最新开关。
class FakeProfilePreferencesRepository implements ProfilePreferencesRepository {
  ProfilePreferences preferences = const ProfilePreferences(
    autoValleyRecognition: true,
    highPriceAlert: true,
    ocrAutoClassify: true,
  );
  final List<PreferencesPatch> patches = [];

  /// 非空时 [updatePreferences] 直接抛出，用来验证失败回滚。
  Object? error;

  @override
  Future<ProfilePreferences> updatePreferences(PreferencesPatch patch) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    patches.add(patch);
    preferences = preferences.copyWith(
      autoValleyRecognition: patch.autoValleyRecognition,
      highPriceAlert: patch.highPriceAlert,
      ocrAutoClassify: patch.ocrAutoClassify,
    );
    return preferences;
  }
}
