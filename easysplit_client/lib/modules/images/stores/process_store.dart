import 'package:mobx/mobx.dart';

part 'process_store.g.dart';

/// Per-screen state of the scan animation. Not registered in DI: the
/// transition page and its waiting text each create their own, so every
/// scan starts fresh.
class ProcessStore = ProcessStoreBase with _$ProcessStore;

abstract class ProcessStoreBase with Store {
  @readonly
  bool _showAnimationBar = true;

  @readonly
  bool _loopingLastText = false;

  @action
  void setLoopingLastText(bool value) => _loopingLastText = value;

  @action
  void setShowAnimationBar(bool value) => _showAnimationBar = value;
}
