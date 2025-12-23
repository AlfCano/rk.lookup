// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};
        return fullPath;
    }
  
    var method = getValue("method");
    var nm_val = getValue("nomatch_val");
    var nm_quote = getValue("nomatch_quote");

    // Prepare the replacement string
    var replace_str = "";
    if (nm_val != "") {
        if (nm_quote == "1") {
            replace_str = "\"" + nm_val + "\"";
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
            if (isNaN(c)) return "\"" + c + "\"";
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
  
    if (cmd != "") {
        echo("full_res <- " + cmd + "\n");
        echo("preview_data <- head(data.frame(Target = " + target_preview + ", Lookup_Result = full_res), 50)\n");
    }
  
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(lookup)){stop(" + i18n("Preview not available, because package lookup is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(lookup)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog
	var method = getValue("method");

	// the R code to be evaluated

    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};
        return fullPath;
    }
  
    var method = getValue("method");
    var nm_val = getValue("nomatch_val");
    var nm_quote = getValue("nomatch_quote");

    // Prepare the replacement string
    var replace_str = "";
    if (nm_val != "") {
        if (nm_quote == "1") {
            replace_str = "\"" + nm_val + "\"";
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
            if (isNaN(c)) return "\"" + c + "\"";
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
  
    if (cmd != "") {
        echo("lookup_result <- " + cmd + "\n");
    }
  
}

function printout(is_preview){
	// read in variables from dialog
	var method = getValue("method");

	// printout the results
	if(!is_preview) {
		new Header(i18n("Lookup / Vlookup results")).print();	
	}
    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};
        return fullPath;
    }
  
    var method = getValue("method");
    var nm_val = getValue("nomatch_val");
    var nm_quote = getValue("nomatch_quote");

    // Prepare the replacement string
    var replace_str = "";
    if (nm_val != "") {
        if (nm_quote == "1") {
            replace_str = "\"" + nm_val + "\"";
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
            if (isNaN(c)) return "\"" + c + "\"";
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
  
    var save_name = getValue("save_obj.objectname");
    if (cmd != "") {
        echo("rk.header(\"Lookup Operation (" + method + ")\", level=3);\n");
        echo("rk.print(paste(\"Result saved to:\", \"" + save_name + "\"))\n");
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var saveObj = getValue("save_obj");
		var saveObjActive = getValue("save_obj.active");
		var saveObjParent = getValue("save_obj.parent");
		// assign object to chosen environment
		if(saveObjActive) {
			echo(".GlobalEnv$" + saveObj + " <- lookup_result\n");
		}	
	}

}

