import 'package:easysplit_flutter/common/repositories/interfaces/guide_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:mobx/mobx.dart';

part 'guide_store.g.dart';

@Singleton()
class GuideStore = GuideStoreBase with _$GuideStore;

abstract class GuideStoreBase with Store {
  final GuideRepository _guideRepository;

  @readonly
  GuideState _homeGuideState = GuideState.notViewed;

  @readonly
  GuideState _splitGuideState = GuideState.notViewed;

  @readonly
  bool _isSampleHelpDismissed = false;

  GuideStoreBase(this._guideRepository) {
    _guideRepository.homeGuideState.listen((state) {
      _homeGuideState = state;
    });

    _guideRepository.splitGuideState.listen((state) {
      _splitGuideState = state;
    });

    _guideRepository.sampleHelpDismissed.listen((dismissed) {
      _isSampleHelpDismissed = dismissed;
    });
  }

  @action
  Future<void> setHomeGuideViewed() async {
    await _guideRepository.setHomeGuideViewed();
  }

  @action
  Future<void> setSplitGuideViewed() async {
    await _guideRepository.setSplitGuideViewed();
  }

  @action
  Future<void> dismissSampleHelp() async {
    await _guideRepository.setSampleHelpDismissed();
  }
}
