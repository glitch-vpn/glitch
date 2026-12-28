// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/result.dart';
import '../../../core/ui/external_input_hold.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/routing_link_import.dart';

/// What [RoutingImportFlow.submit] did, for the caller that owns the container.
sealed class RoutingImportSubmission {
  const RoutingImportSubmission();
}

/// The group exists; the container closes.
final class RoutingImportAdded extends RoutingImportSubmission {
  const RoutingImportAdded();
}

/// Another group answers to the name: the field says so and the container stays.
final class RoutingImportNameTaken extends RoutingImportSubmission {
  const RoutingImportNameTaken();
}

/// The import was refused, so there is no group; the container closes with the
/// failure.
final class RoutingImportRefused extends RoutingImportSubmission {
  const RoutingImportRefused(this.failure);

  final RepositoryFailure failure;
}

/// The state of the «Import routing profile» drawer (AS9, AP8, AM11): the one
/// thing it asks, the group's name, and whether another group has it. Nothing is
/// written before [submit].
typedef RoutingGroupCreator =
    Future<Result<int, RepositoryFailure>> Function(
      RoutingLinkImport link,
      String name,
    );

class RoutingImportFlow extends ChangeNotifier {
  RoutingImportFlow({required this.link, required RoutingGroupCreator create})
    : _create = create {
    name.text = link.suggestedName ?? '';
    _lastName = name.text;
    name.addListener(_onName);
  }

  final RoutingLinkImport link;
  final RoutingGroupCreator _create;

  final TextEditingController name = TextEditingController();
  late final ExternalInputHold _inputHold = ExternalInputHold(notifyListeners);

  bool _nameTaken = false;
  bool _adding = false;
  bool _disposed = false;
  late String _lastName;

  /// A name another group has, as the last submit found it. It clears with the
  /// next edit of the name.
  bool get nameTaken => _nameTaken;
  bool get adding => _adding;
  bool get canAdd => name.text.trim().isNotEmpty && !_adding;

  /// Takes no input until the panel stands: a press meant for what was there
  /// before it must not reach Add.
  void holdInput() => _inputHold.start();
  bool get inputHeld => _inputHold.held;
  void endInputTransition() => _inputHold.transitionEnded();

  void _onName() {
    if (name.text == _lastName) return;
    _lastName = name.text;
    _nameTaken = false;
    notifyListeners();
  }

  Future<RoutingImportSubmission> submit() async {
    if (!canAdd) return const RoutingImportRefused(RuleGroupNameEmpty());

    _adding = true;
    notifyListeners();
    final result = await _create(link, name.text);
    _adding = false;
    if (!_disposed) notifyListeners();

    return switch (result) {
      Ok() => const RoutingImportAdded(),
      Err(failure: RuleGroupNameTaken()) => _taken(),
      Err(:final failure) => RoutingImportRefused(failure),
    };
  }

  RoutingImportSubmission _taken() {
    _nameTaken = true;
    if (!_disposed) notifyListeners();
    return const RoutingImportNameTaken();
  }

  @override
  void dispose() {
    _disposed = true;
    _inputHold.dispose();
    name
      ..removeListener(_onName)
      ..dispose();
    super.dispose();
  }
}
