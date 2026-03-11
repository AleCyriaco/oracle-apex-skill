# Oracle APEX JavaScript API Reference

## Namespaces (APEX 24.2)

| Namespace | Purpose |
|-----------|---------|
| apex | Top-level namespace |
| apex.item | Page item manipulation |
| apex.region | Region manipulation |
| apex.server | AJAX/Server communication |
| apex.page | Page-level functions |
| apex.message | Messages and notifications |
| apex.navigation | Navigation and redirects |
| apex.navigation.dialog | Dialog management |
| apex.navigation.popup | Popup windows |
| apex.da | Dynamic Actions |
| apex.event | Event handling |
| apex.debug | Debug logging |
| apex.lang | Language/i18n utilities |
| apex.locale | Locale formatting |
| apex.date | Date utilities |
| apex.util | General utilities |
| apex.storage | Client-side storage |
| apex.theme | Theme functions |
| apex.actions | Actions framework |
| apex.model | Data models (IG) |
| apex.pwa | Progressive Web App |
| apex.widget | Widget framework |

## Legacy Global Functions

```javascript
// Get item value (shorthand)
$v("P1_ITEM")                    // Returns string value
$v2("P1_ITEM")                   // Returns array of values (for multi-select)

// Set item value (shorthand)
$s("P1_ITEM", "new value")       // Sets value
$s("P1_ITEM", "value", "display") // Sets value and display

// Get DOM element
$x("P1_ITEM")                   // Returns DOM element by ID

// Disable/Enable
$x_disableItem("P1_ITEM", true)  // Disable
$x_disableItem("P1_ITEM", false) // Enable

// Show/Hide
$x_Show("P1_ITEM")              // Show element
$x_Hide("P1_ITEM")              // Hide element
$x_Toggle("P1_ITEM")            // Toggle visibility
```

## apex.item API

```javascript
// Get reference to item
var item = apex.item("P1_NAME");

// Properties
item.element    // jQuery object
item.node       // DOM element
item.value      // Get/set value
item.item_type  // Item type string

// Methods
item.getValue()                   // Get current value
item.setValue("value")             // Set value
item.setValue("value", "display")  // Set value and display text
item.show()                       // Show item and label
item.hide()                       // Hide item and label
item.enable()                     // Enable item
item.disable()                    // Disable item
item.isEmpty()                    // Check if empty
item.isChanged()                  // Check if value changed
item.isDisabled()                 // Check if disabled
item.setFocus()                   // Set focus
item.refresh()                    // Refresh (LOVs, etc.)
item.getValidity()                // Get validity state
item.getValidationMessage()       // Get validation message
item.getNativeValue()             // Get native type value (numbers, dates)
item.setStyle("color", "red")     // Set CSS style
item.addCssClass("myClass")       // Add CSS class
item.removeCssClass("myClass")    // Remove CSS class
item.afterModify()                // Trigger change event
item.displayValueFor("val")       // Get display value for return value
```

## apex.region API

```javascript
// Get reference to region
var region = apex.region("my_region_static_id");

// Methods
region.refresh()                  // Refresh region (AJAX)
region.focus()                    // Set focus to region
region.widget()                   // Get jQuery UI widget
region.call("method", args)       // Call region widget method
region.element                    // jQuery element

// Interactive Report specific
region.call("getActions")         // Get actions object

// Interactive Grid specific
var ig = apex.region("ig_static_id").widget();
var model = ig.interactiveGrid("getViews", "grid").model;
var view = ig.interactiveGrid("getViews", "grid");
var selectedRecords = view.getSelectedRecords();
```

## apex.server API (AJAX)

```javascript
// Call AJAX Callback Process
apex.server.process(
    "PROCESS_NAME",              // Name of AJAX Callback process
    {
        // Page items to send to server
        pageItems: "#P1_ITEM1,#P1_ITEM2",

        // Scalar parameters (accessible via apex_application.g_x01..g_x10)
        x01: "value1",
        x02: "value2",
        // ... up to x10

        // Array parameters (accessible via apex_application.g_f01..g_f50)
        f01: ["val1", "val2", "val3"],
        // ... up to f50
    },
    {
        // Options
        dataType: "json",          // "text", "json", "html", "xml"
        loadingIndicator: "#P1_ITEM",
        loadingIndicatorPosition: "centered",

        // Success callback
        success: function(data) {
            console.log(data);
        },

        // Error callback
        error: function(jqXHR, textStatus, errorThrown) {
            apex.message.showErrors([{
                type: "error",
                location: "page",
                message: errorThrown
            }]);
        },

        // Complete callback
        complete: function() {
            // Always runs
        }
    }
);

// Using Promise-style (.done/.fail)
apex.server.process("MY_PROCESS", {
    x01: "param1"
}).done(function(data) {
    // Success
}).fail(function(jqXHR, textStatus, errorThrown) {
    // Error
});

// Plugin AJAX
apex.server.plugin(
    "ajaxIdentifier",            // From p_plugin.ajax_identifier
    { pageItems: "#P1_ITEM" },
    { dataType: "json" }
);
```

### PL/SQL AJAX Callback Process

Create an AJAX Callback process on the page (Process Point = AJAX Callback):

