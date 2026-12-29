import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/presentation/widgets/product_candidate_thumbnail.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/item_icon_finders.dart';

void main() {
  group('ProductCandidateThumbnail', () {
    testWidgets('renders AppCachedNetworkImage when imageUrl is valid', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProductCandidateThumbnail(
                product: ProductCandidate(
                  id: 'p1',
                  name: 'Milch',
                  imageUrl: 'https://example.com/test.jpg',
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AppCachedNetworkImage), findsOneWidget);
    });

    testWidgets('renders the letter when imageUrl is null', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProductCandidateThumbnail(
                product: ProductCandidate(id: 'p1', name: 'Milch'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AppCachedNetworkImage), findsNothing);
      expect(
        letterIn(find.byType(ProductCandidateThumbnail), 'M'),
        findsOneWidget,
      );
    });

    testWidgets('renders the letter when imageUrl is empty', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ProductCandidateThumbnail(
                product: ProductCandidate(
                  id: 'p1',
                  name: 'Milch',
                  imageUrl: '',
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        letterIn(find.byType(ProductCandidateThumbnail), 'M'),
        findsOneWidget,
      );
    });
  });
}
