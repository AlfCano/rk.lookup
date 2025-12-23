local({
  # =========================================================================================
  # 1. Package Definition and Metadata
  # =========================================================================================
  require(rkwarddev)
  rkwarddev.required("0.10-3")

  package_about <- rk.XML.about(
    name = "rk.lookup",
    author = person(
      given = "Alfonso",
      family = "Cano",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "An RKWard plugin for looking up values using the 'lookup' package. Features a single interface for both Vector-based lookup and Excel-style Vlookup.",
      version = "0.0.1", # Frozen
      url = "https://github.com/AlfCano/rk.lookup",
      license = "GPL (>= 3)"
    )
  )

  # Menu Hierarchy
  common_hierarchy <- list("data")

  # =========================================================================================
  # JS Helper
  # =========================================================================================
  js_parse_helper <- "
    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};
        return fullPath;
    }
  "

  # =========================================================================================
  # UI DEFINITION
  # =========================================================================================

  help_main <- rk.rkh.doc(
    title = rk.rkh.title(text = "Lookup / Vlookup"),
    summary = rk.rkh.summary(text = "Perform value lookups using either a Vector-based approach (lookup) or a Dataframe-based approach (vlookup)."),
    usage = rk.rkh.usage(text = "1. Select the Method (Vector or Excel-style). 2. Fill in the corresponding tab. 3. Define 'No Match' behavior."),
    settings = rk.rkh.settings(
      rk.rkh.setting(id = "method", text = "Choose between explicit vector matching or dataframe column matching."),
      rk.rkh.setting(id = "nomatch_val", text = "Value to return if no match is found (default NA).")
    )
  )

  # 1. Method Selector
  method_radio <- rk.XML.radio(label = "Lookup Method", options = list(
      "Vector (lookup::lookup)" = list(val = "lookup", chk = TRUE),
      "Excel Style (lookup::vlookup)" = list(val = "vlookup")
  ), id.name = "method")

  # 2. Common Variable Selector
  var_selector <- rk.XML.varselector(id.name = "var_selector")

  # 3. Inputs for Tab 1 (Vector Lookup)
  x_var <- rk.XML.varslot(label = "Target Vector (x)", source = "var_selector", id.name = "x_var")
  key_var <- rk.XML.varslot(label = "Key Vector (Match)", source = "var_selector", id.name = "key_var")
  val_var <- rk.XML.varslot(label = "Value Vector (Return)", source = "var_selector", id.name = "val_var")

  col_lookup <- rk.XML.col(
      x_var,
      key_var,
      val_var
  )

  # 4. Inputs for Tab 2 (Vlookup)
  vl_val <- rk.XML.varslot(label = "Lookup Value (Target)", source = "var_selector", id.name = "vl_val")
  vl_dict <- rk.XML.varslot(label = "Dictionary Dataframe", source = "var_selector", classes = "data.frame", id.name = "vl_dict")
  vl_col <- rk.XML.input(label = "Result Column (Name or Index)", initial = "2", id.name = "vl_col")
  vl_key_col <- rk.XML.input(label = "Lookup Column (Name or Index)", initial = "1", id.name = "vl_key_col")

  col_vlookup <- rk.XML.col(
      vl_val,
      vl_dict,
      vl_col,
      vl_key_col
  )

  # 5. The Tabbook (Using named list)
  main_tabs <- rk.XML.tabbook(
      label = "Settings",
      tabs = list(
          "Vector Settings" = col_lookup,
          "Vlookup Settings" = col_vlookup
      )
  )

  # 6. Common Options (Nomatch)
  nomatch_val <- rk.XML.input(label = "Custom No-Match Value (Default: NA)", id.name = "nomatch_val")
  nomatch_quote <- rk.XML.cbox(label = "Treat as Character (Quote)", value = "1", chk = TRUE, id.name = "nomatch_quote")

  # 7. Output
  save_obj <- rk.XML.saveobj(label = "Save Result as", chk = TRUE, initial = "lookup_result", id.name = "save_obj")
  preview_obj <- rk.XML.preview(mode = "data")

  # 8. Main Dialog Structure
  dialog_main <- rk.XML.dialog(
    label = "Lookup / Vlookup",
    child = rk.XML.row(
        var_selector,
        rk.XML.col(
            method_radio,
            main_tabs,
            rk.XML.frame(nomatch_val, nomatch_quote, label = "No Match Options"),
            save_obj,
            preview_obj
        )
    )
  )

  # =========================================================================================
  # JS LOGIC
  # =========================================================================================

  js_body <- '
    var method = getValue("method");
    var nm_val = getValue("nomatch_val");
    var nm_quote = getValue("nomatch_quote");

    // Prepare the replacement string
    var replace_str = "";
    if (nm_val != "") {
        if (nm_quote == "1") {
            replace_str = "\\\"" + nm_val + "\\\"";
        } else {
            replace_str = nm_val;
        }
    }

    var cmd = "";
    var cmd_core = ""; // The raw lookup command without nomatch logic
    var target_preview = "";

    if (method == "lookup") {
        // Vector Mode
        var x = getValue("x_var");
        var key = getValue("key_var");
        var val = getValue("val_var");
        target_preview = x;

        if (x != "" && key != "" && val != "") {
            // FIX: Do NOT pass nomatch to lookup() to avoid coercion error
            cmd_core = "lookup::lookup(x = " + x + ", key = " + key + ", value = " + val + ")";
        }
    } else {
        // Vlookup Mode
        var val = getValue("vl_val");
        var dict = getValue("vl_dict");
        var col = getValue("vl_col");
        var key_col = getValue("vl_key_col");
        target_preview = val;

        function formatCol(c) {
            if (!c) return "NULL";
            if (isNaN(c)) return "\\\"" + c + "\\\"";
            return c;
        }

        if (val != "" && dict != "") {
            // FIX: Do NOT pass nomatch to vlookup()
            cmd_core = "lookup::vlookup(x = " + val + ", data = " + dict + ", value = " + formatCol(col) + ", key = " + formatCol(key_col) + ")";
        }
    }

    // Wrap in ifelse if custom nomatch is provided
    if (cmd_core != "") {
        if (replace_str != "") {
            cmd = "ifelse(is.na(" + cmd_core + "), " + replace_str + ", " + cmd_core + ")";
        } else {
            cmd = cmd_core;
        }
    }
  '

  js_calc <- paste0(js_parse_helper, js_body, '
    if (cmd != "") {
        echo("lookup_result <- " + cmd + "\\n");
    }
  ')

  js_print <- paste0(js_parse_helper, js_body, '
    var save_name = getValue("save_obj.objectname");
    if (cmd != "") {
        echo("rk.header(\\"Lookup Operation (" + method + ")\\", level=3);\\n");
        echo("rk.print(paste(\\"Result saved to:\\", \\"" + save_name + "\\"))\\n");
    }
  ')

  js_preview <- paste0(js_parse_helper, js_body, '
    if (cmd != "") {
        echo("full_res <- " + cmd + "\\n");
        echo("preview_data <- head(data.frame(Target = " + target_preview + ", Lookup_Result = full_res), 50)\\n");
    }
  ')

  # =========================================================================================
  # BUILD SKELETON
  # =========================================================================================

  rk.plugin.skeleton(
    about = package_about,
    path = ".",
    xml = list(dialog = dialog_main),
    js = list(
        require = "lookup",
        calculate = js_calc,
        printout = js_print,
        preview = js_preview
    ),
    rkh = list(help = help_main),
    components = list(),
    pluginmap = list(
        name = "Lookup / Vlookup",
        hierarchy = common_hierarchy
    ),
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin package 'rk.lookup' generated successfully.\n")
  cat("To complete installation:\n")
  cat("  1. rk.updatePluginMessages(path=\".\")\n")
  cat("  2. devtools::install(\".\")\n")
})
