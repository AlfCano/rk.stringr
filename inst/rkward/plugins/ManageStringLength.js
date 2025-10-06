// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
          var string_vec = getValue('len_string');
          var op = getValue('len_func');
          var command = 'preview_data <- as.data.frame(' + op + '(string=' + string_vec;
          if (op == 'str_pad' || op == 'str_trunc') {
            command += ', width=' + getValue('len_width');
            if (op == 'str_pad') {
               command += ', side="' + getValue('len_side') + '"';
            }
          }
          command += '))';
          echo(command + '\n');
        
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

          var string_vec = getValue('len_string');
          var op = getValue('len_func');
          var command = 'stringr.length_managed <- ' + op + '(string=' + string_vec;
          if (op == 'str_pad' || op == 'str_trunc') {
            command += ', width=' + getValue('len_width');
            if (op == 'str_pad') {
               command += ', side="' + getValue('len_side') + '"';
            }
          }
          command += ')';
          echo(command + '\n');
        
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Manage String Length results")).print();	
	}
          var save_name = getValue('len_save.objectname');
          if(getValue('len_save.active')){
            echo('rk.header("Result saved as: ' + save_name + '", level=3)\n');
          }
        
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var lenSave = getValue("len_save");
		var lenSaveActive = getValue("len_save.active");
		var lenSaveParent = getValue("len_save.parent");
		// assign object to chosen environment
		if(lenSaveActive) {
			echo(".GlobalEnv$" + lenSave + " <- stringr.length_managed\n");
		}	
	}

}

