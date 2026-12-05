// Legacy violations of the look rules, counted per file.
//
// When you fix a violation, lower its count or remove its entry in the
// same change. NEVER raise a count or add an entry: fix new violations
// instead.

/// Known look violations per rule id and file path.
const lookBaseline = <String, Map<String, int>>{
  'look-uppercase': {
    'lib/core/widgets/home_top_bar.dart': 1,
    'lib/core/widgets/initial_tile.dart': 1,
    'lib/features/ai_chef/presentation/widgets/ai_chef_sheet/ai_chef_must_use_sheet.dart':
        1,
    'lib/features/auth/presentation/widgets/auth_divider/auth_divider.dart': 1,
    'lib/features/auth/presentation/widgets/welcome_page_editorial_aside/welcome_page_editorial_aside.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/cookbook_section_title.dart':
        2,
    'lib/features/cookbook_new/presentation/widgets/cookbook_template_tile.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/cooked_meal_header.dart': 1,
    'lib/features/cookbook_new/presentation/widgets/recipe_editor_header.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/recipe_flow_top_bar.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/recipe_hero.dart': 1,
    'lib/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_menu.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_grid.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_sheet.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_meal_copy_sheet.dart': 2,
    'lib/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_meal_group/diary_planned_entry_tile.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_plan_days_grid.dart': 2,
    'lib/features/diary/presentation/widgets/diary_plan_days_sheet.dart': 2,
    'lib/features/diary/presentation/widgets/diary_steps_card/diary_steps_card_menu.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_facts.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_goal_reached_step.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_photo_step.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_progress_chart.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_sheet_frame.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_targets_step.dart':
        4,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_training_step.dart':
        1,
    'lib/features/diary/presentation/widgets/progress_photo_capture_sheet.dart':
        2,
    'lib/features/home/presentation/widgets/home_menu_section.dart': 1,
    'lib/features/household/presentation/widgets/household_members_section.dart':
        1,
    'lib/features/inventory/presentation/controllers/prepared_meal_templates_controller.dart':
        1,
    'lib/features/inventory/presentation/models/inventory_list_entry.dart': 1,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_meal_ingredients_box.dart':
        1,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart':
        1,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_list/receipt_group_tile.dart':
        1,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_cover.dart':
        1,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_pending_fill_match.dart':
        1,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_pending_fill_sheet.dart':
        1,
    'lib/features/kitchen_utensils/presentation/widgets/kitchen_utensil_cover.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_change_sheet.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_cook_list.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_group_title.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_ingredient_card.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_picker_parts.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_portion_lines.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_pots_step.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart': 1,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_chapter_chrome.dart':
        1,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_chapter_header.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_rows.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_sections.dart':
        1,
    'lib/features/progress/presentation/progress_photo_compare_page.dart': 1,
    'lib/features/progress/presentation/progress_photos_page.dart': 1,
    'lib/features/progress/presentation/widgets/progress_day_type_section.dart':
        1,
    'lib/features/progress/presentation/widgets/progress_photo_section.dart': 1,
    'lib/features/progress/presentation/widgets/progress_section_header.dart':
        1,
    'lib/features/progress/presentation/widgets/progress_week_budget.dart': 1,
    'lib/features/progress/presentation/widgets/progress_weight_run_rows.dart':
        1,
    'lib/features/settings/presentation/widgets/profile/profile_kicker.dart': 1,
    'lib/features/settings/presentation/widgets/settings_custom_colors/settings_custom_color_panel.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_profile_card/settings_profile_card.dart':
        1,
    'lib/features/shared/widgets/auth_form_components.dart': 1,
    'lib/features/shoppinglist/presentation/widgets/shelf/shopping_list_shelf_grid.dart':
        1,
  },
  'look-font-weight-900': {
    'lib/features/activity/presentation/widgets/weight_card/diary_weight_missing_prompt_card.dart':
        4,
    'lib/features/diary/presentation/widgets/diary_burn_week_card/diary_daily_budget_sheet_card.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_calendar_overview_sheet/diary_calendar_month_grid.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart':
        1,
    'lib/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_multiplier_card.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_preview_card.dart':
        3,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_profile_card/settings_profile_card.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart':
        1,
  },
  'look-icon-style': {
    'lib/core/widgets/app_cached_network_image.dart': 1,
    'lib/core/widgets/app_snack_bar.dart': 1,
    'lib/core/widgets/app_state_views.dart': 2,
    'lib/core/widgets/barcode_scanner/barcode_scanner_guidance_hint_pill.dart':
        1,
    'lib/features/ai_chef/presentation/widgets/ai_chef_sheet/ai_chef_setup_view.dart':
        2,
    'lib/features/auth/presentation/recovery_key_page.dart': 1,
    'lib/features/auth/presentation/welcome_page.dart': 1,
    'lib/features/auth/presentation/widgets/recovery_key_card.dart': 1,
    'lib/features/auth/presentation/widgets/recovery_key_form.dart': 1,
    'lib/features/auth/presentation/widgets/recovery_key_tile.dart': 3,
    'lib/features/calories/presentation/widgets/calorie_entry_editor_form_scaffold.dart':
        2,
    'lib/features/calories/presentation/widgets/calorie_goal_body_summary.dart':
        1,
    'lib/features/calories/presentation/widgets/calorie_goal_calculator_results.dart':
        1,
    'lib/features/calories/presentation/widgets/calorie_new_goal_form.dart': 5,
    'lib/features/calories/presentation/widgets/week_balance_menu.dart': 1,
    'lib/features/cookbook_new/presentation/widgets/cooked_meal_cookbook_switch.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/new_recipe_sheet.dart': 2,
    'lib/features/cookbook_new/presentation/widgets/recipe_editor_actions.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/recipe_editor_header.dart':
        3,
    'lib/features/cookbook_new/presentation/widgets/recipe_hero.dart': 1,
    'lib/features/cookbook_new/presentation/widgets/recipe_ingredient_tile.dart':
        3,
    'lib/features/data_export/presentation/widgets/data_export_purpose_tile.dart':
        1,
    'lib/features/diary/presentation/diary_inventory_food_picker.dart': 1,
    'lib/features/diary/presentation/widgets/diary_budget_card/diary_budget_card.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_menu.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_budget_card/diary_pace_notification_switch.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_burn_week_card/diary_daily_budget_carryover_formula_box.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_sheet.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_bar.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_edit_button.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_slot.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile_sheet.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_budget_tile.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_day_type_tile.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_kcal_tile.dart':
        4,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_macros_tile.dart':
        4,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_meals_tile.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_meals_tile_numbers.dart':
        4,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_overdue_tile.dart':
        4,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tdee_tile.dart':
        3,
    'lib/features/diary/presentation/widgets/diary_dashboard/tiles/diary_weight_tile.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_holo_preview_tile.dart': 1,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_preview_tiles.dart':
        3,
    'lib/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_photo_step.dart':
        1,
    'lib/features/diary/presentation/widgets/progress_photo_frame.dart': 1,
    'lib/features/home/presentation/widgets/home_menu_panel.dart': 6,
    'lib/features/home/presentation/widgets/progress_actions.dart': 2,
    'lib/features/household/presentation/widgets/household_invite_section.dart':
        3,
    'lib/features/household/presentation/widgets/household_join_section.dart':
        1,
    'lib/features/household/presentation/widgets/household_members_section.dart':
        1,
    'lib/features/household/presentation/widgets/household_sharing_card.dart':
        2,
    'lib/features/household/presentation/widgets/household_unlock_code_section.dart':
        1,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_item_actions_card.dart':
        2,
    'lib/features/inventory/presentation/widgets/eat_sheet/eat_meal_actions_card.dart':
        3,
    'lib/features/inventory/presentation/widgets/eat_sheet/prepared_meal_edit_header.dart':
        2,
    'lib/features/inventory/presentation/widgets/inventory_action_picker_sheet.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_activity_timeline/inventory_activity_event_picture.dart':
        7,
    'lib/features/inventory/presentation/widgets/inventory_discard_reason_dialog.dart':
        2,
    'lib/features/inventory/presentation/widgets/inventory_page/inventory_error_view.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_page/inventory_view_toggle_button.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_receipt_candidate_picker_sheet.dart':
        3,
    'lib/features/inventory/presentation/widgets/inventory_receipt_product_selection_widgets.dart':
        1,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_pending_fill_sheet.dart':
        1,
    'lib/features/inventory/presentation/widgets/stock_amount/stock_amount_inputs.dart':
        2,
    'lib/features/inventory/presentation/widgets/stock_amount/stock_amount_parts.dart':
        2,
    'lib/features/kitchen_utensils/presentation/kitchen_utensils_page.dart': 1,
    'lib/features/kitchen_utensils/presentation/widgets/kitchen_utensil_image_field.dart':
        2,
    'lib/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart':
        2,
    'lib/features/kochmodus/presentation/widgets/kochmodus_cook_list.dart': 3,
    'lib/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_portion_line.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_pot_tile.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_pot_weight_field.dart':
        1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart': 3,
    'lib/features/kochmodus/presentation/widgets/kochmodus_to_weigh.dart': 1,
    'lib/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart': 2,
    'lib/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart': 1,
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
    'lib/features/product_search_hub/presentation/product_search_hub_meal_food_flow.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/food_estimate_photo_input.dart':
        2,
    'lib/features/product_search_hub/presentation/widgets/manual_product_search_form/manual_product_photo_tile.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_barcode_candidate_picker_sheet.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_candidate_actions.dart':
        2,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_guess.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_view.dart':
        1,
    'lib/features/progress/presentation/progress_photo_viewer_page.dart': 3,
    'lib/features/progress/presentation/widgets/progress_photo_section.dart': 1,
    'lib/features/progress/presentation/widgets/progress_scope_switch.dart': 1,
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
    'lib/features/settings/presentation/pages/account_page.dart': 2,
    'lib/features/settings/presentation/pages/settings_page.dart': 1,
    'lib/features/settings/presentation/widgets/account_guest_card/account_guest_card.dart':
        2,
    'lib/features/settings/presentation/widgets/account_user_info_card/account_user_info_card.dart':
        3,
    'lib/features/settings/presentation/widgets/profile/profile_body_edit_sheet.dart':
        1,
    'lib/features/settings/presentation/widgets/profile/profile_fact_tile.dart':
        1,
    'lib/features/settings/presentation/widgets/profile/profile_weight_card.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_accent_tile/settings_accent_tile.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_custom_colors/settings_custom_colors_preview.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_health_connect_tile/settings_health_connect_tile.dart':
        2,
    'lib/features/settings/presentation/widgets/settings_home_widget_tile/settings_home_widget_tile.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_carbs_notice.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_plan_shortage_reminder_tile/settings_plan_shortage_reminder_tile.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_week_balance_tile.dart':
        1,
    'lib/features/shared/widgets/auth_form_components.dart': 2,
    'lib/features/shoppinglist/presentation/widgets/shelf/shopping_shelf_labels.dart':
        31,
    'lib/features/shoppinglist/presentation/widgets/shopping_import/shopping_import_input_section.dart':
        2,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_content/shopping_list_content.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_entry_sheet.dart':
        3,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_footer.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_list_schedule_dialog/shopping_schedule_form.dart':
        1,
    'lib/features/shoppinglist/presentation/widgets/shopping_sheet_header.dart':
        2,
    'lib/features/shoppinglist/presentation/widgets/shopping_suggestions_retry_button.dart':
        1,
  },
  'look-sparkle-icon': {
    'lib/features/cookbook_new/presentation/widgets/new_recipe_sheet.dart': 1,
    'lib/features/data_export/presentation/widgets/data_export_purpose_tile.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_holo_preview_tile.dart': 1,
    'lib/features/diary/presentation/widgets/diary_quick_eat_actions.dart': 1,
    'lib/features/home/presentation/widgets/inventory_add_actions.dart': 1,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_pending_fill_sheet.dart':
        1,
    'lib/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_recipe_view/product_search_hub_recipe_guess.dart':
        1,
    'lib/features/product_search_hub/presentation/widgets/product_search_hub_search_actions/product_search_hub_search_actions.dart':
        1,
    'lib/features/scanner/presentation/widgets/receipt_item_leading_avatar.dart':
        1,
    'lib/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_carbs_notice.dart':
        1,
  },
  'look-glow-gradient': {
    'lib/core/widgets/app_color_picker.dart': 1,
    'lib/core/widgets/app_color_wheel_painter.dart': 2,
    'lib/core/widgets/barcode_scanner/barcode_scanner_overlay.dart': 1,
    'lib/core/widgets/barcode_scanner/barcode_scanner_overlay_painter.dart': 4,
    'lib/core/widgets/holo_foil_painter.dart': 1,
    'lib/core/widgets/home_bottom_nav_bar.dart': 1,
    'lib/features/activity/presentation/widgets/weight_card/diary_weight_missing_prompt_card.dart':
        1,
    'lib/features/auth/presentation/widgets/welcome_page_editorial_aside/welcome_page_editorial_aside.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/cookbook_recipe_card.dart':
        1,
    'lib/features/cookbook_new/presentation/widgets/recipe_hero.dart': 1,
    'lib/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_loading.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_steps_card/diary_steps_card_fire.dart':
        5,
    'lib/features/home/presentation/widgets/home_slide_menu.dart': 1,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_cover.dart':
        1,
    'lib/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet.dart':
        6,
    'lib/features/onboarding/presentation/widgets/intro/fields/intro_backdrop.dart':
        2,
    'lib/features/shared/widgets/auth_form_components.dart': 2,
    'lib/features/shared/widgets/credential_form_ui_constants.dart': 5,
    'lib/features/shoppinglist/presentation/widgets/shopping_tabs.dart': 1,
  },
  'look-emoji': {
    'lib/features/calories/presentation/widgets/calorie_goal_training_days_card.dart':
        2,
    'lib/features/diary/presentation/widgets/diary_day_type_labels.dart': 3,
    'lib/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet.dart':
        1,
    'lib/l10n/app_de.arb': 3,
    'lib/l10n/app_en.arb': 3,
  },
  'look-magic-number': {
    'lib/core/widgets/barcode_scanner/barcode_scanner_overlay_painter.dart': 1,
    'lib/features/activity/presentation/widgets/weight_card/diary_weight_missing_prompt_card.dart':
        1,
    'lib/features/diary/presentation/widgets/diary_burn_week_card/diary_daily_budget_details_sheet.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_activity_timeline/inventory_activity_timeline.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_list/inventory_item_row/inventory_item_amount_input_dialog.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_list/receipt_group_tile.dart':
        1,
    'lib/features/inventory/presentation/widgets/inventory_receipt_candidate_picker_sheet.dart':
        11,
    'lib/features/inventory/presentation/widgets/inventory_receipt_product_selection_widgets.dart':
        3,
    'lib/features/inventory/presentation/widgets/prepared_meals/prepared_meal_pending_ingredient_sheet.dart':
        2,
    'lib/features/product_search_hub/presentation/widgets/product_search_barcode_candidate_picker_sheet.dart':
        2,
    'lib/features/product_search_hub/presentation/widgets/product_search_candidate_widgets.dart':
        1,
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
    'lib/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart':
        1,
    'lib/features/shared/widgets/credential_form_ui_constants.dart': 1,
  },
};
