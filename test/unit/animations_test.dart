import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formly/core/animations/app_page_transitions.dart';
import 'package:formly/core/animations/interactive_animations.dart';
import 'package:formly/core/animations/loading_effects.dart';
import 'package:formly/core/animations/success_animations.dart';

void main() {
  testWidgets('AnimatedTabSwitcher preserves state and animates on tab change',
      (tester) async {
    int index = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  Expanded(
                    child: AnimatedTabSwitcher(
                      index: index,
                      children: const [
                        Center(child: Text('Tab One')),
                        Center(child: Text('Tab Two')),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => index = 1),
                    child: const Text('Switch'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Tab One'), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Tab Two'), findsOneWidget);
  });

  testWidgets('PressableScale handles tap without blocking child onPressed',
      (tester) async {
    var tapped = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressableScale(
              child: FilledButton(
                onPressed: () => tapped++,
                child: const Text('Tap Me'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tap Me'));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });

  testWidgets('AnimatedCardEntrance and AnimatedCounterText settle cleanly',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AnimatedCardEntrance(
            index: 2,
            child: AnimatedCounterText(value: 85, suffix: '%'),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('85%'), findsOneWidget);
  });

  testWidgets('FormlyLoadingView renders shimmer skeleton cards',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FormlyLoadingView(itemCount: 2),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FormlySkeletonCard), findsNWidgets(2));
    expect(find.byType(FormlyShimmer), findsWidgets);
  });

  testWidgets('showSuccessDialog displays AnimatedSuccessBadge and dismisses',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () {
                  showSuccessDialog(
                    context: context,
                    badgeLabel: 'DONE',
                    title: 'Saved!',
                    message: 'Your form is safely stored.',
                    buttonLabel: 'Great',
                  );
                },
                child: const Text('Open Success'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Success'));
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedSuccessBadge), findsOneWidget);
    expect(find.text('Saved!'), findsOneWidget);
    expect(find.text('DONE'), findsOneWidget);

    await tester.tap(find.text('Great'));
    await tester.pumpAndSettle();
    expect(find.text('Saved!'), findsNothing);
  });

  testWidgets('buildFormlyRoute transitions smoothly to destination page',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return FilledButton(
                onPressed: () {
                  Navigator.of(context).push<void>(
                    buildFormlyRoute(
                      const Scaffold(body: Center(child: Text('Next Screen'))),
                    ),
                  );
                },
                child: const Text('Go'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.text('Next Screen'), findsOneWidget);
  });
}
