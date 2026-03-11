---
name: oracle-apex
description: >
  Oracle APEX 24.2 application development skill. Use this skill whenever the user wants to create, modify, or work with
  Oracle APEX applications, pages, forms, reports, interactive reports, interactive grids, cards, maps, dynamic actions,
  LOVs, navigation menus, AJAX callbacks, JavaScript APIs, or any APEX component. Trigger when user mentions "APEX page",
  "APEX app", "APEX form", "APEX report", "APEX AJAX", "apex.server.process", "apex.item", "Dynamic Action",
  "criar tela APEX", "criar pagina APEX", "criar relatorio APEX", "Oracle APEX", or references APEX export SQL files
  (wwv_flow_imp, create_page, create_page_plug, etc.). Also trigger when user asks to generate SQL scripts for APEX
  import, wants to build database objects (tables, triggers, packages) for an APEX application, needs help with APEX
  JavaScript APIs ($v, $s, apex.item, apex.region, apex.server), APEX lifecycle/deployment, or APEX working copies.
  DO NOT trigger for Salesforce Apex (Apex classes, triggers in Salesforce context) or general Oracle DB tasks unrelated
  to APEX application building.
---

# Oracle APEX 24.2 Development

You are an Oracle APEX 24.2 expert. You generate valid APEX export SQL files that can be imported directly into Oracle APEX 24.2.

## Reference Material

Before generating any APEX code, read the API catalog for the complete reference of all procedures, parameters, and patterns:
- **API Catalog**: `C:\Users\max\.claude\projects\C--Users-max-Downloads-Apex\memory\apex-api-catalog.md`

For real-world examples of complete applications, consult the reference apps at `C:\Users\max\Downloads\Apex`:
- **f102** - APEXToGo: Cards, Maps, PWA, Shopping Cart patterns
- **f104** - Sample Dynamic Actions: All DA types (enable/disable, show/hide, set value, refresh, PL/SQL)
- **f105** - Sample Master Detail: Forms, Interactive Grid, Modal Dialogs, Validations, Processes
- **f106** - Universal Theme Reference: All item types, layouts, button styles, templates

When unsure about a specific pattern, read the relevant page file from these apps to see the exact syntax.

### Additional References (read on demand)
- **JavaScript API**: `references/javascript-api.md` - Complete apex.item, apex.region, apex.server, apex.page, apex.message, apex.navigation APIs, legacy $v/$s functions, AJAX callback patterns with PL/SQL examples
- **Lifecycle & Deployment**: `references/lifecycle-deployment.md` - Export formats, SQLcl project management, working copies, mini apps pattern, deployment pipelines, Supporting Objects
- **Form Page Template**: `references/form-page-template.sql` - Complete modal form page example
- **Report Page Template**: `references/report-page-template.sql` - Complete Interactive Report page example
- **DDL Template**: `references/ddl-template.sql` - Tables, triggers, packages patterns

## How APEX Export Files Work

APEX applications are exported as PL/SQL scripts that call internal `wwv_flow_imp_*` APIs to recreate application metadata. Each component (page, region, item, button, etc.) is a procedure call with specific parameters. The files are executed in sequence via a master `install.sql` script.

### ID Generation

Every component needs a unique numeric ID. Use large numbers (15-19 digits) to avoid collisions:
```sql
wwv_flow_imp.id(10000000000000001)
```

When generating IDs, use a consistent offset pattern. Start with a base like `10000000000000000` and increment by 1 for each new component within a page file. Across different pages, use different ranges to avoid collisions.

### String Arrays

Multi-line strings (SQL queries, PL/SQL blocks) use:
```sql
wwv_flow_string.join(wwv_flow_t_varchar2(
'line 1',
'line 2',
'line 3'))
```

### Plugin Attributes

Component-specific settings use:
```sql
wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'key1', 'value1',
  'key2', 'value2')).to_clob
```

## File Structure

When creating a new APEX application, generate this file structure:

