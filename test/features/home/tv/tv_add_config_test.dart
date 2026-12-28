// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/tv_screen.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/base64_text.dart';
import '../../../support/fixtures.dart';
import '../../../support/inspector_host.dart' show reduceMotion;
import '../../../support/no_servers_store.dart';
import '../../../support/pump_screen.dart';
import '../../../support/subscription_details_fixture.dart';
import '../../../support/tv_add_harness.dart';
import '../../../support/tv_harness.dart';

// The television's add flow (TV18, TV20, TV21): the D-pad's order, the Back
// chain with «Stop adding?», what a picked file and a routing link lead to, and
// what Add stores. The system keyboard over TV20 is not drawn by a widget test,
// so a typed link is entered into the field directly and Done is the field's
// own action.

final _t = AppLocale.en.translations;

/// A routing link, which the routing import takes and the flow does not add.
final _routingLink =
    'glitch://routing/add/'
    '${base64.encode(utf8.encode(jsonEncode({
      'proxy': ['example.org'],
    })))}';

Finder _text(String text) => find.text(text);

String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

Future<void> _typeLink(WidgetTester tester, String link) async {
  await enterLink(tester, link);
  await pressKeyboardDone(tester);
}

/// Expects [finder] to stand wholly in the lead column, inside the safe area.
void _expectInLead(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  const scale = 1.25;
  final view = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(rect.left, greaterThanOrEqualTo(TvLayout.safeHorizontal));
  expect(
    rect.right,
    lessThanOrEqualTo(TvLayout.safeHorizontal + TvLayout.leadWidth * scale),
  );
  expect(rect.bottom, lessThanOrEqualTo(view.height - TvLayout.safeVertical));
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'TV18 offers no Import from file where nothing opens a document',
    (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, canPickFile: false);

        expect(_text(_t.addConfig.tvImportFromFile), findsNothing);
        expect(_focused(), _t.addConfig.tvReceiveFromPhone);
      });
    },
  );

  testWidgets('TV18 holds the D-pad on the first way, and down walks on', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);

      expect(_text(_t.addConfig.title), findsOneWidget);
      expect(_focused(), _t.addConfig.tvReceiveFromPhone);

      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(_focused(), _t.addConfig.tvImportFromFile);

      await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(_focused(), _t.addConfig.tvTypeLink);
    });
  });

  testWidgets('right on a way of TV18 leaves the D-pad where it was', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);

      expect(_focused(), _t.addConfig.tvReceiveFromPhone);
      expect(_text(_t.addConfig.title), findsOneWidget);
    });
  });

  testWidgets('Back from TV18 returns to the page that opened it', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await pressBack(tester);

      expect(find.byKey(tvAddOpener), findsOneWidget);
      expect(_text(_t.addConfig.title), findsNothing);
    });
  });

  testWidgets('OK on Type a link opens the overlay over TV18 with the field '
      'empty', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);

      expect(find.byType(GlitchField), findsOneWidget);
      expect(_text(_t.addConfig.tvFieldPlaceholder), findsOneWidget);
      expect(_text(_t.addConfig.tvImportFromFile), findsOneWidget);
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });
  });

  testWidgets('the first Back hides the keyboard, the second closes and keeps '
      'nothing', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await enterLink(tester, tvAddedLink);

      await pressBack(tester);
      expect(_text(_t.common.save), findsOneWidget);
      expect(_focused(), _t.common.save);

      await pressBack(tester);

      expect(find.byType(GlitchField), findsNothing);
      expect(_text(_t.addConfig.tvImportFromFile), findsOneWidget);
      expect(_focused(), _t.addConfig.tvTypeLink);

      await openTypeLink(tester);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
    });
  });

  testWidgets('Save with a link that reads goes to step 2.2', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await enterLink(tester, tvAddedLink);
      await pressBack(tester);

      await pressKeys(tester, [LogicalKeyboardKey.select]);

      expect(_focused(), _t.addConfig.submit);
    });
  });

  testWidgets('a link that does not read stays open with the message', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);

      await _typeLink(tester, 'not a link');

      expect(find.byType(GlitchField), findsOneWidget);
      expect(_text(_t.configImport.malformedLink), findsOneWidget);
      expect(_text(_t.addConfig.submit), findsNothing);

      await enterLink(tester, 'not a link either');
      expect(_text(_t.configImport.malformedLink), findsNothing);
    });
  });

  testWidgets('Done on an empty field acts as Cancel', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);

      await pressKeyboardDone(tester);

      expect(find.byType(GlitchField), findsNothing);
      expect(_focused(), _t.addConfig.tvTypeLink);
    });
  });

  testWidgets('a typed link opens step 2.2 with Add holding the ring', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);

      await _typeLink(tester, tvAddedLink);

      expect(_focused(), _t.addConfig.submit);
      expect(_text(_t.accessibility.paste), findsNothing);
    });
  });

  testWidgets('Back from step 2.2 asks «Stop adding?», and Stop leaves', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedLink);

      await pressBack(tester);
      expect(_text(_t.addConfig.exit.title), findsOneWidget);

      await tester.tap(_text(_t.common.cancel));
      await pumpFrames(tester);
      expect(_text(_t.addConfig.exit.title), findsNothing);
      expect(_text(_t.addConfig.submit), findsOneWidget);

      await pressBack(tester);
      await tester.tap(_text(_t.addConfig.exit.verb));
      await pumpFrames(tester);
      expect(find.byKey(tvAddOpener), findsOneWidget);
    });
  });

  group('the config text of TV21', () {
    Future<void> openConfigText(WidgetTester tester) async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedServer);
      await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
    }

    String shownConfig(WidgetTester tester) =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.text;

    testWidgets('comes before Add in the D-pad order, and the formats toggle '
        'is no stop between them', (tester) async {
      await underAndroid(() async {
        await openConfigText(tester);
        expect(_focused(), _t.addConfig.tvFieldPlaceholder);

        await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
        expect(_focused(), _t.addConfig.submit);
      });
    });

    testWidgets('is a stop whose OK opens the overlay with the config', (
      tester,
    ) async {
      await underAndroid(() async {
        await openConfigText(tester);
        expect(_focused(), _t.addConfig.tvFieldPlaceholder);
        expect(tester.testTextInput.hasAnyClients, isFalse);

        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(tester.testTextInput.hasAnyClients, isTrue);
        expect(
          find.descendant(
            of: find.byType(TextField).last,
            matching: find.text(tvAddedServer),
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('Done with another config that reads replaces it', (
      tester,
    ) async {
      await underAndroid(() async {
        await openConfigText(tester);
        await pressKeys(tester, [LogicalKeyboardKey.select]);

        await enterLink(tester, tvAddedLink);
        await pressKeyboardDone(tester);

        expect(find.byType(TextField), findsOneWidget);
        expect(shownConfig(tester), tvAddedLink);
        expect(_focused(), _t.addConfig.tvFieldPlaceholder);
      });
    });

    testWidgets('Cancel after a text that does not read restores the config', (
      tester,
    ) async {
      await underAndroid(() async {
        await openConfigText(tester);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        await enterLink(tester, 'not a config');
        await pressKeyboardDone(tester);
        expect(_text(_t.configImport.malformedLink), findsOneWidget);

        await pressBack(tester);
        await pressBack(tester);

        expect(shownConfig(tester), tvAddedServer);
        expect(_text(_t.addConfig.submit), findsOneWidget);
      });
    });

    final closesUnchanged = <String, Future<void> Function(WidgetTester)>{
      'Back, then Back': (tester) async {
        await pressBack(tester);
        await pressBack(tester);
      },
      'Back, then Cancel': (tester) async {
        await pressBack(tester);
        await pressKeys(tester, [
          LogicalKeyboardKey.arrowLeft,
          LogicalKeyboardKey.select,
        ]);
      },
      'Back, then Save on the same text': (tester) async {
        await pressBack(tester);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
      },
      'Done on the same text': pressKeyboardDone,
      'Done on an emptied field': (tester) async {
        await typeOnKeyboard(tester, '');
        await pressKeyboardDone(tester);
      },
    };
    closesUnchanged.forEach((name, close) {
      testWidgets('$name leaves Add storing the config', (tester) async {
        await underAndroid(() async {
          await openConfigText(tester);
          await pressKeys(tester, [LogicalKeyboardKey.select]);

          await close(tester);
          await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
          expect(_focused(), _t.addConfig.submit);
          await pressKeys(tester, [LogicalKeyboardKey.select]);

          expect(RecordingAddController.stored, [tvAddedServer]);
        });
      });
    });
  });

  testWidgets('Add stores a config and returns to Home', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedServer);
      expect(RecordingAddController.stored, isEmpty);

      await pressKeys(tester, [LogicalKeyboardKey.select]);

      expect(RecordingAddController.stored, [tvAddedServer]);
      expect(find.byKey(tvAddOpener), findsOneWidget);
    });
  });

  testWidgets('Add of a server already in the group tells so in a toast that '
      'stays with animations disabled', (tester) async {
    await underAndroid(() async {
      reduceMotion(tester);
      await pumpTvAdd(tester);
      RecordingAddController.addConfigsOutcome = const AddConfigOutcome(
        added: 0,
        duplicates: 1,
        rejected: [],
        unstored: [],
      );
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedServer);

      await pressKeys(tester, [LogicalKeyboardKey.select]);
      // The countdown restarts after the first frame, which starts its clock.
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(seconds: 1));

      expect(_text(_t.addConfig.duplicates(count: 1)), findsOneWidget);
    });
  });

  testWidgets('Back from a config that reads asks nothing', (tester) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedServer);

      await pressBack(tester);

      expect(find.byKey(tvAddOpener), findsOneWidget);
      expect(RecordingAddController.stored, isEmpty);
    });
  });

  group('Import from file', () {
    testWidgets('leads to step 2.2 and stores nothing before Add', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, picked: const PickedText(tvAddedServer));
        await openImportFromFile(tester);

        expect(_text(_t.addConfig.submit), findsOneWidget);
        expect(_focused(), _t.addConfig.submit);
        expect(RecordingAddController.stored, isEmpty);

        await pressKeys(tester, [LogicalKeyboardKey.select]);
        expect(RecordingAddController.stored, [tvAddedServer]);
      });
    });

    testWidgets('stays on TV18 when nothing was picked', (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openImportFromFile(tester);

        expect(_text(_t.addConfig.tvImportFromFile), findsOneWidget);
        expect(_text(_t.addConfig.submit), findsNothing);
      });
    });

    testWidgets('a file that does not read stays on TV18 with the message '
        'under the row', (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, picked: const PickedUnreadable());
        await openImportFromFile(tester);

        expect(find.byType(GlitchField), findsNothing);
        expect(_text(_t.addConfig.tvFileUnreadable), findsOneWidget);
        expect(_focused(), _t.addConfig.tvImportFromFile);
        expect(_text(_t.addConfig.submit), findsNothing);

        await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
        expect(_text(_t.addConfig.tvFileUnreadable), findsNothing);
      });
    });

    testWidgets('a text that does not read stays on TV18 with the message', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, picked: const PickedText('not a config'));
        await openImportFromFile(tester);

        expect(find.byType(GlitchField), findsNothing);
        expect(_text(_t.addConfig.tvFileUnreadable), findsOneWidget);
      });
    });

    testWidgets('a routing link goes to the routing import, not to Add', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, picked: PickedText(_routingLink));
        await openImportFromFile(tester);

        expect(routingProfilesHandedOn, hasLength(1));
        expect(_text(_t.addConfig.tvImportFromFile), findsOneWidget);
        expect(_text(_t.addConfig.submit), findsNothing);
        expect(_focused(), _t.addConfig.tvImportFromFile);
      });
    });
  });

  group('Import from file after a typed link left unsaved', () {
    Future<void> importAfterTypedLink(WidgetTester tester) async {
      await openTypeLink(tester);
      await enterLink(tester, tvAddedLink);
      await pressBack(tester);
      await pressBack(tester);
      await pressKeys(tester, [
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.select,
      ]);
    }

    testWidgets('a file that does not read shows its message with Add gone', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, picked: const PickedUnreadable());
        await importAfterTypedLink(tester);

        expect(_text(_t.addConfig.tvFileUnreadable), findsOneWidget);
        expect(_text(_t.addConfig.submit), findsNothing);
      });
    });

    testWidgets('a routing link is handed on and opens nothing', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, picked: PickedText(_routingLink));
        await importAfterTypedLink(tester);

        expect(routingProfilesHandedOn, hasLength(1));
        expect(_text(_t.addConfig.submit), findsNothing);
        expect(_text(_t.addConfig.tvImportFromFile), findsOneWidget);
      });
    });

    testWidgets('a file as long as the field is not read as typed', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(
          tester,
          picked: PickedText(tvAddedLink.replaceFirst('https', 'hxxps')),
        );
        await importAfterTypedLink(tester);

        expect(_text(_t.addConfig.tvFileUnreadable), findsOneWidget);
        expect(_text(_t.addConfig.submit), findsNothing);
      });
    });
  });

  testWidgets('a routing link entered on TV20 goes to the routing import', (
    tester,
  ) async {
    await underAndroid(() async {
      await pumpTvAdd(tester);
      await openTypeLink(tester);

      await _typeLink(tester, _routingLink);

      expect(routingProfilesHandedOn, hasLength(1));
      expect(_text(_t.addConfig.submit), findsNothing);
    });
  });

  group('the first fetch', () {
    testWidgets('leaves the D-pad on the loading button', (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);

        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(_text(_t.addConfig.fetching), findsOneWidget);
        expect(_focused(), _t.addConfig.submit);
      });
    });

    testWidgets(
      'the loading button is a stop a screen reader hears no tap on',
      (tester) async {
        await underAndroid(() async {
          final semantics = tester.ensureSemantics();
          await pumpTvAdd(tester);
          await openTypeLink(tester);
          await _typeLink(tester, tvAddedLink);
          await pressKeys(tester, [LogicalKeyboardKey.select]);

          final node = tester.getSemantics(
            find.bySemanticsLabel(_t.addConfig.submit),
          );
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.tap),
            isFalse,
          );
          expect(
            node.getSemanticsData().flagsCollection.isEnabled.toBoolOrNull(),
            isTrue,
          );
          semantics.dispose();
        });
      },
    );

    testWidgets('a landed fetch puts the D-pad on Done', (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);

        landFirstFetch();
        await pumpFrames(tester);

        expect(_focused(), _t.addConfig.done);
      });
    });

    testWidgets('TV84 is walked down from Done, every stop ringed', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        landFirstFetch();
        await pumpFrames(tester);

        final stops = <String>[_focused()!];
        for (var press = 0; press < 6; press++) {
          await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
          stops.add(_focused()!);
          expect(
            find.byType(GlitchFocusRing),
            findsOneWidget,
            reason: 'a ring is on screen at ${stops.last}',
          );
        }

        expect(stops, [
          _t.addConfig.done,
          'tv subscription update',
          _t.subscriptionDetails.row.interval,
          _t.subscriptionDetails.section.routingProfile,
          _t.settings.routing.dns.title,
          _t.settings.routing.dns.title,
          _t.settings.routing.dns.title,
        ]);
      });
    });

    testWidgets('TV84: ← from Done is the way back, and → returns to Done', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        landFirstFetch();
        await pumpFrames(tester);

        await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
        expect(_focused(), tvScreenBackLabel);
        await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
        expect(_focused(), _t.addConfig.done);
      });
    });

    testWidgets('TV84 keeps the summary and the masked address in the lead '
        'and Done where it was when the details arrive', (tester) async {
      await underAndroid(() async {
        final details = ValueNotifier<SubscriptionDetails?>(null);
        await pumpTvAdd(tester, lateDetails: details);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        landFirstFetch();
        await pumpFrames(tester);
        expect(_focused(), _t.addConfig.done);
        final doneAt = tester.getTopLeft(find.byType(GlitchFocusRing));
        _expectInLead(tester, find.text('Example'));

        details.value = spellboxDetails(providerId: 7);
        await pumpFrames(tester);

        expect(_focused(), _t.addConfig.done);
        expect(find.byType(GlitchFocusRing), findsOneWidget);
        expect(tester.getTopLeft(find.byType(GlitchFocusRing)), doneAt);
        _expectInLead(tester, find.text('Spellbox VPN'));
        _expectInLead(tester, find.text('15'));
        _expectInLead(tester, find.textContaining('spellbox.io').first);
        expect(
          find.bySemanticsLabel(_t.accessibility.showAddress),
          findsNothing,
        );
        expect(find.bySemanticsLabel(_t.accessibility.copy), findsNothing);
      });
    });

    testWidgets('OK on Done leaves for Home and keeps the subscription', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        landFirstFetch();
        await pumpFrames(tester);
        expect(_focused(), _t.addConfig.done);

        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(find.byKey(tvAddOpener), findsOneWidget);
        expect(find.byType(TvScreen), findsNothing);
        expect(RecordingAddController.deleted, isEmpty);
      });
    });

    for (final locale in AppLocale.values) {
      testWidgets('TV84 fits the lead for the longest summary in '
          '${locale.languageTag}', (tester) async {
        await underAndroid(() async {
          await pumpTvAdd(tester, locale: locale);
          await openTypeLink(tester);
          await _typeLink(tester, tvAddedLink);
          await pressKeys(tester, [LogicalKeyboardKey.select]);
          landFirstFetch(
            added: AddedSubscription(
              providerId: 7,
              name:
                  'A provider whose name runs over several lines of the '
                  'lead column on a television screen',
              serverCount: 128,
              state: SubscriptionState.paymentRequired,
              trafficTotal: 1024 * 1024 * 1024 * 1024,
              refillAt: DateTime(2026, 12, 31),
              expiresAt: DateTime(2027, 12, 31),
            ),
          );
          await pumpFrames(tester);

          expect(tester.takeException(), isNull);
          _expectInLead(
            tester,
            find.text(locale.buildSync().serverSelection.meta.paymentRequired),
          );
          _expectInLead(tester, find.textContaining('spellbox.io').first);
        });
      });
    }

    testWidgets('a failed fetch puts the D-pad on Try again, not Later', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);

        RecordingAddController.firstFetch.complete(
          const Ok(
            FirstFetchFailed(
              7,
              NoServers(
                NoServersReason.providerDown,
                failure: FetchFailure(
                  FetchFailureKind.serverUnavailable,
                  status: 503,
                ),
              ),
            ),
          ),
        );
        await pumpFrames(tester);

        expect(_focused(), _t.appUpdate.tryAgain);
      });
    });
  });

  group('a subscription that brought no servers', () {
    Future<NoServersStore> fail(
      WidgetTester tester,
      NoServers noServers, {
      String? supportUrl,
    }) async {
      final store = NoServersStore(
        subscriptionWithProvider(
          providerId: 7,
          supportUrl: supportUrl,
          noServers: noServers,
        ),
      );
      await pumpTvAdd(tester, store: store);
      await openTypeLink(tester);
      await _typeLink(tester, tvAddedLink);
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      RecordingAddController.firstFetch.complete(
        Ok(FirstFetchFailed(7, noServers)),
      );
      await settleTv(tester);
      return store;
    }

    const devices = NoServers(
      NoServersReason.deviceLimit,
      providerText: 'Limit 3 of 3, see [devices](https://panel.example.com/d)',
    );

    testWidgets('shows the typed link masked', (tester) async {
      await underAndroid(() async {
        await fail(tester, const NoServers(NoServersReason.unreachable));

        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          'https://sub.example.net/********',
        );
      });
    });

    for (final words in [List.filled(150, 'W').join('\n'), '限' * 300]) {
      testWidgets('keeps the support address and the buttons on the screen '
          'under ${words.length} characters', (tester) async {
        await underAndroid(() async {
          await fail(
            tester,
            NoServers(NoServersReason.deviceLimit, providerText: words),
            supportUrl: 'https://t.me/spellbox_support',
          );

          expect(tester.takeException(), isNull);
          final screen = tester.getSize(find.byType(TvScreen).last);
          for (final part in [
            find.text(_t.subscription.noServers.deviceLimit),
            find.text('t.me/spellbox_support'),
            find.text(_t.appUpdate.later),
            find.text(_t.appUpdate.tryAgain),
          ]) {
            final drawn = tester.getRect(part);
            expect(drawn.top, greaterThan(0), reason: '$part');
            expect(drawn.bottom, lessThan(screen.height), reason: '$part');
          }
        });
      });
    }

    testWidgets('is masked from the moment the link is asked for', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester);
        await openTypeLink(tester);
        await _typeLink(tester, tvAddedLink);
        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(RecordingAddController.subscribed, [tvAddedLink]);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          'https://sub.example.net/********',
        );
        await tester.pumpWidget(const SizedBox());
      });
    });

    testWidgets('↑ from Try again is the way back, and ↓ returns to it', (
      tester,
    ) async {
      await underAndroid(() async {
        await fail(tester, const NoServers(NoServersReason.unreachable));
        expect(_focused(), _t.appUpdate.tryAgain);

        await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
        expect(_focused(), 'tv screen back');
        await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
        expect(_focused(), _t.appUpdate.tryAgain);
      });
    });

    testWidgets('Try again asks for the whole link again', (tester) async {
      await underAndroid(() async {
        final store = await fail(
          tester,
          const NoServers(NoServersReason.unreachable),
        );
        RecordingAddController.firstFetch = Completer();
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        expect(RecordingAddController.subscribed, [tvAddedLink, tvAddedLink]);

        const offline = NoServers(NoServersReason.offline);
        store.row = subscriptionWithProvider(providerId: 7, noServers: offline);
        RecordingAddController.firstFetch.complete(
          const Ok(FirstFetchFailed(7, offline)),
        );
        await settleTv(tester);
        expect(find.text(_t.common.noInternet), findsOneWidget);
        expect(_focused(), _t.appUpdate.tryAgain);
      });
    });

    testWidgets('at a device limit shows the support address as text', (
      tester,
    ) async {
      await underAndroid(() async {
        await fail(
          tester,
          devices,
          supportUrl: 'https://t.me/spellbox_support',
        );

        expect(find.text('t.me/spellbox_support'), findsOneWidget);
        expect(find.text(_t.serverSelection.support), findsNothing);
        expect(_focused(), _t.appUpdate.tryAgain);
      });
    });

    testWidgets(
      'leaves the support address out where the network is at fault',
      (tester) async {
        await underAndroid(() async {
          await fail(
            tester,
            const NoServers(NoServersReason.offline),
            supportUrl: 'https://t.me/spellbox_support',
          );

          expect(find.text('t.me/spellbox_support'), findsNothing);
        });
      },
    );

    testWidgets("a link in the provider's words opens as a code, and Back "
        'names this page', (tester) async {
      await underAndroid(() async {
        await fail(tester, devices);
        await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
        expect(_focused(), 'notice link');
        await pressKeys(tester, [LogicalKeyboardKey.select]);
        await settleTv(tester);

        expect(find.text(_t.linkWarning.title), findsOneWidget);
        expect(find.text(_t.addConfig.titleShort), findsOneWidget);
        expect(find.text(_t.notificationCentre.title), findsNothing);
      });
    });
  });

  group('a link from outside', () {
    final subscriptionLink = incomingImportFrom(
      'glitch://import/${base64Text(tvAddedLink)}',
    );
    final serverLink = incomingImportFrom(
      'glitch://import/${base64Text(tvAddedServer)}',
    );

    testWidgets('OK on Add (TV85) adds the subscription', (tester) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, incoming: subscriptionLink);
        expect(_focused(), _t.addConfig.submit);
        expect(RecordingAddController.subscribed, isEmpty);

        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(RecordingAddController.subscribed, [tvAddedLink]);
      });
    });

    testWidgets('OK on Add (TV86) adds the server and returns to Home', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTvAdd(tester, incoming: serverLink);
        expect(_focused(), _t.addConfig.submit);
        expect(RecordingAddController.stored, isEmpty);

        await pressKeys(tester, [LogicalKeyboardKey.select]);

        expect(RecordingAddController.stored, [tvAddedServer]);
        expect(find.byKey(tvAddOpener), findsOneWidget);
      });
    });

    testWidgets('a Server block taller than the screen is read to its end '
        'with the arrows', (tester) async {
      await underAndroid(() async {
        final path = '/${List.filled(30, 'segment').join('/')}';
        final serverName =
            '${List.filled(26, 'segment').join('.')}.example.net';
        final blob =
            Uri.parse(tvAddedServer)
                .replace(
                  queryParameters: {
                    'type': 'ws',
                    'security': 'tls',
                    'sni': serverName,
                    'path': path,
                  },
                )
                .toString();
        final long = incomingImportFrom('glitch://import/${base64Text(blob)}');
        await pumpTvAdd(tester, incoming: long);
        await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
        expect(_focused(), _t.linkConfirm.section.server);

        final scroll = tester.state<ScrollableState>(
          find.descendant(
            of: find.byType(TvScreen),
            matching: find.byType(Scrollable),
          ),
        );
        expect(scroll.position.maxScrollExtent, greaterThan(0));
        for (var press = 0; press < 8; press++) {
          await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
          await pumpFrames(tester, frames: 20);
        }

        expect(scroll.position.pixels, scroll.position.maxScrollExtent);
        expect(_focused(), _t.linkConfirm.section.server);

        for (var press = 0; press < 8; press++) {
          await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
          await pumpFrames(tester, frames: 20);
        }
        expect(scroll.position.pixels, 0);
        await pressKeys(tester, [LogicalKeyboardKey.arrowUp]);
        expect(_focused(), tvScreenBackLabel);
      });
    });
  });
}