```plsql
-- Access scalar parameters
DECLARE
    l_param1 VARCHAR2(4000) := apex_application.g_x01;
    l_param2 VARCHAR2(4000) := apex_application.g_x02;
BEGIN
    -- Access array parameters
    FOR i IN 1..apex_application.g_f01.COUNT LOOP
        -- Process apex_application.g_f01(i)
        NULL;
    END LOOP;

    -- Access page item values (sent via pageItems)
    -- They are available as bind variables :P1_ITEM1

    -- Return JSON response
    apex_json.open_object;
    apex_json.write('success', true);
    apex_json.write('message', 'Operation completed');
    apex_json.close_object;

EXCEPTION
    WHEN OTHERS THEN
        apex_json.open_object;
        apex_json.write('success', false);
        apex_json.write('message', SQLERRM);
        apex_json.close_object;
END;
```

### Return data with htp.p (simple text):

```plsql
BEGIN
    htp.p('Hello from server: ' || apex_application.g_x01);
END;
```

## apex.page API

```javascript
// Submit page
apex.page.submit("REQUEST_VALUE");

// Submit with options
apex.page.submit({
    request: "SAVE",
    set: {
        "P1_ITEM": "value"
    },
    showWait: true,
    validate: true
});

// Validate page
var isValid = apex.page.validate();

// Confirm before action
apex.page.confirm("Are you sure?", "DELETE");

// Cancel unsaved changes warning
apex.page.cancelWarnOnUnsavedChanges();
```

## apex.message API

```javascript
// Show page success message
apex.message.showPageSuccess("Record saved successfully.");

// Show error messages
apex.message.showErrors([
    {
        type: "error",
        location: ["page", "inline"],
        pageItem: "P1_NAME",
        message: "Name is required.",
        unsafe: false
    }
]);

// Clear all errors
apex.message.clearErrors();

// Alert dialog
apex.message.alert("Alert message", function() {
    // Callback after OK
});

// Confirm dialog
apex.message.confirm("Are you sure?", function(okPressed) {
    if (okPressed) {
        // User clicked OK
    }
});
```

## apex.navigation API

```javascript
// Redirect to page
apex.navigation.redirect("f?p=&APP_ID.:2:&SESSION.");

// Open URL in dialog
apex.navigation.dialog(
    "f?p=&APP_ID.:5:&SESSION.::NO::P5_ID:" + id,
    {
        title: "Edit Record",
        height: "auto",
        width: "720",
        modal: true,
        dialog: null
    },
    "t-Dialog-page--standard",
    "#" + this.triggeringElement.id
);

// Open popup window
apex.navigation.popup({
    url: "https://example.com",
    name: "myPopup",
    width: 800,
    height: 600
});

// Close dialog
apex.navigation.dialog.close(true);  // true = fire dialog closed event
apex.navigation.dialog.cancel(true); // Cancel dialog
```

## apex.event API

```javascript
// Trigger custom event
apex.event.trigger("#my_region", "apexrefresh");
apex.event.trigger(document, "myCustomEvent", { data: "value" });
```

## apex.debug API

```javascript
apex.debug.message(apex.debug.LOG_LEVEL.INFO, "Debug message");
apex.debug.info("Info message");
apex.debug.warn("Warning message");
apex.debug.error("Error message");
apex.debug.trace("Trace message");
```

## apex.util API

```javascript
// Escape HTML
apex.util.escapeHTML("<script>alert('xss')</script>");

// Show/hide spinner
var spinner = apex.util.showSpinner($("#my_region"));
// Later: spinner.remove();

// Debounce function
var debouncedFn = apex.util.debounce(function() {
    // Do something
}, 300);

// Get/set URL parameter
apex.util.getTopApex()  // Get top-level APEX object (in iframes)
```

## Common Patterns

### Dynamic Action - Execute JavaScript Code
```javascript
// In DA action of type "Execute JavaScript Code":
// this.triggeringElement - the element that triggered the DA
// this.affectedElements - jQuery set of affected elements
// this.action           - the DA action object
// this.browserEvent     - the original browser event
// this.data             - any data passed with the event

// Refresh a region
apex.region("my_region").refresh();

// Set item value based on another
$s("P1_TOTAL", parseFloat($v("P1_QTY")) * parseFloat($v("P1_PRICE")));

// Show/hide based on condition
if ($v("P1_TYPE") === "OTHER") {
    apex.item("P1_OTHER_DESC").show();
} else {
    apex.item("P1_OTHER_DESC").hide();
}
```

### Page Load JavaScript (Function and Global Variable Declaration)
```javascript
// Runs when page loads (use in page property "Function and Global Variable Declaration")
var myApp = {
    init: function() {
        // Initialization code
    },
    calculate: function() {
        var total = parseFloat($v("P1_QTY")) * parseFloat($v("P1_PRICE"));
        $s("P1_TOTAL", total.toFixed(2));
    }
};
```

### Execute when Page Loads
```javascript
// Runs after page is fully loaded (use in page property "Execute when Page Loads")
myApp.init();
$("#P1_SEARCH").on("keyup", apex.util.debounce(function() {
    apex.region("report_region").refresh();
}, 300));
```