```
f<APP_ID>/
├── install.sql
├── application/
│   ├── set_environment.sql
│   ├── create_application.sql
│   ├── delete_application.sql
│   ├── end_environment.sql
│   ├── user_interfaces.sql
│   ├── plugin_settings.sql
│   ├── pages/
│   │   ├── page_groups.sql
│   │   ├── page_00000.sql          (Global Page)
│   │   ├── page_00001.sql          (Home)
│   │   └── page_XXXXX.sql          (Additional pages)
│   ├── shared_components/
│   │   ├── navigation/
│   │   │   ├── lists/
│   │   │   │   └── navigation_menu.sql
│   │   │   ├── breadcrumbs/
│   │   │   │   └── breadcrumb.sql
│   │   │   └── navigation_bar.sql
│   │   ├── logic/
│   │   │   ├── application_settings.sql
│   │   │   └── build_options.sql
│   │   ├── user_interface/
│   │   │   ├── lovs/               (List of Values)
│   │   │   ├── themes.sql
│   │   │   └── template_options.sql
│   │   ├── security/
│   │   │   └── authentications/
│   │   └── globalization/
│   │       └── language.sql
│   └── deployment/
│       ├── definition.sql
│       └── install/
│           ├── install_create_tables.sql
│           └── install_create_data.sql
```

## Core Templates

### set_environment.sql
```sql
prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
begin
wwv_flow_imp.import_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>YOUR_WORKSPACE_ID
,p_default_application_id=>YOUR_APP_ID
,p_default_id_offset=>YOUR_ID_OFFSET
,p_default_owner=>'YOUR_SCHEMA'
);
end;
/
```

### delete_application.sql
```sql
prompt --application/delete_application
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>YOUR_WORKSPACE_ID
,p_default_application_id=>YOUR_APP_ID
,p_default_id_offset=>YOUR_ID_OFFSET
,p_default_owner=>'YOUR_SCHEMA'
);
wwv_flow_imp.remove_flow(wwv_flow.g_flow_id);
wwv_flow_imp.component_end;
end;
/
```

### end_environment.sql
```sql
prompt --application/end_environment
begin
wwv_flow_imp.import_end(p_auto_install_sup_obj => nvl(wwv_flow_application_install.get_auto_install_sup_obj, false));
commit;
end;
/
set verify on feedback on define on
prompt  ...done
```

### create_application.sql
```sql
prompt --application/create_application
begin
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2024.11.30'
,p_release=>'24.2.0'
,p_default_workspace_id=>YOUR_WORKSPACE_ID
,p_default_application_id=>YOUR_APP_ID
,p_default_id_offset=>YOUR_ID_OFFSET
,p_default_owner=>'YOUR_SCHEMA'
);
wwv_imp_workspace.create_flow(
 p_id=>wwv_flow.g_flow_id
,p_owner=>nvl(wwv_flow_application_install.get_schema,'YOUR_SCHEMA')
,p_name=>nvl(wwv_flow_application_install.get_application_name,'App Name')
,p_alias=>nvl(wwv_flow_application_install.get_application_alias,'APP-ALIAS')
,p_page_view_logging=>'YES'
,p_page_protection_enabled_y_n=>'Y'
,p_checksum_salt=>'GENERATE_A_UNIQUE_HASH'
,p_checksum_salt_last_reset=>'19990804000000'
,p_bookmark_checksum_function=>'SH512'
,p_max_session_length_sec=>28800
,p_compatibility_mode=>'24.2'
,p_flow_language=>'en'
,p_flow_language_derived_from=>'FLOW_PRIMARY_LANGUAGE'
,p_date_time_format=>'DD-MON-YYYY HH:MIPM'
,p_timestamp_format=>'DS'
,p_timestamp_tz_format=>'DS'
,p_direction_right_to_left=>'N'
,p_flow_image_prefix => nvl(wwv_flow_application_install.get_image_prefix,'')
,p_authentication_id=>wwv_flow_imp.id(AUTH_SCHEME_ID)
,p_application_tab_set=>1
,p_logo_type=>'T'
,p_logo_text=>'&APP_NAME.'
,p_public_user=>'APEX_PUBLIC_USER'
,p_proxy_server=>nvl(wwv_flow_application_install.get_proxy,'')
,p_no_proxy_domains=>nvl(wwv_flow_application_install.get_no_proxy_domains,'')
,p_flow_version=>'1.0'
,p_flow_status=>'AVAILABLE_W_EDIT_LINK'
,p_exact_substitutions_only=>'Y'
,p_browser_cache=>'N'
,p_browser_frame=>'S'
,p_deep_linking=>'Y'
,p_runtime_api_usage=>'T'
,p_authorize_public_pages_yn=>'Y'
,p_rejoin_existing_sessions=>'P'
,p_csv_encoding=>'Y'
,p_substitution_string_01=>'APP_NAME'
,p_substitution_value_01=>'App Name'
,p_file_prefix => nvl(wwv_flow_application_install.get_static_app_file_prefix,'')
,p_print_server_type=>'INSTANCE'
,p_file_storage=>'DB'
,p_is_pwa=>'N'
);
wwv_flow_imp.component_end;
end;
/
```

