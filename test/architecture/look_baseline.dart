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
  'look-name-ellipsis': {
    'lib/core/widgets/home_top_bar.dart': 2,
    'lib/core/widgets/macro_grams.dart': 1,
    'lib/features/activity/presentation/widgets/weight_card/diary_weight_missing_prompt_card.dart':
        1,
    'lib/features/ai_chef/presentation/widgets/ai_chef_sheet/ai_chef_setup_view.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/cookbook_stock_line.dart':
        1,
    // Approved exception (user 2026-12-19, "Max. 3 Zeilen", CRITERIA B9): the
    // name of a Vorlage tile in the row "Ohne Rezept" ends with "…" after 3
    // lines, so one long name does not make the whole row tall.
    'lib/features/cookbook_new/presentation/widgets/cookbook_template_tile.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/cooked_meal_pot_section.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/recipe_hero.dart': 1,
    'lib/features/cookbook_new/presentation/widgets/recipe_idea_sheet.dart': 1,
    'lib/features/diary/presentation/widgets/diary_budget_card/diary_budget_macro_column.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_day_type_tile.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_macro_text.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_caption.dart':
        1,
    'lib/features/home/presentation/widgets/home_menu_panel.dart': 2,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_combine_food_row.dart':
        1,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_meal_header.dart':
        1,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart':
        1,
    // Not a new exception: the ellipse of the brand, moved here from
    // inventory_entry_row.dart (user 2026-12-17, "die Marke weicht").
    'lib/features/inventory/presentation/widgets/inventory_list/inventory_entry_info_line.dart':
        1,
    'lib/features/kitchen_utensils/presentation/widgets/kitchen_utensil_card.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_portion_line.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_pot_tile.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_to_weigh.dart': 1,
    'lib/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_clipboard_paste_card.dart':
        1,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_chapter_chrome.dart':
        1,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_choice_card.dart':
        2,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_field_card.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_candidate_widgets.dart':
        2,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_rows.dart':
        2,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_search_actions/product_search_hub_search_actions.dart':
        1,
    'lib/features/progress/presentation/widgets/progress_axis_labels.dart': 1,
    'lib/features/scanner/presentation/widgets/product_nutrition_summary.dart':
        1,
    'lib/features/scanner/presentation/widgets/receipt_item_candidates_list.dart':
        2,
    'lib/features/scanner/presentation/widgets/receipt_item_matched_product_card.dart':
        1,
    'lib/features/scanner/presentation/widgets/receipt_item_suggestion_tile.dart':
        2,
    'lib/features/scanner/presentation/widgets/receipt_review_header.dart': 1,
    'lib/features/scanner/presentation/widgets/receipt_review_item_card.dart':
        2,
    'lib/features/settings/presentation/widgets/settings_custom_colors/settings_custom_color_panel.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_custom_colors/settings_custom_color_strip.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_custom_colors/settings_custom_preview_budget.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_adjusted_weight_notice.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_preview_card.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_profile_card/settings_profile_card.dart':
        2,
    'lib/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_add_hit_rows.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_cart_section.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_entry_tile.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_footer.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_scope_bar.dart':
        1,
  },
  'look-emoji': {'lib/l10n/app_de.arb': 2, 'lib/l10n/app_en.arb': 2},
  'look-magic-number': {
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
