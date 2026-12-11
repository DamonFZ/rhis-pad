import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rhis_pad/core/storage/app_preferences.dart';
import 'package:rhis_pad/features/auth/data/auth_api.dart';
import 'package:rhis_pad/features/auth/models/auth_models.dart';
import 'package:rhis_pad/features/dictionaries/data/dictionary_api.dart';
import 'package:rhis_pad/features/patients/data/patients_api.dart';
import 'package:rhis_pad/features/patients/models/patient_models.dart';
import 'package:rhis_pad/main.dart';

void main() {
  testWidgets('横屏主框架可切换模块并通过 PIN 退出演示模式', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const user = AuthUser(id: 1, name: '验收员工');
    const session = AuthSession(
      user: user,
      deviceName: '门店1号Pad',
      abilities: [],
    );
    SharedPreferences.setMockInitialValues({
      PreferenceKeys.authToken: 'test-token',
      PreferenceKeys.cachedAuthSession: jsonEncode(session.toJson()),
      PreferenceKeys.deviceName: '门店1号Pad',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          authApiProvider.overrideWithValue(_FakeAuthApi(session)),
          dictionaryApiProvider.overrideWithValue(_FakeDictionaryApi()),
          patientsApiProvider.overrideWithValue(_FakePatientsApi()),
        ],
        child: const RhisPadApp(),
      ),
    );
    await tester.pump();

    expect(find.text('预约看板').first, findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('门店1号Pad'), findsOneWidget);

    await tester.tap(find.text('客户档案').first);
    await tester.pump();
    expect(find.text('客户档案').last, findsOneWidget);
    expect(find.textContaining('搜索姓名'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('退出演示模式'), findsOneWidget);

    await tester.tap(find.text('退出演示模式'));
    await tester.pumpAndSettle();
    expect(find.text('请输入 4 位门店管理 PIN 码'), findsOneWidget);

    for (final digit in ['0', '0', '0', '0']) {
      await tester.tap(find.widgetWithText(OutlinedButton, digit).last);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('PIN 码错误，请重新输入'), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    for (final digit in ['8', '8', '8', '8']) {
      await tester.tap(find.widgetWithText(OutlinedButton, digit).last);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('请输入 4 位门店管理 PIN 码'), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);
  });
}

class _FakeAuthApi implements AuthApi {
  _FakeAuthApi(this.session);

  final AuthSession session;

  @override
  Future<AuthSession> me() async => session;

  @override
  Future<LoginResult> login({
    required String account,
    required String password,
    required String deviceName,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}

class _FakeDictionaryApi implements DictionaryApi {
  @override
  Future<Map<String, dynamic>> init() async => const {
    'employees': <dynamic>[],
    'rehab_packages': <dynamic>[],
    'campaigns': <dynamic>[],
    'assessment_dictionary': <String, dynamic>{},
    'appointment_statuses': <dynamic>[],
    'consumption_source_types': <dynamic>[],
  };
}

class _FakePatientsApi implements PatientsApi {
  @override
  Future<PatientListResponse> list({
    String keyword = '',
    int page = 1,
    int perPage = 20,
  }) async {
    return PatientListResponse(
      list: const [],
      pagination: const Pagination(
        currentPage: 1,
        perPage: 20,
        total: 0,
        totalPages: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<PatientDetailResponse> detail(int id) async {
    return PatientDetailResponse(
      patient: const PatientSummary(id: 1, patientId: 'P001', name: '测试客户'),
      packages: const [],
      recentConsumptions: const [],
    );
  }

  @override
  Future<PatientSummary> create(CreatePatientRequest request) async =>
      throw UnimplementedError();

  @override
  Future<PatientPackage> purchase({
    required int patientId,
    required int rehabPackageId,
    required List<int> salesEmployeeIds,
    required int salesType,
    String? purchaseDate,
  }) async =>
      throw UnimplementedError();

  @override
  Future<PatientPackage> upgrade({
    required int patientId,
    required int packageId,
    required int rehabPackageId,
    required List<int> salesEmployeeIds,
    required int salesType,
    int? usedSessions,
    String? diff,
  }) async =>
      throw UnimplementedError();
}
