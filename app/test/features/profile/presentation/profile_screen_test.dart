import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xedcard/app/app.dart';
import 'package:xedcard/features/profile/presentation/widgets/profile_preview_card.dart';

void main() {
  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Finder inPreview(Finder matching) => find.descendant(
        of: find.byType(ProfilePreviewCard),
        matching: matching,
      );

  testWidgets('preview shows placeholders before anything is typed',
      (tester) async {
    await tester.pumpWidget(const XedCardApp());

    expect(inPreview(find.text('Your name')), findsOneWidget);
    expect(
      inPreview(find.text('Add contact details to show buttons here.')),
      findsOneWidget,
    );
  });

  testWidgets('preview follows what the user types', (tester) async {
    await tester.pumpWidget(const XedCardApp());

    await tester.enterText(field('Full name'), 'Chanda Mwila');
    await tester.enterText(field('Phone number'), '+260 97 123 4567');
    await tester.pump();

    expect(inPreview(find.text('Chanda Mwila')), findsOneWidget);
    expect(inPreview(find.text('CM')), findsOneWidget);
    // WhatsApp defaults to the phone number, so its button appears too.
    expect(inPreview(find.text('Chat on WhatsApp')), findsOneWidget);
    expect(inPreview(find.text('Call')), findsOneWidget);
  });

  testWidgets('saving with invalid fields shows errors', (tester) async {
    await tester.pumpWidget(const XedCardApp());

    await tester.enterText(field('Phone number'), '0971234567');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();

    expect(find.text('This field is required.'), findsOneWidget);
    expect(
      find.text('Enter a number in international format, e.g. +260971234567.'),
      findsOneWidget,
    );
    expect(find.text('Please fix the highlighted fields.'), findsOneWidget);
  });

  for (final size in const [Size(360, 740), Size(1280, 800)]) {
    testWidgets('lays out without overflow at ${size.width}x${size.height}',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const XedCardApp());
      await tester.enterText(field('Full name'), 'Chanda Mwila');
      await tester.enterText(field('Phone number'), '+260971234567');
      await tester.enterText(field('Contact email'), 'chanda@example.com');
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(ProfilePreviewCard), findsOneWidget);
    });
  }

  testWidgets('unticking "same as phone" reveals the WhatsApp field',
      (tester) async {
    await tester.pumpWidget(const XedCardApp());

    expect(field('WhatsApp number'), findsNothing);

    final checkbox = find.byType(CheckboxListTile);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    expect(field('WhatsApp number'), findsOneWidget);
  });
}
