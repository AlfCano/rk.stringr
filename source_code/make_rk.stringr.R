# make_stringr_plugin.R
# This script programmatically generates an RKWard plugin for stringr string manipulation.
# To run: source("make_stringr_plugin.R")

local({
  # =========================================================================================
  # Package Definition and Metadata
  # =========================================================================================
  library(rkwarddev)
  rkwarddev.required("0.08-1")

  package_about <- rk.XML.about(
    name = "rk.stringr",
    author = person(
      given = "Alfonso",
      family = "Cano",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "An RKWard plugin for string manipulation using the 'stringr' library.",
      version = "0.2.0",
      url = "https://github.com/AlfCano/rk.stringr",
      license = "GPL (>= 3)"
    )
  )

  dependencies.info <- rk.XML.dependencies(
    dependencies = list(
      R.min = "3.5.0",
      package = list(name = "stringr", min = "1.4.0", repository = "CRAN")
    )
  )

  js_helpers <- "
    function cleanStr(val) {
        if(!val) return '';
        return val.replace(/\\\\/g, '\\\\\\\\').replace(/'/g, \"\\\\'\").replace(/\"/g, '\\\\\"');
    }

    function parseVar(fullPath) {
        if (!fullPath) return '';
        var raw_col = '';
        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/[\"']/g, '');
        } else if (fullPath.indexOf('$') > -1) {
            raw_col = fullPath.split('$')[1];
        } else {
            raw_col = fullPath;
        }
        return raw_col;
    }

    function emitStringr(df_id, vars_id, sfx_id, out_name, fn_expr, is_prev) {
        var df = getValue(df_id);
        var raw_vars = getValue(vars_id);
        if (!raw_vars) return;
        var sfx = cleanStr(getValue(sfx_id));

        if (df === '') {
            var vec_expr = raw_vars.split('\\n').filter(Boolean)[0];
            var call_str = fn_expr.replace('__STR__', vec_expr);
            if (is_prev) {
                echo('res_tmp <- ' + call_str + '\\n');
                echo('if (is.list(res_tmp) && !is.data.frame(res_tmp)) res_tmp <- vapply(res_tmp, function(x) paste(unlist(x), collapse = \"; \"), character(1))\\n');
                echo('preview_data <- utils::head(as.data.frame(res_tmp), 50)\\n');
            } else {
                echo(out_name + ' <- ' + call_str + '\\n');
            }
        } else {
            var cols = raw_vars.split('\\n').map(parseVar).filter(Boolean);
            if (cols.length === 0) return;
            var cols_r = 'c(' + cols.map(function(c){ return '\"' + c + '\"'; }).join(', ') + ')';
            var tgt = is_prev ? 'preview_data' : out_name;

            if (is_prev) {
                echo(tgt + ' <- utils::head(as.data.frame(' + df + '), 50)\\n');
            } else {
                echo(tgt + ' <- as.data.frame(' + df + ')\\n');
            }

            var loop_call = fn_expr.replace('__STR__', tgt + '[[col_nm]]');
            echo('for (col_nm in ' + cols_r + ') {\\n');
            echo('  out_col <- if (\"' + sfx + '\" != \"\") paste0(col_nm, \"' + sfx + '\") else col_nm\\n');
            echo('  val_res <- ' + loop_call + '\\n');
            echo('  if (is.matrix(val_res)) {\\n');
            echo('    colnames(val_res) <- paste0(out_col, \"_\", seq_len(ncol(val_res)))\\n');
            echo('    for (j in seq_len(ncol(val_res))) ' + tgt + '[[colnames(val_res)[j]]] <- val_res[, j]\\n');
            echo('  } else if (is.list(val_res)) {\\n');
            echo('    ' + tgt + '[[out_col]] <- vapply(val_res, function(x) paste(unlist(x), collapse = \"; \"), character(1))\\n');
            echo('  } else {\\n');
            echo('    ' + tgt + '[[out_col]] <- val_res\\n');
            echo('  }\\n');
            echo('}\\n');
        }
    }
  "

  # =========================================================================================
  # Main Plugin: Detect Matches
  # =========================================================================================
  help_main <- rk.rkh.doc(
    title = rk.rkh.title(text = "Detect & Locate Matches"),
    summary = rk.rkh.summary(text = "Detect, locate, or count pattern matches in a character vector.")
  )

  detect_selector <- rk.XML.varselector(id.name="detect_selector")

  detect_df <- rk.XML.varslot("Data Frame (Optional, for Batch & Auto-Focus)", source="detect_selector", classes="data.frame", required=FALSE, id.name="detect_df")
  detect_slot <- rk.XML.varslot("String variable(s) or vector", source="detect_selector", multi=TRUE, required=TRUE, id.name="detect_string")
  detect_sfx <- rk.XML.input("New column suffix (Blank = overwrite, batch only)", id.name="detect_sfx")

  detect_pattern <- rk.XML.input("Pattern (regular expression)", id.name="detect_pattern")

  detect_dropdown <- rk.XML.dropdown(label = "Function", options = list(
    "Detect matches (TRUE/FALSE)" = list(val = "str_detect", chk = TRUE),
    "Count number of matches" = list(val = "str_count"),
    "Locate first match position" = list(val = "str_locate"),
    "Locate all match positions" = list(val = "str_locate_all"),
    "Check if string starts with pattern" = list(val = "str_starts"),
    "Check if string ends with pattern" = list(val = "str_ends")
  ), id.name = "detect_func")

  detect_save_obj <- rk.XML.saveobj("Save result as", initial="stringr.detected", chk=TRUE, id.name="detect_save")
  detect_preview <- rk.XML.preview(mode = "data")

  detect_dialog <- rk.XML.dialog(
    label="Detect & Locate Matches",
    child=rk.XML.row(
      detect_selector,
      rk.XML.col(
        rk.XML.tabbook(tabs=list(
          "Data" = rk.XML.col(detect_df, detect_slot, rk.XML.stretch()),
          "Options" = rk.XML.col(detect_pattern, rk.XML.frame(detect_dropdown, label="Detection Function"), rk.XML.stretch()),
          "Output" = rk.XML.col(detect_sfx, detect_save_obj, rk.XML.stretch())
        )),
        detect_preview
      )
    )
  )

  logic_detect <- rk.XML.logic(
  rk.XML.connect(governor = detect_df, get = "available", client = detect_selector, set = "root")
)

  js_calc_main <- "
  var fn = 'stringr::' + getValue('detect_func') + '(string = __STR__, pattern = \"' + cleanStr(getValue('detect_pattern')) + '\")';
  emitStringr('detect_df', 'detect_string', 'detect_sfx', 'stringr.detected', fn, false);
  "
  js_preview_main <- "
  var fn = 'stringr::' + getValue('detect_func') + '(string = __STR__, pattern = \"' + cleanStr(getValue('detect_pattern')) + '\")';
  emitStringr('detect_df', 'detect_string', 'detect_sfx', 'stringr.detected', fn, true);
  "
  js_print_main <- "
    var save_name = getValue('detect_save.objectname');
    if(getValue('detect_save.active')){
      echo('rk.header(\"Detection result saved as: ' + save_name + '\", level=3)\\n');
    }
  "

  # =========================================================================================
  # Component 1: Mutate Strings
  # =========================================================================================
  mutate_selector <- rk.XML.varselector(id.name="mutate_selector")
  mutate_df <- rk.XML.varslot("Data Frame (Optional, for Batch & Auto-Focus)", source="mutate_selector", classes="data.frame", required=FALSE, id.name="mutate_df")
  mutate_slot <- rk.XML.varslot("String variable(s) or vector", source="mutate_selector", multi=TRUE, required=TRUE, id.name="mutate_string")
  mutate_sfx <- rk.XML.input("New column suffix (Blank = overwrite, batch only)", id.name="mutate_sfx")

  mutate_dropdown <- rk.XML.dropdown(label="Function", options=list(
      "Convert to lower case"=list(val="str_to_lower", chk=TRUE),
      "Convert to upper case"=list(val="str_to_upper"),
      "Convert to title case"=list(val="str_to_title"),
      "Convert to sentence case"=list(val="str_to_sentence")
  ), id.name="mutate_func")

  mutate_save_obj <- rk.XML.saveobj("Save result as", initial="stringr.mutated", chk=TRUE, id.name="mutate_save")
  mutate_preview <- rk.XML.preview(mode = "data")

  mutate_dialog <- rk.XML.dialog(
    label="Mutate Strings",
    child=rk.XML.row(
      mutate_selector,
      rk.XML.col(
        rk.XML.tabbook(tabs=list(
          "Data" = rk.XML.col(mutate_df, mutate_slot, rk.XML.stretch()),
          "Options" = rk.XML.col(rk.XML.frame(mutate_dropdown, label="Mutation Function"), rk.XML.stretch()),
          "Output" = rk.XML.col(mutate_sfx, mutate_save_obj, rk.XML.stretch())
        )),
        mutate_preview
      )
    )
  )

logic_mutate <- rk.XML.logic(
  rk.XML.connect(governor = mutate_df, get = "available", client = mutate_selector, set = "root")
)

  mutate_component <- rk.plugin.component(
    "Mutate Strings",
    xml=list(dialog=mutate_dialog, logic=logic_mutate),
    js=list(
      require="stringr",
      globals=js_helpers,
      calculate="
        var fn = 'stringr::' + getValue('mutate_func') + '(string = __STR__)';
        emitStringr('mutate_df', 'mutate_string', 'mutate_sfx', 'stringr.mutated', fn, false);
      ",
      preview="
        var fn = 'stringr::' + getValue('mutate_func') + '(string = __STR__)';
        emitStringr('mutate_df', 'mutate_string', 'mutate_sfx', 'stringr.mutated', fn, true);
      ",
      printout="
        var save_name = getValue('mutate_save.objectname');
        if(getValue('mutate_save.active')){
          echo('rk.header(\"Mutated string saved as: ' + save_name + '\", level=3)\\n');
        }
      "
    ),
    hierarchy=list("data", "String Manipulation (stringr)")
)

  # =========================================================================================
  # Component 2: Extract from Strings
  # =========================================================================================
  extract_selector <- rk.XML.varselector(id.name="extract_selector")
  extract_df <- rk.XML.varslot("Data Frame (Optional, for Batch & Auto-Focus)", source="extract_selector", classes="data.frame", required=FALSE, id.name="extract_df")
  extract_slot <- rk.XML.varslot("String variable(s) or vector", source="extract_selector", multi=TRUE, required=TRUE, id.name="extract_string")
  extract_pattern <- rk.XML.input("Pattern (for extract/match)", id.name="extract_pattern")
  extract_start <- rk.XML.spinbox("Start position (for str_sub)", initial=1, id.name="extract_start")
  extract_end <- rk.XML.spinbox("End position (for str_sub)", initial=5, id.name="extract_end")
  extract_sfx <- rk.XML.input("New column suffix (Blank = overwrite, batch only)", id.name="extract_sfx")

  extract_dropdown <- rk.XML.dropdown(label="Function", options=list(
    "Extract by position (str_sub)"=list(val="str_sub", chk=TRUE),
    "Extract first matching group (str_extract)"=list(val="str_extract"),
    "Extract all matching groups (str_extract_all)"=list(val="str_extract_all"),
    "Extract capture groups (str_match)"=list(val="str_match")
  ), id.name="extract_func")

  extract_save_obj <- rk.XML.saveobj("Save result as", initial="stringr.extracted", chk=TRUE, id.name="extract_save")
  extract_preview <- rk.XML.preview(mode = "data")

  extract_dialog <- rk.XML.dialog(
    label="Extract from Strings",
    child=rk.XML.row(
      extract_selector,
      rk.XML.col(
        rk.XML.tabbook(tabs=list(
          "Data" = rk.XML.col(extract_df, extract_slot, rk.XML.stretch()),
          "Options" = rk.XML.col(
            rk.XML.frame(extract_dropdown, extract_pattern, rk.XML.row(extract_start, extract_end), label="Extraction Options"),
            rk.XML.stretch()
          ),
          "Output" = rk.XML.col(extract_sfx, extract_save_obj, rk.XML.stretch())
        )),
        extract_preview
      )
    )
  )

  logic_extract <- rk.XML.logic(
    rk.XML.connect(governor = extract_df, get = "available", client = extract_selector, set = "root")
  )

  extract_component <- rk.plugin.component(
      "Extract from Strings", xml = list(dialog = extract_dialog, logic = logic_extract),
      js=list(
        require="stringr",
        globals = js_helpers,
        calculate="
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = \"' + cleanStr(getValue('extract_pattern')) + '\")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, false);
     ",
     preview="
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = \"' + cleanStr(getValue('extract_pattern')) + '\")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, true);
     ",
        printout="
          var save_name = getValue('extract_save.objectname');
          if(getValue('extract_save.active')){
            echo('rk.header(\"Extraction result saved as: ' + save_name + '\", level=3)\\n');
          }
        "
      ),
      hierarchy=list("data", "String Manipulation (stringr)")
  )

  # =========================================================================================
  # Component 3: Split Strings
  # =========================================================================================

  split_selector <- rk.XML.varselector(id.name="split_selector")
  split_df <- rk.XML.varslot("Data Frame (Optional, for Batch & Auto-Focus)", source="split_selector", classes="data.frame", required=FALSE, id.name="split_df")
  split_input <- rk.XML.varslot("String variable(s) or vector", source="split_selector", multi=TRUE, required=TRUE, id.name="split_string")
  split_pattern <- rk.XML.input("Pattern to split by", id.name="split_pattern")
  split_n_pieces <- rk.XML.spinbox("Number of pieces (for str_split_fixed)", initial=2, id.name="split_n_pieces")
  split_sfx <- rk.XML.input("New column suffix (Blank = overwrite, batch only)", id.name="split_sfx")

  split_dropdown <- rk.XML.dropdown(label="Function", options=list(
    "Split into a list of pieces"=list(val="str_split", chk=TRUE),
    "Split into a fixed number of pieces"=list(val="str_split_fixed")
  ), id.name="split_func")

  split_save_obj <- rk.XML.saveobj("Save result as", initial="stringr.split", chk=TRUE, id.name="split_save")
  split_preview <- rk.XML.preview(mode = "data")

  split_dialog <- rk.XML.dialog(
    label="Split Strings",
    child=rk.XML.row(
      split_selector,
      rk.XML.col(
        rk.XML.tabbook(tabs=list(
          "Data" = rk.XML.col(split_df, split_input, rk.XML.stretch()),
          "Options" = rk.XML.col(
            rk.XML.frame(split_dropdown, split_pattern, split_n_pieces, label="Function Options"),
            rk.XML.stretch()
          ),
          "Output" = rk.XML.col(split_sfx, split_save_obj, rk.XML.stretch())
        )),
        split_preview
      )
    )
  )

  logic_split <- rk.XML.logic(
    rk.XML.connect(governor = split_df, get = "available", client = split_selector, set = "root")
  )

  split_component <- rk.plugin.component(
      "Split Strings", xml = list(dialog = split_dialog, logic = logic_split),
      js=list(
        require="stringr",
        globals = js_helpers,
        calculate="
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = \"' + cleanStr(getValue('extract_pattern')) + '\")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, false);
     ",
     preview="
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = \"' + cleanStr(getValue('extract_pattern')) + '\")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, true);
     ",
        printout="
          var save_name = getValue('split_save.objectname');
          if(getValue('split_save.active')){
            echo('rk.header(\"Split result saved as: ' + save_name + '\", level=3)\\n');
          }
        "
      ),
      hierarchy=list("data", "String Manipulation (stringr)")
  )

  # =========================================================================================
  # Component 4: Manage Length
  # =========================================================================================
  len_selector <- rk.XML.varselector(id.name="len_selector")
  len_df <- rk.XML.varslot("Data Frame (Optional, for Batch & Auto-Focus)", source="len_selector", classes="data.frame", required=FALSE, id.name="len_df")
  len_slot <- rk.XML.varslot("String variable(s) or vector", source="len_selector", multi=TRUE, required=TRUE, id.name="len_string")
  len_width <- rk.XML.spinbox("Width", initial=10, id.name="len_width")
  len_side_pad <- rk.XML.dropdown("Side", options=list("left"=list(val="left",chk=T), "right"=list(val="right"), "both"=list(val="both")), id.name="len_side")
  len_sfx <- rk.XML.input("New column suffix (Blank = overwrite, batch only)", id.name="len_sfx")

  len_dropdown <- rk.XML.dropdown(label="Function", options=list(
    "Trim whitespace"=list(val="str_trim", chk=TRUE),
    "Squish whitespace"=list(val="str_squish"),
    "Get string length(s)"=list(val="str_length"),
    "Pad string to a fixed width"=list(val="str_pad"),
    "Truncate string to a fixed width"=list(val="str_trunc")
  ), id.name="len_func")

  len_save_obj <- rk.XML.saveobj("Save result as", initial="stringr.length_managed", chk=TRUE, id.name="len_save")
  len_preview <- rk.XML.preview(mode = "data")

  len_dialog <- rk.XML.dialog(
    label="Manage String Length",
    child=rk.XML.row(
      len_selector,
      rk.XML.col(
        rk.XML.tabbook(tabs=list(
          "Data" = rk.XML.col(len_df, len_slot, rk.XML.stretch()),
          "Options" = rk.XML.col(
            rk.XML.frame(len_dropdown, len_width, len_side_pad, label="Management Options"),
            rk.XML.stretch()
          ),
          "Output" = rk.XML.col(len_sfx, len_save_obj, rk.XML.stretch())
        )),
        len_preview
      )
    )
  )

  logic_len <- rk.XML.logic(
    rk.XML.connect(governor = len_df, get = "available", client = len_selector, set = "root")
  )

  len_component <- rk.plugin.component(
      "Manage String Length", xml = list(dialog = len_dialog, logic = logic_len),
      js=list(
        require="stringr",
        globals = js_helpers,
        calculate="
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = \"' + cleanStr(getValue('extract_pattern')) + '\")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, false);
     ",
     preview="
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = \"' + cleanStr(getValue('extract_pattern')) + '\")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, true);
     ",
        printout="
          var save_name = getValue('len_save.objectname');
          if(getValue('len_save.active')){
            echo('rk.header(\"Result saved as: ' + save_name + '\", level=3)\\n');
          }
        "
      ),
      hierarchy=list("data", "String Manipulation (stringr)")
  )

  # =========================================================================================
  # Final Plugin Skeleton Call
  # =========================================================================================
  rk.plugin.skeleton(
    about = package_about,
    dependencies = dependencies.info,
    xml = list(dialog = detect_dialog, logic = logic_detect),
    js = list(
        require = "stringr",
        calculate = js_calc_main,
        preview = js_preview_main,
        printout = js_print_main,
        globals = js_helpers
    ),
    rkh = list(help = help_main),
    components = list(mutate_component, extract_component, split_component, len_component),
    pluginmap = list(
        name = "Detect & Locate Matches",
        hierarchy = list("data","String Manipulation (stringr)")
    ),
    path = ".",
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin package 'rk.stringr' with 5 plugins generated under the 'Data' menu.\n")
})
