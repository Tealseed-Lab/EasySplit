import 'package:injectable/injectable.dart';
import 'package:mobx/mobx.dart';
import 'package:package_info_plus/package_info_plus.dart';

part 'app_store.g.dart';

@Singleton()
class AppStore = AppStoreBase with _$AppStore;

abstract class AppStoreBase with Store {
  @readonly
  String _appVersion = '';

  @action
  Future<void> fetchAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    _appVersion = packageInfo.version;
  }
}