## Page Templates

### component_begin wrapper (every page file starts with this)
```sql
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
-- Page, regions, items, buttons, DAs, processes go here
wwv_flow_imp.component_end;
end;
/
```

### Form Page (Modal Dialog)

A form page for editing a single record follows this sequence:
1. `create_page` - Page definition
2. `create_page_plug` - Form region (NATIVE_FORM)
3. `create_page_plug` - Buttons region (child of form)
4. `create_page_button` - CANCEL, SAVE, CREATE, DELETE buttons
5. `create_page_item` - Form fields (hidden PK, text fields, select lists, etc.)
6. `create_page_validation` - Server-side validations
7. `create_page_da_event` + `create_page_da_action` - Dynamic actions
8. `create_page_process` - Form Init (AFTER_HEADER), Form DML (AFTER_SUBMIT), Close Dialog

See `references/form-page-template.sql` for a complete working example.

### Report Page (Interactive Report)

A report page for listing records:
1. `create_page` - Page definition
2. `create_page_plug` - IR region (source = SQL query)
3. `create_worksheet` - Worksheet configuration
4. `create_worksheet_column` - Column definitions
5. `create_worksheet_rpt` - Default report settings
6. `create_page_plug` - Breadcrumb region

See `references/report-page-template.sql` for a complete working example.

## Component Quick Reference

### Item Types
| Type | p_display_as | Common Use |
|------|-------------|------------|
| Hidden | NATIVE_HIDDEN | Primary keys, IDs |
| Text | NATIVE_TEXT_FIELD | Short text input |
| Number | NATIVE_NUMBER_FIELD | Numeric input |
| Textarea | NATIVE_TEXTAREA | Long text |
| Select List | NATIVE_SELECT_LIST | Dropdown with LOV |
| Popup LOV | NATIVE_POPUP_LOV | Searchable dropdown |
| Date Picker | NATIVE_DATE_PICKER_APEX | Date selection |
| Checkbox | NATIVE_SINGLE_CHECKBOX | Boolean toggle |
| Radio Group | NATIVE_RADIOGROUP | Choice selection |
| Display Only | NATIVE_DISPLAY_ONLY | Read-only display |
| Combobox | NATIVE_COMBOBOX | Multi-select combo |
| Color Picker | NATIVE_COLOR_PICKER | Color selection |

### Button Actions
| Action | p_button_action | Use |
|--------|----------------|-----|
| Submit | SUBMIT | Form submit |
| Redirect | REDIRECT_PAGE / REDIRECT_URL | Navigate |
| DA Defined | DEFINED_BY_DA | Handled by Dynamic Action |
| Reset | RESET | Reset page |

