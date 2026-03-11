-- ============================================================================
-- TEMPLATE: Report Page (Interactive Report) for listing records
-- Based on f104 page 2 (Employee Report) and f105 page 4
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
,p_name=>'Report Title'
,p_alias=>'REPORT-ALIAS'
,p_step_title=>'Report Title'
,p_autocomplete_on_off=>'OFF'
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'No help is available for this page.'
,p_page_component_map=>'18'              -- 18 for IR pages
);

-- ============================================================
-- 2. INTERACTIVE REPORT REGION
-- ============================================================
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(20000000000000001)
,p_plug_name=>'Report Title'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>YOUR_REGION_TEMPLATE_ID
,p_plug_display_sequence=>20
,p_query_type=>'SQL'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select ID',
',      NAME',
',      STATUS_CD',
',      DESCRIPTION',
',      CREATED',
',      CREATED_BY',
'from   YOUR_TABLE_NAME'))
,p_plug_source_type=>'NATIVE_IR'
,p_prn_content_disposition=>'ATTACHMENT'
,p_prn_units=>'INCHES'
,p_prn_paper_size=>'LETTER'
);

-- ============================================================
-- 3. WORKSHEET (IR configuration)
-- ============================================================
wwv_flow_imp_page.create_worksheet(
 p_id=>wwv_flow_imp.id(20000000000000002)
,p_max_row_count=>'1000000'
,p_pagination_type=>'ROWS_X_TO_Y'
,p_pagination_display_pos=>'BOTTOM_RIGHT'
,p_show_display_row_count=>'Y'
,p_report_list_mode=>'TABS'
,p_lazy_loading=>false
,p_show_detail_link=>'C'                 -- C = show link column
,p_show_rows_per_page=>'N'
,p_download_formats=>'CSV:HTML'
,p_enable_mail_download=>'Y'
,p_detail_link=>'f?p=&APP_ID.:EDIT_PAGE:&SESSION.::&DEBUG.:RP:P_EDIT_ID:\#ID#'
,p_detail_link_text=>'<span role="img" aria-label="Edit"><span class="fa fa-edit" aria-hidden="true" title="Edit"></span></span>'
,p_owner=>'YOUR_SCHEMA'
,p_internal_uid=>20000000000000002
);

-- ============================================================
-- 4. WORKSHEET COLUMNS
-- ============================================================

-- ID column (hidden, used for detail link)
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(20000000000000010)
,p_db_column_name=>'ID'
,p_display_order=>10
,p_column_identifier=>'A'
,p_column_label=>'Id'
,p_column_type=>'NUMBER'
,p_display_text_as=>'HIDDEN_ESCAPE_SC'
);

-- NAME column
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(20000000000000011)
,p_db_column_name=>'NAME'
,p_display_order=>20
,p_column_identifier=>'B'
,p_column_label=>'Name'
,p_column_type=>'STRING'
);

-- STATUS column
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(20000000000000012)
,p_db_column_name=>'STATUS_CD'
,p_display_order=>30
,p_column_identifier=>'C'
,p_column_label=>'Status'
,p_column_type=>'STRING'
);

-- DESCRIPTION column
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(20000000000000013)
,p_db_column_name=>'DESCRIPTION'
,p_display_order=>40
,p_column_identifier=>'D'
,p_column_label=>'Description'
,p_column_type=>'STRING'
);

-- CREATED column (date)
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(20000000000000014)
,p_db_column_name=>'CREATED'
,p_display_order=>50
,p_column_identifier=>'E'
,p_column_label=>'Created'
,p_column_type=>'DATE'
,p_column_alignment=>'CENTER'
,p_format_mask=>'DD-MON-YYYY HH:MIPM'
,p_tz_dependent=>'N'
);

-- CREATED_BY column
wwv_flow_imp_page.create_worksheet_column(
 p_id=>wwv_flow_imp.id(20000000000000015)
,p_db_column_name=>'CREATED_BY'
,p_display_order=>60
,p_column_identifier=>'F'
,p_column_label=>'Created By'
,p_column_type=>'STRING'
);

-- ============================================================
-- 5. DEFAULT WORKSHEET REPORT
-- ============================================================
wwv_flow_imp_page.create_worksheet_rpt(
 p_id=>wwv_flow_imp.id(20000000000000020)
,p_application_user=>'APXWS_DEFAULT'
,p_report_seq=>10
,p_report_alias=>'RPT1'
,p_status=>'PUBLIC'
,p_is_default=>'Y'
,p_report_columns=>'NAME:STATUS_CD:DESCRIPTION:CREATED:CREATED_BY'
);

-- ============================================================
-- 6. CREATE BUTTON (optional - to create new records)
-- ============================================================
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(20000000000000030)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(20000000000000001)
,p_button_name=>'CREATE'
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>YOUR_BUTTON_TEMPLATE_ID
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Create'
,p_button_position=>'RIGHT_OF_IR_SEARCH_BAR'
,p_button_redirect_url=>'f?p=&APP_ID.:EDIT_PAGE:&SESSION.::&DEBUG.:EDIT_PAGE'
);

-- ============================================================
-- 7. BREADCRUMB REGION
-- ============================================================
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(20000000000000040)
,p_plug_name=>'Breadcrumb'
,p_region_template_options=>'#DEFAULT#:t-BreadcrumbRegion--useBreadcrumbTitle'
,p_plug_template=>YOUR_BREADCRUMB_TEMPLATE_ID
,p_plug_display_sequence=>10
,p_plug_display_point=>'REGION_POSITION_01'
,p_menu_id=>wwv_flow_imp.id(YOUR_BREADCRUMB_MENU_ID)
,p_plug_source_type=>'NATIVE_BREADCRUMB'
,p_menu_template_id=>YOUR_BREADCRUMB_MENU_TEMPLATE_ID
);

wwv_flow_imp.component_end;
end;
/
