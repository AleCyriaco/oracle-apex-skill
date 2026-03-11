-- ============================================================================
-- TEMPLATE: Form Page (Modal Dialog) for editing a single record
-- Based on f105 page 5 (Project Detail)
-- Replace all YOUR_* placeholders with actual values
-- ============================================================================

prompt --application/pages/page_XXXXX
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>YOUR_WORKSPACE_ID
,p_default_application_id=>YOUR_APP_ID
,p_default_id_offset=>YOUR_ID_OFFSET
,p_default_owner=>'YOUR_SCHEMA'
);

-- ============================================================
-- 1. PAGE DEFINITION
-- ============================================================
wwv_flow_imp_page.create_page(
 p_id=>YOUR_PAGE_NUMBER
,p_name=>'Page Title'
,p_alias=>'PAGE-ALIAS'
,p_page_mode=>'MODAL'                    -- MODAL for dialog, NORMAL for regular page
,p_step_title=>'Page Title'
,p_reload_on_submit=>'A'
,p_warn_on_unsaved_changes=>'N'
,p_first_item=>'AUTO_FIRST_ITEM'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>'var htmldb_delete_message=''"DELETE_CONFIRM_MSG"'';'
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'No help is available for this page.'
,p_page_component_map=>'02'
);

-- ============================================================
-- 2. FORM REGION
-- ============================================================
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10000000000000001)
,p_plug_name=>'Edit YOUR_TABLE_NAME'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>YOUR_REGION_TEMPLATE_ID
,p_plug_display_sequence=>10
,p_query_type=>'TABLE'
,p_query_table=>'YOUR_TABLE_NAME'
,p_include_rowid_column=>true
,p_is_editable=>true
,p_edit_operations=>'i:u:d'
,p_lost_update_check_type=>'VALUES'
,p_plug_source_type=>'NATIVE_FORM'
);

-- ============================================================
-- 3. BUTTONS REGION (child of form region)
-- ============================================================
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(10000000000000002)
,p_plug_name=>'Buttons'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>YOUR_BUTTONS_TEMPLATE_ID
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_03'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'TEXT',
  'show_line_breaks', 'Y')).to_clob
);

-- ============================================================
-- 4. BUTTONS
-- ============================================================

-- CANCEL button
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10000000000000010)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(10000000000000002)
,p_button_name=>'CANCEL'
,p_button_action=>'DEFINED_BY_DA'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>YOUR_BUTTON_TEMPLATE_ID
,p_button_image_alt=>'Cancel'
,p_button_position=>'PREVIOUS'
);

-- DELETE button (only visible when editing existing record)
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10000000000000011)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(10000000000000002)
,p_button_name=>'DELETE'
,p_button_action=>'REDIRECT_URL'
,p_button_template_options=>'#DEFAULT#:t-Button--danger:t-Button--simple'
,p_button_template_id=>YOUR_BUTTON_TEMPLATE_ID
,p_button_image_alt=>'Delete'
,p_button_position=>'DELETE'
,p_button_redirect_url=>'javascript:apex.confirm(htmldb_delete_message,''DELETE'');'
,p_button_execute_validations=>'N'
,p_button_condition=>'P_PAGE_ID'          -- Replace with your PK item name
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
,p_database_action=>'DELETE'
);

-- SAVE button (only visible when editing existing record)
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10000000000000012)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(10000000000000002)
,p_button_name=>'SAVE'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>YOUR_BUTTON_TEMPLATE_ID
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Save'
,p_button_position=>'CREATE'
,p_button_condition=>'P_PAGE_ID'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
,p_database_action=>'UPDATE'
);

-- CREATE button (only visible for new records)
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(10000000000000013)
,p_button_sequence=>40
,p_button_plug_id=>wwv_flow_imp.id(10000000000000002)
,p_button_name=>'CREATE'
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>YOUR_BUTTON_TEMPLATE_ID
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Create'
,p_button_position=>'CREATE'
,p_button_condition=>'P_PAGE_ID'
,p_button_condition_type=>'ITEM_IS_NULL'
,p_database_action=>'INSERT'
);