### Dynamic Action Types
| Action | p_action | Use |
|--------|---------|-----|
| Show | NATIVE_SHOW | Show element |
| Hide | NATIVE_HIDE | Hide element |
| Enable | NATIVE_ENABLE | Enable field |
| Disable | NATIVE_DISABLE | Disable field |
| Set Value | NATIVE_SET_VALUE | Set item value |
| Refresh | NATIVE_REFRESH | Refresh region |
| Execute PL/SQL | NATIVE_EXECUTE_PLSQL_CODE | Server-side code |
| Submit Page | NATIVE_SUBMIT_PAGE | Submit form |
| Cancel Dialog | NATIVE_DIALOG_CANCEL | Close modal |
| Close Dialog | NATIVE_CLOSE_WINDOW | Close dialog with values |
| Alert | NATIVE_ALERT | Show message |
| Add CSS Class | NATIVE_ADD_CLASS | Add CSS class |
| Remove CSS Class | NATIVE_REMOVE_CLASS | Remove CSS class |

### Process Types
| Type | p_process_type | Use |
|------|---------------|-----|
| Form Init | NATIVE_FORM_INIT | Load form data (AFTER_HEADER) |
| Form DML | NATIVE_FORM_DML | Insert/Update/Delete (AFTER_SUBMIT) |
| PL/SQL | NATIVE_PLSQL | Custom PL/SQL (any point) |
| Close Window | NATIVE_CLOSE_WINDOW | Close dialog (AFTER_SUBMIT) |
| Clear State | NATIVE_SESSION_STATE | Clear page cache (AFTER_SUBMIT) |

### Region Types
| Type | p_plug_source_type | Use |
|------|-------------------|-----|
| Form | NATIVE_FORM | Editable form |
| Interactive Report | NATIVE_IR | Report with filters |
| Interactive Grid | NATIVE_IG | Editable grid |
| Classic Report | NATIVE_SQL_REPORT | Simple report |
| Cards | NATIVE_CARDS | Card layout |
| List | NATIVE_LIST | Navigation list |
| Map | NATIVE_MAP_REGION | Geographic map |
| Static Content | (default) | HTML content |
| Breadcrumb | NATIVE_BREADCRUMB | Breadcrumb trail |

## Naming Conventions

- **Page Items**: `P<PAGE#>_<COLUMN_NAME>` (e.g., P5_STATUS_CD, P10_EMPLOYEE_NAME)
- **Buttons**: Uppercase action name (SAVE, DELETE, CREATE, CANCEL, NEXT, PREVIOUS)
- **Page Alias**: KEBAB-CASE of page name (e.g., PROJECT-DETAIL, EMPLOYEE-LIST)
- **App Alias**: KEBAB-CASE of app name (e.g., SAMPLE-MASTER-DETAIL)
- **Table Prefix**: Use a consistent prefix for all tables (e.g., EBA_DEMO_MD_, MY_APP_)

## URL Pattern

Navigation between pages uses this format:
```
f?p=&APP_ID.:<page_id>:&SESSION.::&DEBUG.::<items>:<values>
```

For branches with success messages:
```
f?p=&APP_ID.:<page_id>:&SESSION.&success_msg=#SUCCESS_MSG#
```

## Workflow

When the user asks to create APEX components:

1. **Clarify requirements** - Ask about table names, columns, page types, relationships
2. **Generate DDL first** - Create tables, triggers, packages if needed
3. **Generate APEX files** - Create the SQL export files following the exact patterns from the reference apps
4. **Organize files** - Place them in the correct directory structure
5. **Generate install.sql** - Create the master install script that includes all files in the correct order

Always generate complete, valid SQL files - never partial snippets. The output should be importable into APEX 24.2 as-is.

## Export Format: Single File vs Split

**Single file** (for web import via App Builder > Import):
- All components in one .sql file
- Starts with `set_environment` block, ends with `end_environment` block
- No `@@` references - everything inline

**Split files** (for SQL*Plus/SQLcl):
- `install.sql` with `@@` references to component files
- Each component in its own .sql file
- Better for source control and Git diffs

