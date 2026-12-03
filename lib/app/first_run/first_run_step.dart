// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/layout/shell_mode.dart';

/// A step of the first run (K44), in the order they come.
enum FirstRunStep { add, look, mode }

/// The steps a shell takes. The television has one Home and no Advanced
/// settings (K43), so only [FirstRunStep.add] is left there; a launch through
/// a provider's import link leaves it out, the import being under way.
List<FirstRunStep> firstRunStepsFor(ShellMode mode, {required bool imported}) =>
    mode.isTelevision
        ? const [FirstRunStep.add]
        : [
          if (!imported) FirstRunStep.add,
          FirstRunStep.look,
          FirstRunStep.mode,
        ];