-- ============================================================
-- 5. PAGE ITEMS
-- ============================================================

-- Primary Key (hidden)
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10000000000000020)
,p_name=>'P_PAGE_ID'                     -- e.g., P5_ID
,p_source_data_type=>'NUMBER'
,p_is_primary_key=>true
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_item_source_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_use_cache_before_default=>'NO'
,p_prompt=>'Id'
,p_source=>'ID'                          -- Column name in table
,p_source_type=>'REGION_SOURCE_COLUMN'
,p_display_as=>'NATIVE_HIDDEN'
,p_is_persistent=>'N'
,p_protection_level=>'S'
,p_encrypt_session_state_yn=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);

-- Text Field (required)
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10000000000000021)
,p_name=>'P_PAGE_NAME'                   -- e.g., P5_NAME
,p_source_data_type=>'VARCHAR2'
,p_is_required=>true
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_item_source_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_prompt=>'Name'
,p_source=>'NAME'
,p_source_type=>'REGION_SOURCE_COLUMN'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>60
,p_cMaxlength=>255
,p_field_template=>YOUR_REQUIRED_LABEL_TEMPLATE_ID
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_protection_level=>'S'
,p_encrypt_session_state_yn=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);

-- Select List with LOV
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10000000000000022)
,p_name=>'P_PAGE_STATUS'                 -- e.g., P5_STATUS_CD
,p_source_data_type=>'VARCHAR2'
,p_is_required=>true
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_item_source_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_prompt=>'Status'
,p_source=>'STATUS_CD'
,p_source_type=>'REGION_SOURCE_COLUMN'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_named_lov=>'STATUS'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select description d, cd r',
'from my_status_table',
'order by display_order'))
,p_cHeight=>1
,p_field_template=>YOUR_REQUIRED_LABEL_TEMPLATE_ID
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_encrypt_session_state_yn=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);

-- Textarea
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10000000000000023)
,p_name=>'P_PAGE_DESCRIPTION'
,p_source_data_type=>'VARCHAR2'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_item_source_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_prompt=>'Description'
,p_source=>'DESCRIPTION'
,p_source_type=>'REGION_SOURCE_COLUMN'
,p_display_as=>'NATIVE_TEXTAREA'
,p_cSize=>70
,p_cMaxlength=>4000
,p_cHeight=>5
,p_field_template=>YOUR_OPTIONAL_LABEL_TEMPLATE_ID
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_protection_level=>'S'
,p_encrypt_session_state_yn=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'auto_height', 'N',
  'character_counter', 'N',
  'resizable', 'Y',
  'trim_spaces', 'BOTH')).to_clob
);

-- Date Picker
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(10000000000000024)
,p_name=>'P_PAGE_DUE_DATE'
,p_source_data_type=>'DATE'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_item_source_plug_id=>wwv_flow_imp.id(10000000000000001)
,p_prompt=>'Due Date'
,p_source=>'DUE_DATE'
,p_source_type=>'REGION_SOURCE_COLUMN'
,p_display_as=>'NATIVE_DATE_PICKER_APEX'
,p_cSize=>30
,p_cMaxlength=>30
,p_field_template=>YOUR_OPTIONAL_LABEL_TEMPLATE_ID
,p_item_template_options=>'#DEFAULT#'
,p_is_persistent=>'N'
,p_encrypt_session_state_yn=>'N'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'display_as', 'POPUP',
  'max_date', 'NONE',
  'min_date', 'NONE',
  'multiple_months', 'N',
  'show_time', 'N',
  'use_defaults', 'Y')).to_clob
);

-- ============================================================
-- 6. VALIDATIONS
-- ============================================================

wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(10000000000000030)
,p_validation_name=>'Name is not null'
,p_validation_sequence=>10
,p_validation=>'P_PAGE_NAME'
,p_validation_type=>'ITEM_NOT_NULL'
,p_error_message=>'#LABEL# must have some value.'
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);

-- Conditional validation example
wwv_flow_imp_page.create_page_validation(
 p_id=>wwv_flow_imp.id(10000000000000031)
,p_validation_name=>'Due Date is not in the past'
,p_validation_sequence=>20
,p_validation=>':P_PAGE_DUE_DATE >= trunc(sysdate)'
,p_validation2=>'PLSQL'
,p_validation_type=>'EXPRESSION'
,p_error_message=>'#LABEL# cannot be in the past.'
,p_validation_condition=>'P_PAGE_DUE_DATE'
,p_validation_condition_type=>'ITEM_IS_NOT_NULL'
,p_associated_item=>wwv_flow_imp.id(10000000000000024)
,p_error_display_location=>'INLINE_WITH_FIELD_AND_NOTIFICATION'
);

-- ============================================================
-- 7. DYNAMIC ACTIONS
-- ============================================================

-- Cancel Dialog DA
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(10000000000000040)
,p_name=>'Cancel Dialog'
,p_event_sequence=>10
,p_triggering_element_type=>'BUTTON'
,p_triggering_button_id=>wwv_flow_imp.id(10000000000000010)
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'click'
);

wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(10000000000000041)
,p_event_id=>wwv_flow_imp.id(10000000000000040)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_action=>'NATIVE_DIALOG_CANCEL'
);

-- Show/Hide field based on condition
wwv_flow_imp_page.create_page_da_event(
 p_id=>wwv_flow_imp.id(10000000000000042)
,p_name=>'Show Due Date when Status is Active'
,p_event_sequence=>20
,p_triggering_element_type=>'ITEM'
,p_triggering_element=>'P_PAGE_STATUS'
,p_condition_element=>'P_PAGE_STATUS'
,p_triggering_condition_type=>'EQUALS'
,p_triggering_expression=>'ACTIVE'
,p_bind_type=>'bind'
,p_execution_type=>'IMMEDIATE'
,p_bind_event_type=>'change'
);

-- TRUE action: Show
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(10000000000000043)
,p_event_id=>wwv_flow_imp.id(10000000000000042)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_action=>'NATIVE_SHOW'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P_PAGE_DUE_DATE'
,p_attribute_01=>'N'
);

-- FALSE action: Hide
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(10000000000000044)
,p_event_id=>wwv_flow_imp.id(10000000000000042)
,p_event_result=>'FALSE'
,p_action_sequence=>10
,p_execute_on_page_init=>'Y'
,p_action=>'NATIVE_HIDE'
,p_affected_elements_type=>'ITEM'
,p_affected_elements=>'P_PAGE_DUE_DATE'
,p_attribute_01=>'N'
);

-- ============================================================
-- 8. PROCESSES
-- ============================================================

-- Form Init (load data) - runs on page load
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10000000000000050)
,p_process_sequence=>1
,p_process_point=>'AFTER_HEADER'
,p_region_id=>wwv_flow_imp.id(10000000000000001)
,p_process_type=>'NATIVE_FORM_INIT'
,p_process_name=>'Fetch Row from YOUR_TABLE_NAME'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
);

-- Form DML (save changes) - runs on submit
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10000000000000051)
,p_process_sequence=>1
,p_process_point=>'AFTER_SUBMIT'
,p_region_id=>wwv_flow_imp.id(10000000000000001)
,p_process_type=>'NATIVE_FORM_DML'
,p_process_name=>'Process Row of YOUR_TABLE_NAME'
,p_attribute_06=>'Y'                     -- Return primary key
,p_attribute_08=>'N'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_success_message=>'Action Processed.'
);

-- Close Dialog - runs after successful DML
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(10000000000000052)
,p_process_sequence=>11
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_attribute_02=>'N'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
);

wwv_flow_imp.component_end;
end;
/
