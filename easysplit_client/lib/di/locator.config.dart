// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../common/repositories/implementations/local_guide_repository.dart'
    as _i31;
import '../common/repositories/implementations/sqlite_friends_repository.dart'
    as _i688;
import '../common/repositories/implementations/sqlite_history_repository.dart'
    as _i841;
import '../common/repositories/interfaces/friends_repository.dart' as _i582;
import '../common/repositories/interfaces/guide_repository.dart' as _i743;
import '../common/repositories/interfaces/history_repository.dart' as _i331;
import '../common/services/bill_export_service.dart' as _i583;
import '../common/services/implementations/app_image_service.dart' as _i981;
import '../common/services/implementations/cloud_api_service.dart' as _i786;
import '../common/services/implementations/haptic_vibration_service.dart'
    as _i948;
import '../common/services/interfaces/api_service.dart' as _i687;
import '../common/services/interfaces/image_service.dart' as _i1045;
import '../common/services/interfaces/vibration_service.dart' as _i125;
import '../common/stores/app_store.dart' as _i616;
import '../common/stores/guide_store.dart' as _i680;
import '../modules/bills/stores/item_card_store.dart' as _i64;
import '../modules/bills/stores/receipt_store.dart' as _i848;
import '../modules/friends/stores/friend_store.dart' as _i834;
import '../modules/home/stores/history_store.dart' as _i820;
import '../modules/images/stores/camera_store.dart' as _i473;
import '../modules/images/stores/image_store.dart' as _i262;
import '../modules/sample/stores/sample_help_store.dart' as _i62;
import 'database/database_client.dart' as _i359;

// initializes the registration of main-scope dependencies inside of GetIt
_i174.GetIt $initGetIt(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) {
  final gh = _i526.GetItHelper(
    getIt,
    environment,
    environmentFilter,
  );
  gh.singleton<_i616.AppStore>(() => _i616.AppStore());
  gh.singleton<_i64.ItemCardStore>(() => _i64.ItemCardStore());
  gh.singleton<_i848.ReceiptStore>(() => _i848.ReceiptStore());
  gh.lazySingleton<_i583.BillExportService>(() => _i583.BillExportService());
  gh.singleton<_i743.GuideRepository>(() => _i31.LocalGuideRepository());
  gh.singleton<_i125.VibrationService>(() => _i948.HapticVibrationService());
  gh.singleton<_i687.ApiService>(() => _i786.CloudApiService());
  gh.singleton<_i359.DatabaseClient>(() => _i359.SqliteDatabaseClient());
  gh.singleton<_i1045.ImageService>(() => _i981.AppImageService());
  gh.lazySingleton<_i62.SampleHelpStore>(
      () => _i62.SampleHelpStore(gh<_i1045.ImageService>()));
  gh.singleton<_i473.CameraStore>(
      () => _i473.CameraStore(gh<_i1045.ImageService>()));
  gh.singleton<_i262.ImageStore>(() => _i262.ImageStore(
        gh<_i1045.ImageService>(),
        gh<_i687.ApiService>(),
        gh<_i848.ReceiptStore>(),
      ));
  gh.singleton<_i680.GuideStore>(
      () => _i680.GuideStore(gh<_i743.GuideRepository>()));
  gh.lazySingleton<_i331.HistoryRepository>(
      () => _i841.SqliteHistoryRepository.of(gh<_i359.DatabaseClient>()));
  gh.lazySingleton<_i582.FriendsRepository>(
      () => _i688.SqliteFriendsRepository.of(gh<_i359.DatabaseClient>()));
  gh.singleton<_i820.HistoryStore>(
      () => _i820.HistoryStore(gh<_i331.HistoryRepository>()));
  gh.lazySingleton<_i834.FriendStore>(
      () => _i834.FriendStore(gh<_i582.FriendsRepository>()));
  return getIt;
}
