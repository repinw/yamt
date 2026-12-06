// Legacy violations of the look rules, counted per file.
//
// When you fix a violation, lower its count or remove its entry in the
// same change. NEVER raise a count or add an entry: fix new violations
// instead.

/// Known look violations per rule id and file path.
const lookBaseline = <String, Map<String, int>>{
  'look-uppercase': {
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_chapter_chrome.dart':
        1,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_chapter_header.dart':
        1,
  },
  'look-font-weight-900': {},
  'look-icon-style': {
    'lib/features/onboarding/presentation/widgets/intro/calorie_intro_pages.dart':
        6,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_birth_date_card.dart':
        1,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_start_day_selector.dart':
        3,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_summary_result_card.dart':
        3,
    'lib/features/onboarding/presentation/widgets/intro/pages/intro_activity_page.dart':
        4,
    'lib/features/onboarding/presentation/widgets/intro/pages/intro_body_page.dart':
        3,
    'lib/features/onboarding/presentation/widgets/intro/pages/intro_identity_page.dart':
        3,
    'lib/features/onboarding/presentation/widgets/intro/pages/intro_pace_page.dart':
        2,
    'lib/features/onboarding/presentation/widgets/intro/pages/intro_target_page.dart':
        5,
    'lib/features/scanner/presentation/receipt_review_page.dart': 1,
    'lib/features/scanner/presentation/widgets/product_candidate_thumbnail.dart':
        1,
    'lib/features/scanner/presentation/widgets/receipt_barcode_scanner.dart': 1,
    'lib/features/scanner/presentation/widgets/receipt_item_edit_sheet.dart': 8,
    'lib/features/scanner/presentation/widgets/receipt_item_leading_avatar.dart':
        1,
    'lib/features/scanner/presentation/widgets/receipt_item_matched_product_card.dart':
        2,
    'lib/features/scanner/presentation/widgets/receipt_review_badges_row.dart':
        3,
    'lib/features/scanner/presentation/widgets/receipt_review_header.dart': 3,
  },
  'look-sparkle-icon': {
    'lib/features/scanner/presentation/widgets/receipt_item_leading_avatar.dart':
        1,
  },
  'look-glow-gradient': {
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_backdrop.dart':
        2,
  },
  'look-emoji': {'lib/l10n/app_de.arb': 2, 'lib/l10n/app_en.arb': 2},
  'look-magic-number': {
    'lib/features/scanner/presentation/flow/receipt_scan_flow_coordinator.dart':
        1,
    'lib/features/scanner/presentation/widgets/product_nutrition_summary.dart':
        3,
    'lib/features/scanner/presentation/widgets/receipt_item_candidates_list.dart':
        1,
    'lib/features/scanner/presentation/widgets/receipt_item_edit_sheet.dart': 1,
    'lib/features/scanner/presentation/widgets/receipt_item_leading_avatar.dart':
        2,
    'lib/features/scanner/presentation/widgets/receipt_item_matched_product_card.dart':
        3,
    'lib/features/scanner/presentation/widgets/receipt_review_header.dart': 5,
    'lib/features/scanner/presentation/widgets/receipt_review_item_card.dart':
        6,
  },
};