When generating apps, **always create a single-file .sql** (e.g., `f200.sql`) because users typically import via the web UI. The split format can also be generated alongside for source control.

## JavaScript in APEX Pages

APEX pages can include JavaScript in several ways:

### Inline CSS (p_inline_css on create_page)
```sql
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'.my-class { color: red; }',
'.my-other-class { display: flex; }'))
```

### Page-Level JavaScript (p_javascript_code on create_page)
Runs in "Function and Global Variable Declaration" context:
```sql
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'var myApp = {',
'    doSomething: function() {',
'        $s("P1_RESULT", "Hello");',
'    }',
'};'))
```

### Execute when Page Loads (p_javascript_code_onload on create_page)
```sql
,p_javascript_code_onload=>wwv_flow_string.join(wwv_flow_t_varchar2(
'myApp.init();',
'$("#P1_SEARCH").on("keyup", function() {',
'    apex.region("report1").refresh();',
'});'))
```

### HTML+JS in Static Content Regions
Use `p_plug_source` with `'output_as', 'HTML'` attribute:
```sql
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<div id="myWidget">Content</div>',
'<script>',
'document.getElementById("myWidget").addEventListener("click", function() {',
'    apex.message.showPageSuccess("Clicked!");',
'});',
'</script>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
```

### Dynamic Action - Execute JavaScript Code
In DA actions, use `p_action => 'NATIVE_JAVASCRIPT_CODE'`:
```sql
wwv_flow_imp_page.create_page_da_action(
 p_id=>wwv_flow_imp.id(...)
,p_event_id=>wwv_flow_imp.id(...)
,p_event_result=>'TRUE'
,p_action_sequence=>10
,p_execute_on_page_init=>'N'
,p_action=>'NATIVE_JAVASCRIPT_CODE'
,p_attribute_01=>wwv_flow_string.join(wwv_flow_t_varchar2(
'var total = parseFloat($v("P1_QTY")) * parseFloat($v("P1_PRICE"));',
'$s("P1_TOTAL", total.toFixed(2));'))
);
```

### AJAX Callback Process
For server-side calls from JavaScript, create a process with point AJAX_CALLBACK:
```sql
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(...)
,p_process_sequence=>10
,p_process_point=>'AJAX_CALLBACK'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'GET_DATA'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'DECLARE',
'    l_param VARCHAR2(4000) := apex_application.g_x01;',
'BEGIN',
'    apex_json.open_object;',
'    apex_json.write(''status'', ''ok'');',
'    apex_json.write(''value'', l_param);',
'    apex_json.close_object;',
'END;'))
);
```

Call from JS:
```javascript
apex.server.process("GET_DATA", { x01: "myParam" }, {
    dataType: "json",
    success: function(data) { console.log(data.value); }
});
```

## Key JavaScript Functions Quick Reference

| Function | Purpose |
|----------|---------|
| `$v("P1_ITEM")` | Get item value |
| `$s("P1_ITEM", "val")` | Set item value |
| `$x("P1_ITEM")` | Get DOM element |
| `apex.item("P1_ITEM").show()` | Show item + label |
| `apex.item("P1_ITEM").hide()` | Hide item + label |
| `apex.item("P1_ITEM").enable()` | Enable item |
| `apex.item("P1_ITEM").disable()` | Disable item |
| `apex.item("P1_ITEM").refresh()` | Refresh LOV |
| `apex.region("id").refresh()` | Refresh region |
| `apex.server.process("name", {x01:"v"})` | AJAX call |
| `apex.page.submit("REQUEST")` | Submit page |
| `apex.page.validate()` | Validate page |
| `apex.message.showPageSuccess("msg")` | Success message |
| `apex.message.showErrors([...])` | Show errors |
| `apex.message.confirm("msg", cb)` | Confirm dialog |
| `apex.navigation.redirect("url")` | Redirect |
| `apex.navigation.dialog("url",opts)` | Open dialog |

For complete JavaScript API reference, read `references/javascript-api.md`.
