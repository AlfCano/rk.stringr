// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

// define variables globally
    function cleanStr(val) {
        if(!val) return '';
        return val.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/"/g, '\\"');
    }

    function parseVar(fullPath) {
        if (!fullPath) return '';
        var raw_col = '';
        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/["']/g, '');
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
            var vec_expr = raw_vars.split('\n').filter(Boolean)[0];
            var call_str = fn_expr.replace('__STR__', vec_expr);
            if (is_prev) {
                echo('res_tmp <- ' + call_str + '\n');
                echo('if (is.list(res_tmp) && !is.data.frame(res_tmp)) res_tmp <- vapply(res_tmp, function(x) paste(unlist(x), collapse = "; "), character(1))\n');
                echo('preview_data <- utils::head(as.data.frame(res_tmp), 50)\n');
            } else {
                echo(out_name + ' <- ' + call_str + '\n');
            }
        } else {
            var cols = raw_vars.split('\n').map(parseVar).filter(Boolean);
            if (cols.length === 0) return;
            var cols_r = 'c(' + cols.map(function(c){ return '"' + c + '"'; }).join(', ') + ')';
            var tgt = is_prev ? 'preview_data' : out_name;

            if (is_prev) {
                echo(tgt + ' <- utils::head(as.data.frame(' + df + '), 50)\n');
            } else {
                echo(tgt + ' <- as.data.frame(' + df + ')\n');
            }

            var loop_call = fn_expr.replace('__STR__', tgt + '[[col_nm]]');
            echo('for (col_nm in ' + cols_r + ') {\n');
            echo('  out_col <- if ("' + sfx + '" != "") paste0(col_nm, "' + sfx + '") else col_nm\n');
            echo('  val_res <- ' + loop_call + '\n');
            echo('  if (is.matrix(val_res)) {\n');
            echo('    colnames(val_res) <- paste0(out_col, "_", seq_len(ncol(val_res)))\n');
            echo('    for (j in seq_len(ncol(val_res))) ' + tgt + '[[colnames(val_res)[j]]] <- val_res[, j]\n');
            echo('  } else if (is.list(val_res)) {\n');
            echo('    ' + tgt + '[[out_col]] <- vapply(val_res, function(x) paste(unlist(x), collapse = "; "), character(1))\n');
            echo('  } else {\n');
            echo('    ' + tgt + '[[out_col]] <- val_res\n');
            echo('  }\n');
            echo('}\n');
        }
    }
  

function preview(){
	
       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = "' + cleanStr(getValue('extract_pattern')) + '")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, true);
     
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(stringr)){stop(" + i18n("Preview not available, because package stringr is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(stringr)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

       var op = getValue('extract_func');
       var fn = (op === 'str_sub')
         ? 'stringr::str_sub(string = __STR__, start = ' + getValue('extract_start') + ', end = ' + getValue('extract_end') + ')'
         : 'stringr::' + op + '(string = __STR__, pattern = "' + cleanStr(getValue('extract_pattern')) + '")';
       emitStringr('extract_df', 'extract_string', 'extract_sfx', 'stringr.extracted', fn, false);
     
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Extract from Strings results")).print();	
	}
          var save_name = getValue('extract_save.objectname');
          if(getValue('extract_save.active')){
            echo('rk.header("Extraction result saved as: ' + save_name + '", level=3)\n');
          }
        
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var extractSave = getValue("extract_save");
		var extractSaveActive = getValue("extract_save.active");
		var extractSaveParent = getValue("extract_save.parent");
		// assign object to chosen environment
		if(extractSaveActive) {
			echo(".GlobalEnv$" + extractSave + " <- stringr.extracted\n");
		}	
	}

}

