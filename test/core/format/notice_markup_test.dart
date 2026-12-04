// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/format/notice_markup.dart';

void main() {
  group('parseNoticeMarkup', () {
    test('reads italic and bold in both spellings', () {
      expect(parseNoticeMarkup('a *b* _c_ **d** __e__'), const [
        NoticeSpan('a '),
        NoticeSpan('b', italic: true),
        NoticeSpan(' '),
        NoticeSpan('c', italic: true),
        NoticeSpan(' '),
        NoticeSpan('d', bold: true),
        NoticeSpan(' '),
        NoticeSpan('e', bold: true),
      ]);
    });

    test('nests italic and bold in each other', () {
      expect(parseNoticeMarkup('***both*** **b *i* b**'), const [
        NoticeSpan('both', bold: true, italic: true),
        NoticeSpan(' '),
        NoticeSpan('b ', bold: true),
        NoticeSpan('i', bold: true, italic: true),
        NoticeSpan(' b', bold: true),
      ]);
    });

    test('reads a link and styles inside its text', () {
      expect(
        parseNoticeMarkup('see [the **status** page](https://a.example/s)!'),
        const [
          NoticeSpan('see '),
          NoticeSpan('the ', link: 'https://a.example/s'),
          NoticeSpan('status', bold: true, link: 'https://a.example/s'),
          NoticeSpan(' page', link: 'https://a.example/s'),
          NoticeSpan('!'),
        ],
      );
    });

    test('keeps an address with odd characters whole', () {
      const address = 'https://a.example/p_(x)?q=*1&r=[2]#é';
      expect(parseNoticeMarkup('[go]($address)'), const [
        NoticeSpan('go', link: address),
      ]);
    });

    test('leaves a link with another scheme as its text alone', () {
      for (final scheme in ['tg://x', 'intent://x', 'javascript:alert(1)']) {
        expect(parseNoticeMarkup('[our support]($scheme)'), const [
          NoticeSpan('our support'),
        ]);
      }
      expect(parseNoticeMarkup('[a](tel:+1) [b](file:///c)'), const [
        NoticeSpan('a b'),
      ]);
      expect(parseNoticeMarkup('[a](https://)'), const [NoticeSpan('a')]);
    });

    test('takes an http link too', () {
      expect(parseNoticeMarkup('[a](http://h.example)').single.link, isNotNull);
    });

    test('shows unclosed marks as they were written', () {
      for (final text in [
        '*open',
        '**open',
        'a * b * c',
        '[a](https://x.example',
        '[a] (https://x.example)',
        'snake_case_name',
        '2 ** 3',
      ]) {
        expect(plainNoticeText(text), text, reason: text);
        expect(parseNoticeMarkup(text).every((s) => s.link == null), isTrue);
      }
    });

    test('never links a bare address', () {
      expect(parseNoticeMarkup('go to https://a.example now'), const [
        NoticeSpan('go to https://a.example now'),
      ]);
    });

    test('keeps a double mark that opens a single one', () {
      expect(parseNoticeMarkup('**a*'), const [
        NoticeSpan('*'),
        NoticeSpan('a', italic: true),
      ]);
    });
  });

  group('styledPlainNoticeText', () {
    test('gives the plain text and where it is bold or italic', () {
      final styled = styledPlainNoticeText(
        '**New** plan: _read_ [***now***](https://a.example)!',
      );

      expect(styled.text, 'New plan: read now!');
      expect(styled.ranges, const [
        NoticeStyleRange(0, 3, bold: true),
        NoticeStyleRange(10, 14, italic: true),
        NoticeStyleRange(15, 18, bold: true, italic: true),
      ]);
    });

    test('counts in UTF-16 units, so Kotlin reads the same offsets', () {
      final styled = styledPlainNoticeText('🙂 **b**');

      expect(styled.text, '🙂 b');
      expect(styled.ranges, const [NoticeStyleRange(3, 4, bold: true)]);
    });

    test('has no ranges for a text with no styling', () {
      expect(styledPlainNoticeText('plain [x](tg://y)').ranges, isEmpty);
    });
  });

  group('plainNoticeText', () {
    test('drops the marks and keeps a link as its text', () {
      expect(
        plainNoticeText('**New** _plan_: [read](https://a.example) now'),
        'New plan: read now',
      );
    });

    test('is the text of a link with a refused scheme', () {
      expect(plainNoticeText('[x](javascript:1) y'), 'x y');
    });
  });
}
